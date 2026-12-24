Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=NpZeCQEqIprjCMLhEtMbdsPmVm4wDjyIksozsDctOAB5FlX7Z0CW6tA7W0oSyb+i4RWp
	 4lwO9jp0tKlORoHEqPy8ITTORFoKWWAuZtLkgZucC1j22iDKIyUxRqV9Lnl6Bm6iLDIfU
	 ebEDcfV2+kqKxdDS1hbQEtuMvguCyssp4mr4J0vTM2TlwLZYX9mxztE6GERLs8fspNztD
	 SNRUp9/HbzTEDJk7AvbEX5QZuXLmi4lj9pFyHz7UC83iirt1thi3IwUStHjfq1QwpijxS
	 5cCz9BwDicZsIyxewHVu5e4YqSsCsKnt+B1J9u/TE0qJaWPmMuyDBqAD2+21VpKxoeA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=tRDnH3ZLpTK2BomXViyZ635/n32MXWLumIPj36APOgg=;
	b=ZCx/vJ/jXLvD3csXFYxqJWMffP4OwI/AqZOVDIzv1KwGXOFz/Vew9R21zeHAJKc9yxdN
	 e6kbA3zLGwg2YSEs+lC2MuSS4UnIxDyNsCGsaTo15hB+mfKQuBzVLi0aiXHr/gU9iit/Y
	 t9lIQN9ipfy8NKwLX1MLmMqjJYYGZWfDOPjCKCmTacaZw/0nVMFYmv2nSD589acW6wATI
	 zqY/0jedaictNfhdEYHrmSbB1gnv5lOCNpqnpK0Jm9bvVJjIEtK60Z3OPZOyhvwGlZEnS
	 mgapAQJW1tVpHk/GgbX97Q423aZoppb0KEwn5O3VHlca9h5cXLTm4DBdce3LVjkBzUA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 6218E606A6AA
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 5515A1F00AE7;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hvX-2qtc;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 73/85] libtraceevent: Free the field of a refused string compare in a filter
Date: Thu, 24 Dec 2026 16:31:05 -0500
Message-ID: <20261224213805.2312680-74-rostedt@goodmis.org>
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

When add_right() turns a compare into a string compare, it clears the op
first, and only then checks the compare: an op other than ==, !=, =~ and
!~, or a regex that does not compile, returns an error with the op
cleared. The field that was its left side is then in no tree, and is
leaked: "prev_comm < \"ab\"" and "prev_comm =~ \"[\"" each leak it.

Check the compare, and compile the regex, before the op is cleared, while
the op still has the field and is freed with it on an error. Free the
field once the op is a string compare, so that a later allocation
failure does not leak it either.

Add refused string compares to the filter syntax unit test, which leaks
under valgrind without this change.

Fixes: 6582b0aea1cc ("tools/events: Add files to create libtraceevent.a")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/parse-filter.c           | 65 +++++++++++++++++++++---------------
 utest/traceevent-api-utest.c |  5 +++
 2 files changed, 43 insertions(+), 27 deletions(-)

diff --git a/src/parse-filter.c b/src/parse-filter.c
index 58f9ee8a8d47..a56d34afefb5 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -441,6 +441,7 @@ add_right(struct tep_handle *tep, struct tep_filter_arg *op,
 		struct tep_filter_arg *arg, char *error_str)
 {
 	struct tep_filter_arg *left;
+	regex_t reg;
 	char *str;
 	int op_type;
 	int ret;
@@ -498,6 +499,36 @@ add_right(struct tep_handle *tep, struct tep_filter_arg *op,
 			left = op->num.left;
 			str = arg->value.str;
 
+			/*
+			 * Make sure this is a valid string compare, while
+			 * the op still has the left arg, to free on an error.
+			 */
+			if (left->type == TEP_FILTER_ARG_FIELD) {
+				switch (op_type) {
+				case TEP_FILTER_CMP_EQ:
+					op_type = TEP_FILTER_CMP_MATCH;
+					break;
+				case TEP_FILTER_CMP_NE:
+					op_type = TEP_FILTER_CMP_NOT_MATCH;
+					break;
+
+				case TEP_FILTER_CMP_REGEX:
+				case TEP_FILTER_CMP_NOT_REGEX:
+					ret = regcomp(&reg, str, REG_ICASE|REG_NOSUB);
+					if (ret) {
+						show_error(tep, error_str,
+							   "RegEx '%s' did not compute",
+							   str);
+						return TEP_ERRNO__INVALID_REGEX;
+					}
+					break;
+				default:
+					show_error(tep, error_str,
+						   "Illegal comparison for string");
+					return TEP_ERRNO__ILLEGAL_STRING_CMP;
+				}
+			}
+
 			/* reset the op for the new field */
 			memset(op, 0, sizeof(*op));
 
@@ -520,34 +551,15 @@ add_right(struct tep_handle *tep, struct tep_filter_arg *op,
 				return TEP_ERRNO__ILLEGAL_LVALUE;
 			}
 
-			/* Make sure this is a valid string compare */
-			switch (op_type) {
-			case TEP_FILTER_CMP_EQ:
-				op_type = TEP_FILTER_CMP_MATCH;
-				break;
-			case TEP_FILTER_CMP_NE:
-				op_type = TEP_FILTER_CMP_NOT_MATCH;
-				break;
-
-			case TEP_FILTER_CMP_REGEX:
-			case TEP_FILTER_CMP_NOT_REGEX:
-				ret = regcomp(&op->str.reg, str, REG_ICASE|REG_NOSUB);
-				if (ret) {
-					show_error(tep, error_str,
-						   "RegEx '%s' did not compute",
-						   str);
-					return TEP_ERRNO__INVALID_REGEX;
-				}
-				break;
-			default:
-				show_error(tep, error_str,
-					   "Illegal comparison for string");
-				return TEP_ERRNO__ILLEGAL_STRING_CMP;
-			}
-
 			op->type = TEP_FILTER_ARG_STR;
 			op->str.type = op_type;
+			if (op_type == TEP_FILTER_CMP_REGEX ||
+			    op_type == TEP_FILTER_CMP_NOT_REGEX)
+				op->str.reg = reg;
 			op->str.field = left->field.field;
+			/* The op no longer has the left arg */
+			free_arg(left);
+
 			op->str.val = strdup(str);
 			if (!op->str.val) {
 				show_error(tep, error_str, "Failed to allocate string filter");
@@ -564,9 +576,8 @@ add_right(struct tep_handle *tep, struct tep_filter_arg *op,
 			/* Null terminate this buffer */
 			op->str.buffer[op->str.field->size] = 0;
 
-			/* We no longer have left or right args */
+			/* We no longer have the right arg */
 			free_arg(arg);
-			free_arg(left);
 
 			break;
 
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index f8901103ce27..193950539db3 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2372,6 +2372,11 @@ static void test_filter_syntax(void)
 	check_filter(tep, "next_pid & 'xy'", "next_pid & 'xy'",
 		     TEP_ERRNO__NOT_A_NUMBER);
 
+	/* A bad string compare frees what was parsed (checked by valgrind) */
+	check_filter(tep, "prev_comm < \"ab\"", NULL, 0);
+	check_filter(tep, "prev_comm =~ \"[\"", NULL, 0);
+	check_filter(tep, "prev_pid == 1 && prev_comm >= \"ab\"", NULL, 0);
+
 	tep_free(tep);
 }
 
-- 
2.53.0

