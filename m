Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=ZYq+KY9I3PM7E39w1Pd9jsHZ7Bmdqgbk3g5CJDl7y1IB4ZQgsh/p+LvIH9tKz6huG7G/
	 2Q4BDZfbRuUVG6vLOyHQiz/U9hQrDN2ZwzZRMi+1irpomrL4k/zoiaCMXJmqBPNYKMpS5
	 esU9tuyo5twJYz8rCdhuKnjd3gnTI0GhB95IHdyU7qopi3rzOIw4TUWuvOWVhDlaTXo0g
	 T1BJc869Vsu95vEIvkcjzG7WnysOhqm1FKa7lpKx9Iap9fglURhZYPmRoJlliSelpIzkb
	 GBJEVxPSX46vR2OiN7ZuPazdADmEadkPRcX+hfoPoSvT96T3JWa98tqIC2cLfMfdTmg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=bdHq7ILaZKl+qDBvQanycoKqPcn9NyUXCtJHTCHfVNQ=;
	b=xZ6tioxl13CHxJNjJPGMvhjZpKC6091JCehHwp/CvuTT8mgr71spnwaV8erv2QgUkuIc
	 MVw0pWozRrm8M/z8qqaKpEOKP4qMQtiNqN/BP9hAHu4E+3wCYcQbnlrbn1+IXCjXQVyC1
	 fALhx/RNq49WoK5A8lLmi8eKdBOI6jkCWPDwJmEZ7eMwy2xH4WP5pfUz6e+41yI67yWYT
	 kwcEQEa+WG6tWTpwkKSkU2JiUIBBkXn80X8I5Yi695PmD9LRFfiGPagzrmFwteaKTgI8X
	 JKjHxMjjXFFOaBJuTZRsTkeGxKPC3BqWJpObpMXiMekFYIrQ2a2O3zDf1MTf95wN5pA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 7F5B6606A687
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 669111F00AF3;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hvn-3CCs;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 76/85] libtraceevent: Allow an expression on the left of a filter compare
Date: Thu, 24 Dec 2026 16:31:08 -0500
Message-ID: <20261224213805.2312680-77-rostedt@goodmis.org>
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

A filter can use a numeric expression as a rule by itself,
"next_pid & 1", true when it is not zero, but not compare it:
"next_pid & 1 == 1" and "(next_pid & 1) == 1" are syntax errors. The
parser only takes the left side of a compare from the item just before
it, and add_left() only takes a field there. The evaluation already
handles it: test_num() gets the left value with get_arg_value(), which
computes expressions.

When a compare comes with no item before it, but right after a complete
expression, take that expression out of the tree, from current_exp or
from the right of current_op for a parenthesized one, and make it the
left side of the compare. Let add_left() take an expression on the left
of a numeric compare.

The expression is computed before the compare, unlike C, where == binds
tighter than &, so print the expression in parentheses:
"(next_pid & 1) == 1", which parses back to the same filter.

A string compare against an expression stays an error. add_right()
cleared the compare before checking that its left side is a field, which
would now leak the expression: check it first.

Only one operator is allowed in the expression, as before: "next_pid +
1 + 1 == 64" is still a syntax error. Describe the expressions in the
man page, and add them to the filter syntax unit test, which fails 27
checks without this change.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 Documentation/libtraceevent-filter.txt | 12 +++++
 src/parse-filter.c                     | 62 +++++++++++++++++++++-----
 utest/traceevent-api-utest.c           | 29 ++++++++++++
 3 files changed, 93 insertions(+), 10 deletions(-)

diff --git a/Documentation/libtraceevent-filter.txt b/Documentation/libtraceevent-filter.txt
index 5842cee3b611..a37f834e33c0 100644
--- a/Documentation/libtraceevent-filter.txt
+++ b/Documentation/libtraceevent-filter.txt
@@ -60,6 +60,18 @@ pass:specialcharacters[prev_comm ~ "bash*"]. The glob is matched against the who
 string, with the wildcards "pass:[*]", "?" and "[abc]", as by *fnmatch*(3). As in the
 kernel, a glob is only for string fields, and must be a string.
 
+A number field can be combined with a number by one of "pass:[+]", "-", "pass:[*]",
+"/", "%", "pass:specialcharacters[<<]", "pass:specialcharacters[>>]", "&", "|" and
+"pass:[^]". Such an expression can be a rule by itself, true when it is not zero
+("next_pid & 1"), or the left side of a compare ("next_pid & 1 == 1"). The
+expression is computed before the compare, unlike in C, so "next_pid & 1 == 1"
+means "(next_pid & 1) == 1", and that is how it is printed. Only one operator
+can be used: "next_pid + 1 + 1" is a syntax error.
+
+A "!" negates the compare after it: "!next_pid == 1" means "!(next_pid == 1)".
+To negate the compare of an expression, put it in parentheses, as in
+"!(next_pid & 1 == 1)".
+
 The *tep_event_filtered()* function checks if the event with _event_id_ has
 _filter_.
 
