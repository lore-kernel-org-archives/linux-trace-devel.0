Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=w4gtjsY2dVbpmremH6XdvjO+EqxIlIvmv9qDKEH6w1GmdOM3nrU7w03ll4JN9PujaxBA
	 OyQouu0ZfI1ONd2Ck5cE29BGEt4myOSyk/QvfACK5yKrFrkxN10qzJ8stVjeex6hdxsnK
	 KCG8HA98HXc0S1f1dJ9N1rhTzfo4ph6ecU0985zU/yuYqYINVBGsSLizq8vyPFPkuso+o
	 bZIhNe9Axvo1lcGKUP20Ihw2lurfDvyLdR9MpXMX6BXfgcxu7ySa5ecsjWsVD4cgFh751
	 /23+RrkT/XiSCWGqSoeD9N9w+H0cLNhvbtj+0HLSdwkjMElwOOseDl4Iv5bpXaxdtEA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=vs/Sy3Hxf0IKLg9pszeklA/dUQEMlMbes0Xus9eXF58=;
	b=tvmnOiSFYPVYeRSiwTidK2YaxJfRg2xOjcl8rd46ekCDaDhL7hiZo84TZtBpGRx2CuCJ
	 uUuKTVJrnTM+DLQLLUErHvA2hqY3GdZvgqH92y2Pyry5O1iq0dKkqjVP+MLycidv5n6lX
	 +sydNOPhMgRihMuBEUSdiQUPIyubSD2WAvT3pW51nHhwsh6nm92w9SSYS4opjZ/nBsqMO
	 rVITgXcwiaNf39wpN5ZWrCLLVsu2aUOao+1aaro/qaQuKPWMlRXIQpZPDPtPn7j4RlF4J
	 N4aPAvU5WmKMNTbG/eSJjURVynNQHqwy+jVeH683J2VP4FiVWi3M7tnj9QCCeD1P/UA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 9954F60A2603
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 8BC4F1F01550;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hwD-3lh4;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 81/85] libtraceevent: Do not crash on a division by zero in a filter
Date: Thu, 24 Dec 2026 16:31:13 -0500
Message-ID: <20261224213805.2312680-82-rostedt@goodmis.org>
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

A filter expression can divide by a number or by a field: matching
"next_pid / 0 == 1", or "next_pid % CPU == 1" with a record on CPU 0,
divides by zero, and the program dies with SIGFPE in tep_filter_match().

Refuse a division by the number zero when the filter is added, and have
a division by a field that is zero fail the match of that record with
TEP_ERRNO__ILLEGAL_RVALUE, wherever it is in the filter: the side of an
"&&" or "||" that does not decide the result is still tested when it
divides by a field, so that "next_pid == 62 || next_pid % CPU == 1"
fails like "next_pid % CPU == 1 || next_pid == 62". Say so in the man
page.

Add divisions by zero to the filter syntax unit test, which crashes
without this change.

Fixes: 6582b0aea1cc ("tools/events: Add files to create libtraceevent.a")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 Documentation/libtraceevent-filter.txt |  6 ++-
 src/parse-filter.c                     | 60 +++++++++++++++++++++++---
 utest/traceevent-api-utest.c           | 31 +++++++++++++
 3 files changed, 89 insertions(+), 8 deletions(-)

diff --git a/Documentation/libtraceevent-filter.txt b/Documentation/libtraceevent-filter.txt
index a37f834e33c0..efeced047f39 100644
--- a/Documentation/libtraceevent-filter.txt
+++ b/Documentation/libtraceevent-filter.txt
@@ -66,7 +66,11 @@ A number field can be combined with a number by one of "pass:[+]", "-", "pass:[*
 ("next_pid & 1"), or the left side of a compare ("next_pid & 1 == 1"). The
 expression is computed before the compare, unlike in C, so "next_pid & 1 == 1"
 means "(next_pid & 1) == 1", and that is how it is printed. Only one operator
-can be used: "next_pid + 1 + 1" is a syntax error.
+can be used: "next_pid + 1 + 1" is a syntax error. A division or a remainder by
+the number 0 is refused, and one by a field that is 0 fails the match of the
+record, wherever it is in the filter; but not where a field the event does not
+have decides that part of the filter, as in "foo == 1 && next_pid % CPU == 1",
+which is false.
 
 A "!" negates the compare after it: "!next_pid == 1" means "!(next_pid == 1)".
 To negate the compare of an expression, put it in parentheses, as in
