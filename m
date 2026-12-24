Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=JXppfuc25FOzEAYOY5CSwq6XREB0KAabrm+cCRDY6ODxppZ3P6slaPoBPHJhKCw/b4EC
	 bytGxesQCUyTGu8hi8DYH3cu5ZYqMIJsNvrIw+WLuuaxC7xs+nDoZU77l8C34kLLRwD+s
	 kl67fhsyvf6WGeJJ578JY2YNr4RF9GtcVLBSQp8ZKjhWfBCMEIsJCvcSJWJFVGgyHgCnf
	 odVns0UJbhjQfI87lV67Wnj89Jjp6nj+hMdMouG0v3CZNzq5DFwCELrm4s17c8uo+li+w
	 +3e4p2k9W/mV6Hx72pkz/6eiCndGpvaUYZm4dRI7KNHIEuBZjkCUswoMtcWNZ1rRHSg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=bqEEysMuTFeyRYDX/VXhf0vnlY0IV2faL8kzwg1kjXA=;
	b=LJULSMEahXSoP7DGTMfTBik4eSxgVbSJD/x6JeikmQNgCD36jHmFz95LII9AcEtd2bJA
	 FpVfRGOqBHEIkRaFcdSYqzbGFl+75ExaUmrA+uA0YqGd/lv1BlBUE8oKljoB0d+U28X9m
	 6B08jjN7zlcMrFDbUGp30sLBPQXFESQu2NH/TalHAxUUxLdUAVj+tS0QEGeByRFbLsRQA
	 G7T/aGarRvPmcWULPCJpJiYouRfyb9he+Cn5SMp/Ov6+omiyRz7RBxOazDjuTAFZLpBRo
	 gN7Di/kujBqaVq9b/jFkQpIH2issMYI9ONtYl6ZoYdvLOJp/sXLdIuiXLOEiMI9gvMg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id C75D6606A6AA
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 926D01F01553;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hwN-3zKu;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 83/85] libtraceevent: Allow negative numbers in filters, as the kernel does
Date: Thu, 24 Dec 2026 16:31:15 -0500
Message-ID: <20261224213805.2312680-84-rostedt@goodmis.org>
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

The filter parser has no negative numbers: the '-' of "next_pid > -1" is
the subtract operator, right after the compare, a syntax error. The
kernel accepts a '-' right before the digits of a number compared with a
signed field, refuses it with an unsigned field, and compares signed
fields as signed numbers. Here all numbers are compared as unsigned, so
a signed field holding -5 is greater than 3.

Do the same as the kernel:

- A '-' right before a digit, where a compare or an expression waits
  for its right side, makes the number negative. "next_pid > - 1",
  with a space, is still a syntax error, as in the kernel, and so is
  "next_pid -1" anywhere else: "next_pid -1 == 61" is still
  "(next_pid - 1) == 61".

- A negative number compared with an unsigned field, or an expression
  of one, is refused (TEP_ERRNO__ILLEGAL_RVALUE), and so is a number
  larger than LLONG_MAX compared with a signed one, which would compare
  as a negative number: "next_pid > 0xffffffffffffffff" would be
  "next_pid > -1".

- A compare is signed when both sides are: a signed field, a number,
  or an expression whose operands all are. Such an expression also
  divides, takes the remainder and shifts right as signed numbers, so
  that "next_pid / -2" is -31 with next_pid at 62 (LLONG_MIN / -1,
  which traps, gives LLONG_MIN). "CPU" is signed, as it is an int in
  the kernel.

Numbers printed by tep_filter_make_string() take the sign of what they
are compared with, so that the string can be parsed again: a number
compared with an unsigned field prints as unsigned, where
"common_type != 0xffffffffffffffff" used to print as
"common_type != -1". A number on the left of an expression, where it can
not be negative, prints as unsigned too. tep_filter_copy(), which parses
the printed filter, would otherwise drop it.

Describe it in the man page, and add negative numbers and signed
compares and arithmetic to the filter syntax and 1 byte signed field
unit tests, which fail 52 checks without this change.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 Documentation/libtraceevent-filter.txt |  11 +-
 src/parse-filter.c                     | 184 ++++++++++++++++++++++++-
 utest/traceevent-api-utest.c           |  85 +++++++++++-
 3 files changed, 272 insertions(+), 8 deletions(-)

