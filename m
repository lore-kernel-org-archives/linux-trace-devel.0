Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=JaX9WkoFAWE/w32CFhRJ3gT8Ku2qj0lHLRofIsNRrDiTeNz+xQdh/zfhR+cuvU/bb/v5
	 WmAcgkjS2rkpwoPgregiMzeDRPmpbhLgC4/5YqgFOnShe73cTie2D5m2baHMGZd5GdoY5
	 pCz5QRMGXs+xPA6J4t50fr6hQh97hQxzGr9AizuMIoE7LbxxVRmbybAL3yunharS0Ym/J
	 AVg/lN6m33cIu9ZtQ+9XaGrZiJsIWZGRjQ+KTwQ3kefNytjSONIa6eM5o/X7OtXmBj3S8
	 9KPqQeGIVtn9/nfXs0QKVCBPH7+9Kfh3aSFAIbqUgOJViC4gjYW2fBRzof0zZdWLAIQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=CAEst5XDhLQFy7lusQa3OCtyQNjuzJQvQVJJAwbRBI8=;
	b=ln8V4by1aYki2sQRwBJf2Cnt4S+JEa1Z2XvxxTO9EesVSNfC/68kovd2G5E5If2h2ZfR
	 dvT2HqZa42+Opl5zxCZvJZ4SzBPHST9WBYnVBdPlzDYI60KGgG3XFvwDo1JEENC1Prdq5
	 pUAph+UfzdBBgg7Bh+MLwb6T291Pqz03tic491gbh05r7l5aB+qEw9VFQqmdFzSt6iE8X
	 3OddJA7yjtojaj9lB4ntbQySKrZXvvkaySEIcYIiuYatQwXLqhGJBkKH81m3iELM0PwlI
	 1R+NfRCwdff7pGW/hc3KVINYVX379Me1GrmHmpSvtU5aChgUgcdNmv22dKU2ptQXZUw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 65D39606A6BE
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 597E31F00AF6;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hvc-2yPC;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 74/85] libtraceevent: Convert a one character filter value to its character
Date: Thu, 24 Dec 2026 16:31:06 -0500
Message-ID: <20261224213805.2312680-75-rostedt@goodmis.org>
X-Mailer: git-send-email 2.53.0
In-Reply-To: <20261224213805.2312680-1-rostedt@goodmis.org>
References: <20261224213805.2312680-1-rostedt@goodmis.org>
X-Mailing-List: linux-trace-devel@vger.kernel.org
List-Id: <linux-trace-devel.vger.kernel.org>
List-Post: <mailto:linux-trace-devel@vger.kernel.org>
List-Help: <mailto:linux-trace-devel+help@vger.kernel.org>
List-Subscribe: <mailto:linux-trace-devel+subscribe@vger.kernel.org>
List-Unsubscribe: <mailto:linux-trace-devel+unsubscribe@vger.kernel.org>
List-Owner: <mailto:linux-trace-devel+owner@vger.kernel.org>
Precedence: list
MIME-Version: 1.0
Content-Transfer-Encoding: 8bit

From: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>

add_right() turns a one character value, like 'b', into a number when
it is compared with ==, !=, < and the others, by changing its type to
TEP_FILTER_NUMBER. But value.str and value.val share a union, so the
number is the address of the string, which is also leaked:
"next_pid == '>'" compares next_pid with that address, not with 62.
Matching such a filter also read uninitialized memory under valgrind.

Set the value to the character, and free the string.

A string field compared with a one character value, like
"prev_comm == 'b'", is meant as a string compare, not as a compare of
the field's bytes with a number. Keep it a string, as a value of more
than one character is. COMM, the comm of the task, is a string field
too.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/parse-filter.c           | 19 ++++++++++++++++---
 utest/traceevent-api-utest.c | 10 ++++++++++
 2 files changed, 26 insertions(+), 3 deletions(-)

diff --git a/src/parse-filter.c b/src/parse-filter.c
index a56d34afefb5..f4baae7f7f14 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -436,6 +436,12 @@ create_arg_cmp(enum tep_filter_cmp_type ctype)
 	return arg;
 }
 
+/* Is @field compared as a string? COMM is the task's comm. */
+static bool is_string_field(struct tep_format_field *field)
+{
+	return field == &comm || field->flags & TEP_FIELD_IS_STRING;
+}
+
 static enum tep_errno
 add_right(struct tep_handle *tep, struct tep_filter_arg *op,
 		struct tep_filter_arg *arg, char *error_str)
@@ -482,13 +488,20 @@ add_right(struct tep_handle *tep, struct tep_filter_arg *op,
 		case TEP_FILTER_CHAR:
 			/*
 			 * A char should be converted to number if
-			 * the string is 1 byte, and the compare
-			 * is not a REGEX.
+			 * the string is 1 byte, the compare is not
+			 * a REGEX, and the field is not a string.
 			 */
+			left = op->num.left;
 			if (strlen(arg->value.str) == 1 &&
 			    op->num.type != TEP_FILTER_CMP_REGEX &&
-			    op->num.type != TEP_FILTER_CMP_NOT_REGEX) {
+			    op->num.type != TEP_FILTER_CMP_NOT_REGEX &&
+			    !(left->type == TEP_FILTER_ARG_FIELD &&
+			      is_string_field(left->field.field))) {
+				/* str and val share a union */
+				str = arg->value.str;
 				arg->value.type = TEP_FILTER_NUMBER;
+				arg->value.val = (unsigned char)str[0];
+				free(str);
 				goto do_int;
 			}
 			/* fall through */
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 193950539db3..31716d9ecc08 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2372,8 +2372,18 @@ static void test_filter_syntax(void)
 	check_filter(tep, "next_pid & 'xy'", "next_pid & 'xy'",
 		     TEP_ERRNO__NOT_A_NUMBER);
 
+	/* A char is the number of its character, except for string fields */
+	check_filter(tep, "next_pid == '>'", "next_pid == 62", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid == 'a'", "next_pid == 97", TEP_ERRNO__FILTER_MISS);
+	check_filter(tep, "prev_comm == 'i'", "prev_comm == \"i\"", TEP_ERRNO__FILTER_MISS);
+	check_filter(tep, "prev_comm != 'i'", "prev_comm != \"i\"", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "prev_comm == 'init'", "prev_comm == \"init\"",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "COMM == 'i'", "COMM == \"i\"", TEP_ERRNO__FILTER_MISS);
+
 	/* A bad string compare frees what was parsed (checked by valgrind) */
 	check_filter(tep, "prev_comm < \"ab\"", NULL, 0);
+	check_filter(tep, "prev_comm > 'i'", NULL, 0);
 	check_filter(tep, "prev_comm =~ \"[\"", NULL, 0);
 	check_filter(tep, "prev_pid == 1 && prev_comm >= \"ab\"", NULL, 0);
 
-- 
2.53.0