diff --git a/src/parse-filter.c b/src/parse-filter.c
index 6b7e432eb9b7..a9132cf5f8f0 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -457,6 +457,13 @@ add_right(struct tep_handle *tep, struct tep_filter_arg *op,
 	case TEP_FILTER_ARG_EXP:
 		if (op->exp.right)
 			goto out_fail;
+		if ((op->exp.type == TEP_FILTER_EXP_DIV ||
+		     op->exp.type == TEP_FILTER_EXP_MOD) &&
+		    arg->type == TEP_FILTER_ARG_VALUE &&
+		    arg->value.type == TEP_FILTER_NUMBER && !arg->value.val) {
+			show_error(tep, error_str, "Division by zero");
+			return TEP_ERRNO__ILLEGAL_RVALUE;
+		}
 		op->exp.right = arg;
 		break;
 
@@ -1738,9 +1745,14 @@ get_exp_value(struct tep_event *event, struct tep_filter_arg *arg,
 		return lval * rval;
 
 	case TEP_FILTER_EXP_DIV:
-		return lval / rval;
-
 	case TEP_FILTER_EXP_MOD:
+		/* A field can be zero: the record does not match */
+		if (!rval) {
+			*err = TEP_ERRNO__ILLEGAL_RVALUE;
+			return 0;
+		}
+		if (arg->exp.type == TEP_FILTER_EXP_DIV)
+			return lval / rval;
 		return lval % rval;
 
 	case TEP_FILTER_EXP_RSHIFT:
@@ -1919,17 +1931,51 @@ static int test_str(struct tep_event *event, struct tep_filter_arg *arg,
 	}
 }
 
+/* Can @arg divide by a field, which can be zero? */
+static bool may_divide_by_zero(struct tep_filter_arg *arg)
+{
+	if (!arg)
+		return false;
+
+	switch (arg->type) {
+	case TEP_FILTER_ARG_OP:
+		return may_divide_by_zero(arg->op.left) ||
+			may_divide_by_zero(arg->op.right);
+	case TEP_FILTER_ARG_NUM:
+		return may_divide_by_zero(arg->num.left) ||
+			may_divide_by_zero(arg->num.right);
+	case TEP_FILTER_ARG_EXP:
+		if ((arg->exp.type == TEP_FILTER_EXP_DIV ||
+		     arg->exp.type == TEP_FILTER_EXP_MOD) &&
+		    arg->exp.right->type != TEP_FILTER_ARG_VALUE)
+			return true;
+		return may_divide_by_zero(arg->exp.left) ||
+			may_divide_by_zero(arg->exp.right);
+	default:
+		return false;
+	}
+}
+
+/*
+ * A division by zero fails the match wherever it is: test the side of
+ * && and || that does not decide the result too, if it can divide by
+ * zero.
+ */
 static int test_op(struct tep_event *event, struct tep_filter_arg *arg,
 		   struct tep_record *record, enum tep_errno *err)
 {
+	int ret;
+
 	switch (arg->op.type) {
 	case TEP_FILTER_OP_AND:
-		return test_filter(event, arg->op.left, record, err) &&
-			test_filter(event, arg->op.right, record, err);
-
 	case TEP_FILTER_OP_OR:
-		return test_filter(event, arg->op.left, record, err) ||
-			test_filter(event, arg->op.right, record, err);
+		ret = test_filter(event, arg->op.left, record, err);
+		if (ret == (arg->op.type == TEP_FILTER_OP_OR)) {
+			if (may_divide_by_zero(arg->op.right))
+				test_filter(event, arg->op.right, record, err);
+			return ret;
+		}
+		return test_filter(event, arg->op.right, record, err);
 
 	case TEP_FILTER_OP_NOT:
 		return !test_filter(event, arg->op.right, record, err);
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 231669e34556..a6405475e513 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2480,6 +2480,37 @@ static void test_filter_syntax(void)
 		strstr(buf, "Unbalanced number of '('") != NULL);
 	tep_filter_free(filter);
 
+	/* Division by zero (record 1 is on CPU 0) */
+	check_filter(tep, "next_pid / 0 == 1", NULL, 0);
+	check_filter(tep, "next_pid % 0 == 1", NULL, 0);
+	check_filter(tep, "next_pid / CPU == 1", "(next_pid / CPU) == 1",
+		     TEP_ERRNO__ILLEGAL_RVALUE);
+	check_filter(tep, "next_pid % CPU == 1", "(next_pid % CPU) == 1",
+		     TEP_ERRNO__ILLEGAL_RVALUE);
+	check_filter(tep, "next_pid % 5 == 2", "(next_pid % 5) == 2",
+		     TEP_ERRNO__FILTER_MATCH);
+	/* Wherever it is in the filter */
+	check_filter(tep, "next_pid == 62 || next_pid % CPU == 1",
+		     "(next_pid == 62) || ((next_pid % CPU) == 1)",
+		     TEP_ERRNO__ILLEGAL_RVALUE);
+	check_filter(tep, "next_pid % CPU == 1 || next_pid == 62",
+		     "((next_pid % CPU) == 1) || (next_pid == 62)",
+		     TEP_ERRNO__ILLEGAL_RVALUE);
+	check_filter(tep, "next_pid == 1 && next_pid / CPU == 1",
+		     "(next_pid == 1) && ((next_pid / CPU) == 1)",
+		     TEP_ERRNO__ILLEGAL_RVALUE);
+	check_filter(tep, "!(next_pid % CPU == 1)", "!((next_pid % CPU) == 1)",
+		     TEP_ERRNO__ILLEGAL_RVALUE);
+	check_filter(tep, "next_pid == 62 || next_pid / 2 == 1",
+		     "(next_pid == 62) || ((next_pid / 2) == 1)",
+		     TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid & 2 || prev_pid == 2",
+		     "(next_pid & 2) || (prev_pid == 2)", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid & 1 || prev_pid == 2",
+		     "(next_pid & 1) || (prev_pid == 2)", TEP_ERRNO__FILTER_MISS);
+	check_filter(tep, "next_pid & 2 && prev_pid == 1",
+		     "(next_pid & 2) && (prev_pid == 1)", TEP_ERRNO__FILTER_MATCH);
+
 	/* CPU compared as a string, as its value in hex (record 1 is on CPU 0) */
 	check_filter(tep, "CPU == \"0x0\"", "CPU == \"0x0\"", TEP_ERRNO__FILTER_MATCH);
 	check_filter(tep, "CPU =~ \"1\"", "CPU =~ \"1\"", TEP_ERRNO__FILTER_MISS);
-- 
2.53.0

