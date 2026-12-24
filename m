Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=Gpl2QUWniyAkS3IXVJg+rLjo7HfplQxvBKUN+BNwKIlp9IT6N2LetNTvFWsr8rMfMD8B
	 HEkHYEnJ5OyPJwdJPc/jehoNNNAyN3mc+Cl8TF3hlwtsGJ0pTyAAdYG+OL+MQ6v7/bN3+
	 4mlq4ibDXrMRz5o0SRZhhykxN1p7RoU6tPcYBu90urcaBXT/TTi7DnSBfJAETO5Y1F5mL
	 64TOCzYjB+uyREjCzHWYAjR26OJRZg8ywtLtM3DXZHSjBmzDn0L4qOaEKekYIj7IFeaWa
	 IqwCgNRX0z0ZVE8pR3UgNJTT/OZLt2sfLNZ/riSlS3eLr5x1iJm0BaSVbDzuGSUJblw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=PGaSKupkMLY1heWAMksTy8yXL2IdSaS8WeJ/Rr1zFxU=;
	b=Dk083FygPsfjMBIAoQuvVA52VOi5HpJxuc6Dl06HWwjd+ejHJDcO4eIMoZiCg176NaSA
	 915Pe8cmaPLDXiX9mj9HhDjqHHvy4hRO5LErvSYzkG6YuP28hdHqUOsiBIO6gXu0SZs1m
	 wCw2qeFhmH2g1l5DMYE3DfpWwyyCUC9A5d7N8GjhJJIIrMvU/JKDXP0piLEjricdwi8uK
	 doN0tqVF1/YI1vgFqWqckG75QYLQta++iLfgGPaNgTAkFhL0LHX9YsKYK5vIigio8JVYe
	 QdfpNhiPuAbwIRTX4d/J/Y5PnuwKGpg0Jr7Dnj/Nd2p3chdEzpTImqttMVI+pjy6zRg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 78DF8606A6B1
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 5F1081F000DD;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hvj-34jS;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 75/85] libtraceevent: Make ~ a glob match of a string, as in the kernel
Date: Thu, 24 Dec 2026 16:31:07 -0500
Message-ID: <20261224213805.2312680-76-rostedt@goodmis.org>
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