diff --git a/Documentation/libtraceevent-filter.txt b/Documentation/libtraceevent-filter.txt
index efeced047f39..8c30f7e11af1 100644
--- a/Documentation/libtraceevent-filter.txt
+++ b/Documentation/libtraceevent-filter.txt
@@ -48,8 +48,7 @@ _filter_str_ argument is the filter string, that contains the rule. Expressions
 in the rule must be joined by "&&" or "||": two expressions next to each other,
 as in "next_pid == 1 prev_pid == 2", or anything after the last expression, as
 in "next_pid == 1 1", is a syntax error. So is an operator right after another
-one, as in "next_pid == - 1". There are no negative numbers: "next_pid > -1" is
-such an operator after another one, and a syntax error.
+one, as in "next_pid == - 1".
 
 A number field can be compared with "==", "!=", "<", "pass:specialcharacters[<=]", ">"
 and "pass:specialcharacters[>=]". A string field, or "COMM" (the task's comm), can be
@@ -60,6 +59,14 @@ pass:specialcharacters[prev_comm ~ "bash*"]. The glob is matched against the who
 string, with the wildcards "pass:[*]", "?" and "[abc]", as by *fnmatch*(3). As in the
 kernel, a glob is only for string fields, and must be a string.
 
+As in the kernel, a number can be negative, as in "next_pid > -1", with the "-"
+right before its digits ("next_pid > - 1" is a syntax error), but it can not be
+compared with an unsigned field, and a number compared with a signed field can
+not be larger than 9223372036854775807. A signed field, and "CPU", are compared
+as signed numbers. An expression is signed when all its fields are, and then
+divides, takes the remainder and shifts right as signed numbers: with next_pid at
+62, "next_pid - 100 < 0" is true, and "next_pid / -2" is -31.
+
 A number field can be combined with a number by one of "pass:[+]", "-", "pass:[*]",
 "/", "%", "pass:specialcharacters[<<]", "pass:specialcharacters[>>]", "&", "|" and
 "pass:[^]". Such an expression can be a rule by itself, true when it is not zero
diff --git a/src/parse-filter.c b/src/parse-filter.c
index 66e226c1acb5..5ab2d8289225 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -7,6 +7,7 @@
 #include <stdlib.h>
 #include <string.h>
 #include <stdarg.h>
+#include <limits.h>
 #include <errno.h>
 #include <sys/types.h>
 #include <fnmatch.h>
@@ -22,8 +23,10 @@ static struct tep_format_field comm = {
 	.name = "COMM",
 };
 
+/* The CPU is an int, as in the kernel */
 static struct tep_format_field cpu = {
 	.name = "CPU",
+	.flags = TEP_FIELD_IS_SIGNED,
 };
 
 struct event_list {
@@ -358,6 +361,12 @@ create_arg_item(struct tep_event *event, const char *token,
 		break;
 	case TEP_EVENT_ITEM:
 		/* if it is a number, then convert it */
+		if (token[0] == '-' && isdigit(token[1])) {
+			arg->type = TEP_FILTER_ARG_VALUE;
+			arg->value.type = TEP_FILTER_NUMBER;
+			arg->value.val = strtoll(token, NULL, 0);
+			break;
+		}
 		if (isdigit(token[0])) {
 			arg->type = TEP_FILTER_ARG_VALUE;
 			arg->value.type = TEP_FILTER_NUMBER;
@@ -998,6 +1007,83 @@ static int collapse_tree(struct tep_handle *tep, struct tep_filter_arg *arg,
 	return ret;
 }
 
+/*
+ * Is @arg a signed number? A number given in the filter takes the sign
+ * of what it is used with, and an expression is signed if all its
+ * operands are, as in C with 64 bit values.
+ */
+static bool arg_is_signed(struct tep_filter_arg *arg)
+{
+	if (!arg)
+		return true;
+
+	switch (arg->type) {
+	case TEP_FILTER_ARG_FIELD:
+		return arg->field.field->flags & TEP_FIELD_IS_SIGNED;
+	case TEP_FILTER_ARG_VALUE:
+		return arg->value.type == TEP_FILTER_NUMBER;
+	case TEP_FILTER_ARG_EXP:
+		return arg_is_signed(arg->exp.left) &&
+			arg_is_signed(arg->exp.right);
+	default:
+		return false;
+	}
+}
+
+/*
+ * The field or expression that the compare @exp, waiting for its right
+ * side, compares with, or NULL.
+ */
+static struct tep_filter_arg *cmp_left(struct tep_filter_arg *exp)
+{
+	struct tep_filter_arg *left;
+
+	if (exp->type != TEP_FILTER_ARG_NUM)
+		return NULL;
+	left = exp->num.left;
+	if (left->type != TEP_FILTER_ARG_FIELD &&
+	    left->type != TEP_FILTER_ARG_EXP)
+		return NULL;
+	return left;
+}
+
+/*
+ * Read the number after a '-' as a negative number, as in "next_pid > -1".
+ * As in the kernel, it can not be compared with an unsigned field.
+ */
+static enum tep_errno read_negative(struct tep_event *event,
+				    struct tep_filter_arg *exp,
+				    char **token, char *error_str)
+{
+	struct tep_filter_arg *left;
+	char *num;
+
+	left = cmp_left(exp);
+	if (left && !arg_is_signed(left)) {
+		show_error(event->tep, error_str,
+			   "Negative number compared with an unsigned value");
+		return TEP_ERRNO__ILLEGAL_RVALUE;
+	}
+
+	free(*token);
+	*token = NULL;
+	/* The '-' is right before a digit: this is the number */
+	if (filter_read_token(event->tep, token) != TEP_EVENT_ITEM)
+		goto fail_syntax;
+
+	if (asprintf(&num, "-%s", *token) < 0) {
+		show_error(event->tep, error_str, "Failed to allocate number");
+		return TEP_ERRNO__MEM_ALLOC_FAILED;
+	}
+	free(*token);
+	*token = num;
+	return 0;
+
+ fail_syntax:
+	show_error(event->tep, error_str, "Syntax error");
+	return TEP_ERRNO__SYNTAX_ERROR;
+}
+
 /*
  * Can a new operand (an item, a '(' or a '!') start here? Not after a
  * complete expression: two of them must be joined by "&&" or "||".
@@ -1037,9 +1123,26 @@ process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 		case TEP_EVENT_SQUOTE:
 		case TEP_EVENT_DQUOTE:
 		case TEP_EVENT_ITEM:
+ do_item:
 			ret = create_arg_item(event, token, type, &arg, error_str);
 			if (ret < 0)
 				goto fail;
+			/*
+			 * As in the kernel, a number compared with a signed
+			 * field must fit in a signed 64 bit number.
+			 */
+			if (left_item && current_exp &&
+			    arg->type == TEP_FILTER_ARG_VALUE &&
+			    arg->value.type == TEP_FILTER_NUMBER &&
+			    token[0] != '-' && arg->value.val > LLONG_MAX &&
+			    cmp_left(current_exp) &&
+			    arg_is_signed(cmp_left(current_exp))) {
+				show_error(event->tep, error_str,
+					   "Number too large for a signed value: %s",
+					   token);
+				ret = TEP_ERRNO__ILLEGAL_RVALUE;
+				goto fail;
+			}
 			if (!left_item) {
 				if (!expect_operand(current_op, current_exp))
 					goto fail_syntax;
@@ -1136,6 +1239,23 @@ process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 			break;
 
 		case TEP_EVENT_OP:
+			/*
+			 * A '-' right before a number, where a compare or an
+			 * expression waits for its right side, makes the
+			 * number negative. As in the kernel, "- 1" does not.
+			 */
+			if (strcmp(token, "-") == 0 &&
+			    isdigit(peek_char(event->tep)) &&
+			    left_item && current_exp &&
+			    !check_op_done(current_exp)) {
+				ret = read_negative(event, current_exp, &token,
+						    error_str);
+				if (ret < 0)
+					goto fail;
+				type = TEP_EVENT_ITEM;
+				goto do_item;
+			}
+
 			op_type = process_op(token, &btype, &ctype, &etype);
 
 			/* All expect a left arg except for NOT */
@@ -1751,11 +1871,28 @@ get_exp_value(struct tep_event *event, struct tep_filter_arg *arg,
 			*err = TEP_ERRNO__ILLEGAL_RVALUE;
 			return 0;
 		}
+		if (arg_is_signed(arg)) {
+			long long slval = lval;
+			long long srval = rval;
+
+			/* LLONG_MIN / -1 does not fit, and traps */
+			if (srval == -1) {
+				if (arg->exp.type == TEP_FILTER_EXP_DIV)
+					return -lval;
+				return 0;
+			}
+			if (arg->exp.type == TEP_FILTER_EXP_DIV)
+				return slval / srval;
+			return slval % srval;
+		}
 		if (arg->exp.type == TEP_FILTER_EXP_DIV)
 			return lval / rval;
 		return lval % rval;
 
 	case TEP_FILTER_EXP_RSHIFT:
+		/* A signed value keeps its sign */
+		if (arg_is_signed(arg))
+			return (long long)lval >> rval;
 		return lval >> rval;
 
 	case TEP_FILTER_EXP_LSHIFT:
@@ -1818,6 +1955,25 @@ static int test_num(struct tep_event *event, struct tep_filter_arg *arg,
 		return 0;
 	}
 
+	/* Signed values are compared as signed, as in the kernel */
+	if (arg_is_signed(arg->num.left) && arg_is_signed(arg->num.right)) {
+		long long slval = lval;
+		long long srval = rval;
+
+		switch (arg->num.type) {
+		case TEP_FILTER_CMP_GT:
+			return slval > srval;
+		case TEP_FILTER_CMP_LT:
+			return slval < srval;
+		case TEP_FILTER_CMP_GE:
+			return slval >= srval;
+		case TEP_FILTER_CMP_LE:
+			return slval <= srval;
+		default:
+			break;
+		}
+	}
+
 	switch (arg->num.type) {
 	case TEP_FILTER_CMP_EQ:
 		return lval == rval;
@@ -2221,6 +2377,26 @@ static char *field_to_str(struct tep_event_filter *filter, struct tep_filter_arg
 	return strdup(arg->field.field->name);
 }
 
+/*
+ * Print an operand of an expression or compare. A number prints as a
+ * negative number only when @is_signed: with an unsigned value, "-1"
+ * would be refused when the string is parsed again, and so would it on
+ * the left of an expression.
+ */
+static char *operand_to_str(struct tep_event_filter *filter,
+			    struct tep_filter_arg *arg, bool is_signed)
+{
+	char *str;
+
+	if (arg->type != TEP_FILTER_ARG_VALUE ||
+	    arg->value.type != TEP_FILTER_NUMBER || is_signed)
+		return arg_to_str(filter, arg);
+
+	if (asprintf(&str, "%llu", arg->value.val) < 0)
+		return NULL;
+	return str;
+}
+
 static char *exp_to_str(struct tep_event_filter *filter, struct tep_filter_arg *arg)
 {
 	char *lstr;
@@ -2228,8 +2404,9 @@ static char *exp_to_str(struct tep_event_filter *filter, struct tep_filter_arg *
 	char *op;
 	char *str = NULL;
 
-	lstr = arg_to_str(filter, arg->exp.left);
-	rstr = arg_to_str(filter, arg->exp.right);
+	lstr = operand_to_str(filter, arg->exp.left, false);
+	rstr = operand_to_str(filter, arg->exp.right,
+			      arg_is_signed(arg->exp.left));
 	if (!lstr || !rstr)
 		goto out;
 
@@ -2286,7 +2463,8 @@ static char *num_to_str(struct tep_event_filter *filter, struct tep_filter_arg *
 	char *op = NULL;
 
 	lstr = arg_to_str(filter, arg->num.left);
-	rstr = arg_to_str(filter, arg->num.right);
+	rstr = operand_to_str(filter, arg->num.right,
+			      arg_is_signed(arg->num.left));
 	if (!lstr || !rstr)
 		goto out;
 
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 09f5e69f522e..a60b3dc60806 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2389,12 +2389,20 @@ static void test_filter_s8(void)
 
 	filter = tep_filter_alloc(tep);
 	CU_TEST_FATAL(filter != NULL);
-	CU_TEST(tep_filter_add_filter_str(filter,
-			"s8_event: v == 0xffffffffffffffff") == 0);
+	CU_TEST(tep_filter_add_filter_str(filter, "s8_event: v == -1") == 0);
 	CU_TEST(tep_filter_match(filter, &record) == TEP_ERRNO__FILTER_MATCH);
 	tep_filter_reset(filter);
 	CU_TEST(tep_filter_add_filter_str(filter, "s8_event: v == 255") == 0);
 	CU_TEST(tep_filter_match(filter, &record) == TEP_ERRNO__FILTER_MISS);
+	/* Signed compares and arithmetic, with v at -1 */
+	tep_filter_reset(filter);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"s8_event: v < 0 && v / 2 == 0 && v % 2 == -1") == 0);
+	CU_TEST(tep_filter_match(filter, &record) == TEP_ERRNO__FILTER_MATCH);
+	tep_filter_reset(filter);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"s8_event: v >> 1 == -1 && v * 3 == -3") == 0);
+	CU_TEST(tep_filter_match(filter, &record) == TEP_ERRNO__FILTER_MATCH);
 	tep_filter_free(filter);
 	tep_free(tep);
 }
@@ -2552,6 +2560,78 @@ static void test_filter_syntax(void)
 	check_filter(tep, "next_pid & 2 && prev_pid == 1",
 		     "(next_pid & 2) && (prev_pid == 1)", TEP_ERRNO__FILTER_MATCH);
 
+	/*
+	 * Negative numbers, as in the kernel, only for signed values; and
+	 * signed values compare as signed (common_type is unsigned, 114)
+	 */
+	check_filter(tep, "next_pid > -1", "next_pid > -1", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid < -1", "next_pid < -1", TEP_ERRNO__FILTER_MISS);
+	check_filter(tep, "next_pid != -0x10", "next_pid != -16", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid - 100 < 0", "(next_pid - 100) < 0",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid - 100 == -38", "(next_pid - 100) == -38",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid + -100 >= -38", "(next_pid + -100) >= -38",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "prev_state >= -1 && prev_pid > -2",
+		     "(prev_state >= -1) && (prev_pid > -2)", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "CPU > -1", "CPU > -1", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "common_type - 200 < 0", "(common_type - 200) < 0",
+		     TEP_ERRNO__FILTER_MISS);
+	check_filter(tep, "common_type - 200 > 0", "(common_type - 200) > 0",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "common_type != 0xffffffffffffffff",
+		     "common_type != 18446744073709551615", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "common_type > -1", NULL, 0);
+	check_filter(tep, "common_type - 1 > -1", NULL, 0);
+	check_filter(tep, "prev_comm == -1", NULL, 0);
+	check_filter(tep, "next_pid > - 1", NULL, 0);
+	check_filter(tep, "next_pid > --1", NULL, 0);
+	check_filter(tep, "next_pid > -x", NULL, 0);
+	check_filter(tep, "next_pid > -", NULL, 0);
+	check_filter(tep, "-1 == next_pid", NULL, 0);
+	/* Signed expressions divide as signed numbers */
+	check_filter(tep, "next_pid / -2 == -31", "(next_pid / -2) == -31",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid % -5 == 2", "(next_pid % -5) == 2",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid / -1 == -62", "(next_pid / -1) == -62",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid % -1 == 0", "(next_pid % -1) == 0",
+		     TEP_ERRNO__FILTER_MATCH);
+	/* A number compared with a signed field must fit in a signed number */
+	check_filter(tep, "next_pid < 9223372036854775807",
+		     "next_pid < 9223372036854775807", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid > 9223372036854775808", NULL, 0);
+	check_filter(tep, "next_pid == 0xffffffffffffffff", NULL, 0);
+	check_filter(tep, "next_pid - 1 > 0x8000000000000000", NULL, 0);
+	check_filter(tep, "prev_state & 0xffffffff00000000",
+		     "prev_state & -4294967296", TEP_ERRNO__FILTER_MISS);
+	/* A number on the left prints so that it can be parsed again */
+	check_filter(tep, "0xffffffffffffffff & next_pid",
+		     "18446744073709551615 & next_pid", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "18446744073709551615 & next_pid",
+		     "18446744073709551615 & next_pid", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "0x8000000000000000 & next_pid",
+		     "9223372036854775808 & next_pid", TEP_ERRNO__FILTER_MISS);
+	check_filter(tep, "9223372036854775808 & next_pid",
+		     "9223372036854775808 & next_pid", TEP_ERRNO__FILTER_MISS);
+	check_filter(tep, "0xffffffffffffffff + 1 == 0",
+		     "(18446744073709551615 + 1) == 0", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "18446744073709551615 + 1 == 0",
+		     "(18446744073709551615 + 1) == 0", TEP_ERRNO__FILTER_MATCH);
+	filter = tep_filter_alloc(tep);
+	CU_TEST_FATAL(filter != NULL);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: next_pid > 0xffffffffffffffff") ==
+		TEP_ERRNO__ILLEGAL_RVALUE);
+	tep_filter_free(filter);
+	filter = tep_filter_alloc(tep);
+	CU_TEST_FATAL(filter != NULL);
+	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: common_type > -1") ==
+		TEP_ERRNO__ILLEGAL_RVALUE);
+	tep_filter_free(filter);
+
 	/* CPU compared as a string, as its value in hex (record 1 is on CPU 0) */
 	check_filter(tep, "CPU == \"0x0\"", "CPU == \"0x0\"", TEP_ERRNO__FILTER_MATCH);
 	check_filter(tep, "CPU =~ \"1\"", "CPU =~ \"1\"", TEP_ERRNO__FILTER_MISS);
@@ -2710,7 +2790,6 @@ static void test_filter(void)
 	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: next_pid + - 1") < 0);
 	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: next_pid & & 1") < 0);
 	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: next_pid == == 1") < 0);
-	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: next_pid > -1") < 0);
 	CU_TEST(tep_filter_add_filter_str(filter,
 			"sched_switch: prev_pid == 1 && next_pid == - 1") < 0);
 	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: foo != +") < 0);
-- 
2.53.0