diff --git a/src/parse-filter.c b/src/parse-filter.c
index 7b277725f773..3e954bb7ae21 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -535,6 +535,17 @@ add_right(struct tep_handle *tep, struct tep_filter_arg *op,
 			left = op->num.left;
 			str = arg->value.str;
 
+			/*
+			 * Left arg must be a field, or a field not found.
+			 * Check before the op is reset, which would lose it.
+			 */
+			if (left->type != TEP_FILTER_ARG_FIELD &&
+			    left->type != TEP_FILTER_ARG_BOOLEAN) {
+				show_error(tep, error_str,
+					   "Illegal lvalue for string comparison");
+				return TEP_ERRNO__ILLEGAL_LVALUE;
+			}
+
 			/*
 			 * Make sure this is a valid string compare, while
 			 * the op still has the left arg, to free on an error.
@@ -582,13 +593,6 @@ add_right(struct tep_handle *tep, struct tep_filter_arg *op,
 				break;
 			}
 
-			/* Left arg must be a field */
-			if (left->type != TEP_FILTER_ARG_FIELD) {
-				show_error(tep, error_str,
-					   "Illegal lvalue for string comparison");
-				return TEP_ERRNO__ILLEGAL_LVALUE;
-			}
-
 			op->type = TEP_FILTER_ARG_STR;
 			op->str.type = op_type;
 			if (op_type == TEP_FILTER_CMP_REGEX ||
@@ -677,9 +681,10 @@ static enum tep_errno add_left(struct tep_filter_arg *op, struct tep_filter_arg
 		if (arg->type == TEP_FILTER_ARG_OP)
 			arg = rotate_op_right(arg, op);
 
-		/* left arg of compares must be a field */
+		/* left arg of compares must be a field, or an expression */
 		if (arg->type != TEP_FILTER_ARG_FIELD &&
-		    arg->type != TEP_FILTER_ARG_BOOLEAN)
+		    arg->type != TEP_FILTER_ARG_BOOLEAN &&
+		    arg->type != TEP_FILTER_ARG_EXP)
 			return TEP_ERRNO__INVALID_ARG_TYPE;
 		op->num.left = arg;
 		break;
@@ -1142,8 +1147,35 @@ process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 				    !expect_operand(current_op, current_exp))
 					goto fail_syntax;
 				break;
-			case OP_EXP:
 			case OP_CMP:
+				/* Not right after another operator */
+				if (current_exp && !check_op_done(current_exp))
+					goto fail_syntax;
+				/*
+				 * The left side of a compare can be the
+				 * expression just before it, as in
+				 * "next_pid & 1 == 1" or "(next_pid & 1) == 1".
+				 */
+				if (!left_item) {
+					struct tep_filter_arg *exp = current_exp;
+
+					if (!exp && current_op)
+						exp = current_op->op.right;
+					if (!exp || exp->type != TEP_FILTER_ARG_EXP ||
+					    !check_op_done(exp))
+						goto fail_syntax;
+					/* Take it out of the tree, as the left item */
+					if (current_op) {
+						if (current_op->op.right != exp)
+							goto fail_syntax;
+						current_op->op.right = NULL;
+					}
+					current_exp = NULL;
+					left_item = exp;
+					item = exp;
+				}
+				break;
+			case OP_EXP:
 				if (!left_item)
 					goto fail_syntax;
 				/* Not right after another operator */
@@ -2203,6 +2235,16 @@ static char *num_to_str(struct tep_event_filter *filter, struct tep_filter_arg *
 	if (!lstr || !rstr)
 		goto out;
 
+	/* An expression compared: "(next_pid & 1) == 1" */
+	if (arg->num.left->type == TEP_FILTER_ARG_EXP) {
+		char *paren;
+
+		if (asprintf(&paren, "(%s)", lstr) < 0)
+			goto out;
+		free(lstr);
+		lstr = paren;
+	}
+
 	switch (arg->num.type) {
 	case TEP_FILTER_CMP_EQ:
 		op = "==";
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index e32312521cb9..e38910b76684 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2415,6 +2415,35 @@ static void test_filter_syntax(void)
 	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: next_pid ~ \"6*\"") ==
 		TEP_ERRNO__ILLEGAL_INTEGER_CMP);
 	tep_filter_free(filter);
+	/* An expression compared, here with next_pid 62 */
+	check_filter(tep, "next_pid & 2 == 2", "(next_pid & 2) == 2",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid & 1 == 1", "(next_pid & 1) == 1",
+		     TEP_ERRNO__FILTER_MISS);
+	check_filter(tep, "(next_pid & 1) == 0", "(next_pid & 1) == 0",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid + 1 == 63", "(next_pid + 1) == 63",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid * 2 > 100 && prev_pid == 1",
+		     "((next_pid * 2) > 100) && (prev_pid == 1)",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "prev_pid == 1 && next_pid % 10 == 2",
+		     "(prev_pid == 1) && ((next_pid % 10) == 2)",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "prev_pid == 2 || (next_pid >> 1) == 31",
+		     "(prev_pid == 2) || ((next_pid >> 1) == 31)",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "!(next_pid & 1 == 0)", "!((next_pid & 1) == 0)",
+		     TEP_ERRNO__FILTER_MISS);
+	check_filter(tep, "next_pid - 1 == 61", "(next_pid - 1) == 61",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid >> + + 1 == 2", NULL, 0);
+	check_filter(tep, "next_pid & 1 == 1 1", NULL, 0);
+	check_filter(tep, "next_pid & 1 == 1 == 1", NULL, 0);
+	check_filter(tep, "next_pid & 1 == \"x\"", NULL, 0);
+	check_filter(tep, "next_pid & 1 ~ \"x\"", NULL, 0);
+	check_filter(tep, "prev_pid == 1 && next_pid & 1 == \"x\"", NULL, 0);
+	check_filter(tep, "next_pid + 1 + 1 == 64", NULL, 0);
 
 	/* A bad string compare frees what was parsed (checked by valgrind) */
 	check_filter(tep, "prev_comm < \"ab\"", NULL, 0);
-- 
2.53.0