The filter parser takes "~" as TEP_FILTER_EXP_NOT, a numeric operator
like "&", but nothing implements it: a filter with it is accepted, fails
every record with "invalid expression type" (or "must have number
field" against a string field), and tep_filter_make_string() prints it
as "[ERROR IN EXPRESSION TYPE]".

In the kernel's event filters, "~" is the glob match of a string field,
as in comm ~ "bash*". Make it the same here: a compare,
TEP_FILTER_CMP_GLOB, added at the end of enum tep_filter_cmp_type, that
matches the field as a string with fnmatch(), case sensitive like the
kernel's. As in the kernel, it is only for string fields, and COMM: a
number field would be matched as its value printed in hex, so that
next_pid ~ "6*" would not match a next_pid of 62. It must be compared
with a string; a one character value stays a string, as for the regex
compares. Comparing with a number is an error, and so is comparing with
a field, as an illegal right side.

TEP_FILTER_EXP_NOT stays in its enum, unused.

Describe the compare operators in the man page, and add glob filters to
the filter syntax unit test, which fails 26 checks without this change.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 Documentation/libtraceevent-filter.txt |  9 ++++++
 include/traceevent/event-parse.h       |  1 +
 src/parse-filter.c                     | 37 +++++++++++++++++++++--
 utest/traceevent-api-utest.c           | 41 ++++++++++++++++++++++++++
 4 files changed, 86 insertions(+), 2 deletions(-)

diff --git a/Documentation/libtraceevent-filter.txt b/Documentation/libtraceevent-filter.txt
index 9443892f17d1..5842cee3b611 100644
--- a/Documentation/libtraceevent-filter.txt
+++ b/Documentation/libtraceevent-filter.txt
@@ -51,6 +51,15 @@ in "next_pid == 1 1", is a syntax error. So is an operator right after another
 one, as in "next_pid == - 1". There are no negative numbers: "next_pid > -1" is
 such an operator after another one, and a syntax error.
 
+A number field can be compared with "==", "!=", "<", "pass:specialcharacters[<=]", ">"
+and "pass:specialcharacters[>=]". A string field, or "COMM" (the task's comm), can be
+compared with "==" and "!=", with a regular expression, with
+"pass:specialcharacters[=~]" (matches) and "pass:specialcharacters[!~]" (does not
+match), and with a glob, with "pass:specialcharacters[~]", as in
+pass:specialcharacters[prev_comm ~ "bash*"]. The glob is matched against the whole
+string, with the wildcards "pass:[*]", "?" and "[abc]", as by *fnmatch*(3). As in the
+kernel, a glob is only for string fields, and must be a string.
+
 The *tep_event_filtered()* function checks if the event with _event_id_ has
 _filter_.
 
diff --git a/include/traceevent/event-parse.h b/include/traceevent/event-parse.h
index 3ec151ab634c..9d27fdaa6110 100644
--- a/include/traceevent/event-parse.h
+++ b/include/traceevent/event-parse.h
@@ -624,6 +624,7 @@ enum tep_filter_cmp_type {
 	TEP_FILTER_CMP_NOT_MATCH,
 	TEP_FILTER_CMP_REGEX,
 	TEP_FILTER_CMP_NOT_REGEX,
+	TEP_FILTER_CMP_GLOB,
 };
 
 enum tep_filter_exp_type {
diff --git a/src/parse-filter.c b/src/parse-filter.c
index f4baae7f7f14..7b277725f773 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -9,6 +9,7 @@
 #include <stdarg.h>
 #include <errno.h>
 #include <sys/types.h>
+#include <fnmatch.h>
 
 #include "event-parse.h"
 #include "event-parse-local.h"
@@ -480,6 +481,27 @@ add_right(struct tep_handle *tep, struct tep_filter_arg *op,
 			return TEP_ERRNO__ILLEGAL_RVALUE;
 		}
 
+		/* A glob matches a string field against a string */
+		if (op->num.type == TEP_FILTER_CMP_GLOB) {
+			left = op->num.left;
+			if (arg->type != TEP_FILTER_ARG_VALUE) {
+				show_error(tep, error_str,
+					   "Op ~ must be compared with a string");
+				return TEP_ERRNO__ILLEGAL_RVALUE;
+			}
+			if (arg->value.type == TEP_FILTER_NUMBER) {
+				show_error(tep, error_str,
+					   "Op ~ must be compared with a string");
+				return TEP_ERRNO__ILLEGAL_INTEGER_CMP;
+			}
+			if (left->type == TEP_FILTER_ARG_FIELD &&
+			    !is_string_field(left->field.field)) {
+				show_error(tep, error_str,
+					   "Op ~ is only for string fields");
+				return TEP_ERRNO__ILLEGAL_INTEGER_CMP;
+			}
+		}
+
 		/*
 		 * Depending on the type, we may need to
 		 * convert this to a string or regex.
@@ -495,6 +517,7 @@ add_right(struct tep_handle *tep, struct tep_filter_arg *op,
 			if (strlen(arg->value.str) == 1 &&
 			    op->num.type != TEP_FILTER_CMP_REGEX &&
 			    op->num.type != TEP_FILTER_CMP_NOT_REGEX &&
+			    op->num.type != TEP_FILTER_CMP_GLOB &&
 			    !(left->type == TEP_FILTER_ARG_FIELD &&
 			      is_string_field(left->field.field))) {
 				/* str and val share a union */
@@ -535,6 +558,8 @@ add_right(struct tep_handle *tep, struct tep_filter_arg *op,
 						return TEP_ERRNO__INVALID_REGEX;
 					}
 					break;
+				case TEP_FILTER_CMP_GLOB:
+					break;
 				default:
 					show_error(tep, error_str,
 						   "Illegal comparison for string");
@@ -712,8 +737,7 @@ static enum op_type process_op(const char *token,
 		*etype = TEP_FILTER_EXP_OR;
 	} else if (strcmp(token, "^") == 0) {
 		*etype = TEP_FILTER_EXP_XOR;
-	} else if (strcmp(token, "~") == 0)
-		*etype = TEP_FILTER_EXP_NOT;
+	}
 
 	if (*etype != TEP_FILTER_EXP_NONE)
 		return OP_EXP;
@@ -735,6 +759,8 @@ static enum op_type process_op(const char *token,
 		*ctype = TEP_FILTER_CMP_REGEX;
 	else if (strcmp(token, "!~") == 0)
 		*ctype = TEP_FILTER_CMP_NOT_REGEX;
+	else if (strcmp(token, "~") == 0)
+		*ctype = TEP_FILTER_CMP_GLOB;
 	else
 		return OP_NONE;
 
@@ -1842,6 +1868,9 @@ static int test_str(struct tep_event *event, struct tep_filter_arg *arg,
 	case TEP_FILTER_CMP_NOT_REGEX:
 		return regexec(&arg->str.reg, val, 0, NULL, 0);
 
+	case TEP_FILTER_CMP_GLOB:
+		return fnmatch(arg->str.val, val, 0) == 0;
+
 	default:
 		if (!*err)
 			*err = TEP_ERRNO__ILLEGAL_STRING_CMP;
@@ -2233,6 +2262,10 @@ static char *str_to_str(struct tep_event_filter *filter, struct tep_filter_arg *
 	case TEP_FILTER_CMP_NOT_REGEX:
 		if (!op)
 			op = "!~";
+		/* fall through */
+	case TEP_FILTER_CMP_GLOB:
+		if (!op)
+			op = "~";
 
 		if (asprintf(&str, "%s %s \"%s\"",
 			 arg->str.field->name, op, arg->str.val) < 0)
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 31716d9ecc08..e32312521cb9 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2360,6 +2360,7 @@ static void check_filter(struct tep_handle *tep, const char *str,
 
 static void test_filter_syntax(void)
 {
+	struct tep_event_filter *filter;
 	struct tep_handle *tep;
 
 	tep = cap_tep_alloc();
@@ -2381,12 +2382,52 @@ static void test_filter_syntax(void)
 		     TEP_ERRNO__FILTER_MATCH);
 	check_filter(tep, "COMM == 'i'", "COMM == \"i\"", TEP_ERRNO__FILTER_MISS);
 
+	/* ~ is a glob match, as in the kernel, and only against a string */
+	check_filter(tep, "prev_comm ~ \"in*\"", "prev_comm ~ \"in*\"",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "prev_comm ~ \"i?it\"", "prev_comm ~ \"i?it\"",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "prev_comm ~ \"[a-h]*\"", "prev_comm ~ \"[a-h]*\"",
+		     TEP_ERRNO__FILTER_MISS);
+	check_filter(tep, "prev_comm ~ \"in\"", "prev_comm ~ \"in\"",
+		     TEP_ERRNO__FILTER_MISS);
+	check_filter(tep, "prev_comm ~ \"IN*\"", "prev_comm ~ \"IN*\"",
+		     TEP_ERRNO__FILTER_MISS);
+	check_filter(tep, "prev_comm ~ 'i*'", "prev_comm ~ \"i*\"",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "prev_comm ~ 'i'", "prev_comm ~ \"i\"",
+		     TEP_ERRNO__FILTER_MISS);
+	check_filter(tep, "prev_comm ~ \"in*\" && next_pid == 62",
+		     "(prev_comm ~ \"in*\") && (next_pid == 62)",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "COMM ~ \"*\"", "COMM ~ \"*\"", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid ~ 1", NULL, 0);
+	check_filter(tep, "next_pid ~ prev_pid", NULL, 0);
+	check_filter(tep, "prev_comm ~ 1", NULL, 0);
+	/* Not on a number field: it would match its hex string (0x3e) */
+	check_filter(tep, "next_pid ~ \"*\"", NULL, 0);
+	check_filter(tep, "next_pid ~ \"6*\"", NULL, 0);
+	check_filter(tep, "prev_comm ~ next_comm", NULL, 0);
+	filter = tep_filter_alloc(tep);
+	CU_TEST_FATAL(filter != NULL);
+	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: prev_comm ~ next_comm") ==
+		TEP_ERRNO__ILLEGAL_RVALUE);
+	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: next_pid ~ \"6*\"") ==
+		TEP_ERRNO__ILLEGAL_INTEGER_CMP);
+	tep_filter_free(filter);
+
 	/* A bad string compare frees what was parsed (checked by valgrind) */
 	check_filter(tep, "prev_comm < \"ab\"", NULL, 0);
 	check_filter(tep, "prev_comm > 'i'", NULL, 0);
 	check_filter(tep, "prev_comm =~ \"[\"", NULL, 0);
 	check_filter(tep, "prev_pid == 1 && prev_comm >= \"ab\"", NULL, 0);
 
+	/* The regex compares are unchanged */
+	check_filter(tep, "prev_comm =~ \"^in\"", "prev_comm =~ \"^in\"",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "prev_comm !~ \"^in\"", "prev_comm !~ \"^in\"",
+		     TEP_ERRNO__FILTER_MISS);
+
 	tep_free(tep);
 }
 
-- 
2.53.0

