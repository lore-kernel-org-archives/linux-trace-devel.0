Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=mFAZT0tDbH9jA9G2BCHGxqGjhZUIu+ZqBD5pLB8X+68rpKtLQr8gJEFel82rmiUiLcRU
	 ze6WatVvLXN/9To4T0LbhB+xKPL/j4CTFsjWXRv3XJ4DadJcDS+StMvaFUPoNmQnrS3MB
	 M+Aj9Iv4P+yGLXTQF5PotvEfv9fjwQzTqa+jaTw69baBhnto22hJoc5oe2SO8Ausqtxxi
	 89c0cMwweXxChsiylkzzakX9TI8uQbXjGxeF3jevWIMuPOCLOXeFJeOVak8noRM4q+sKC
	 V1YqTM9rKMoT4HabQzHRAiufTSUm3dg3hxVDWKbYIR1vh7L0R7R2TOOOqFBEmVGNU2g==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=oln8ThM76PyAqm7TysV0E0x/eI3NrU2UPoxJsVq0XkQ=;
	b=mGeLWQV6vykRzUpLZDsnWSyfpNjBv033yTN/JBWoTnUe1D+qY3psqBgEixAApAhRB+G6
	 ShbY9/KYEjzNF7Tzzcj9YKQvk8XesA4XdBF0xUPUo+vR0m3WD7HDLk5wwfP2O6SDpcLzR
	 psSp3abTBvTGkjmABrPsglMZb3g7OwpVYHhI92DuY6N99XFXmDjt2jvgLC/e4Pe6yAp5o
	 jN15IbnuWh4c9gP4NECjaLz/DdmfHpm22WDoeIJ8IZ6ZJ/XDE1+EWXc+GcuTmf90XVNKr
	 MsNvFIEeYVcspiL+IiqsK8riDeZcY2djQtKOa0Qqs15GGP2c3SHMFRQOTTeMOp6jdHg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 5D3EA606A6BB
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 503711F00AF9;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hvN-2e73;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 71/85] libtraceevent: Make expressions not joined by && or || a syntax error
Date: Thu, 24 Dec 2026 16:31:03 -0500
Message-ID: <20261224213805.2312680-72-rostedt@goodmis.org>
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

process_filter() never checks that the expressions of a filter are
joined by "&&" or "||". An item, '(' or '!' that comes right after a
complete expression starts a new one, and whatever happens to it, the
filter is accepted:

 - At the end of the filter, it is ignored: "next_pid == 1 1",
   "next_pid == 1 garbage" and "next_pid == 1 && (prev_pid == 2) 3"
   filter as if the last item were not there.

 - Made into an expression, it replaces the one before:
   "next_pid == 1 prev_pid == 2" and "(next_pid == 1) prev_pid == 2"
   both filter as "prev_pid == 2", and the first comparison is leaked.
   "next_pid == 1 !(prev_pid == 2)" likewise keeps only the negation.

A forgotten "&&" thus gives a filter that tests something other than
what was written, without an error.

Start an operand (an item, a '(' or a '!') only where one is expected:
at the start, after "&&" or "||", or as the right side of a comparison.
Anywhere else, it is a syntax error, like "(next_pid == 1) (prev_pid ==
2)" already was. Filters that were valid parse as before.

Say so in the man page, and add these filters to the unit test. Under
valgrind, a set of valid and invalid filters, these included, ran
without leaks or memory errors.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 Documentation/libtraceevent-filter.txt | 10 ++++++----
 src/parse-filter.c                     | 20 +++++++++++++++++++-
 utest/traceevent-api-utest.c           | 17 +++++++++++++++--
 3 files changed, 40 insertions(+), 7 deletions(-)

diff --git a/Documentation/libtraceevent-filter.txt b/Documentation/libtraceevent-filter.txt
index edb2a0d1afae..9443892f17d1 100644
--- a/Documentation/libtraceevent-filter.txt
+++ b/Documentation/libtraceevent-filter.txt
@@ -44,10 +44,12 @@ The *tep_filter_reset()* function removes all rules from an event filter and
 resets it.
 
 The *tep_filter_add_filter_str()* function adds a new rule to the _filter_. The
-_filter_str_ argument is the filter string, that contains the rule. An operator
-right after another one, as in "next_pid == - 1", is a syntax error. There are
-no negative numbers: "next_pid > -1" is such an operator after another one, and
-a syntax error.
+_filter_str_ argument is the filter string, that contains the rule. Expressions
+in the rule must be joined by "&&" or "||": two expressions next to each other,
+as in "next_pid == 1 prev_pid == 2", or anything after the last expression, as
+in "next_pid == 1 1", is a syntax error. So is an operator right after another
+one, as in "next_pid == - 1". There are no negative numbers: "next_pid > -1" is
+such an operator after another one, and a syntax error.
 
 The *tep_event_filtered()* function checks if the event with _event_id_ has
 _filter_.
diff --git a/src/parse-filter.c b/src/parse-filter.c
index f39fb1981858..e70eb7186ba0 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -936,6 +936,18 @@ static int collapse_tree(struct tep_handle *tep, struct tep_filter_arg *arg,
 	return ret;
 }
 
+/*
+ * Can a new operand (an item, a '(' or a '!') start here? Not after a
+ * complete expression: two of them must be joined by "&&" or "||".
+ */
+static bool expect_operand(struct tep_filter_arg *current_op,
+			   struct tep_filter_arg *current_exp)
+{
+	if (current_exp)
+		return false;
+	return !current_op || !check_op_done(current_op);
+}
+
 static enum tep_errno
 process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 	       char *error_str, int not)
@@ -967,6 +979,8 @@ process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 			if (ret < 0)
 				goto fail;
 			if (!left_item) {
+				if (!expect_operand(current_op, current_exp))
+					goto fail_syntax;
 				left_item = arg;
 				item = arg;
 			} else if (current_exp) {
@@ -1002,7 +1016,7 @@ process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 					ret = TEP_ERRNO__INVALID_PAREN;
 					goto fail;
 				}
-				if (current_exp) {
+				if (!expect_operand(current_op, current_exp)) {
 					show_error(event->tep, error_str,
 						   "Open paren can not come after expression");
 					ret = TEP_ERRNO__INVALID_PAREN;
@@ -1073,6 +1087,10 @@ process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 				/* logic only processes ops and exp */
 				if (left_item)
 					goto fail_syntax;
+				/* A '!' starts an operand */
+				if (op_type == OP_NOT &&
+				    !expect_operand(current_op, current_exp))
+					goto fail_syntax;
 				break;
 			case OP_EXP:
 			case OP_CMP:
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 9db2119a9401..5d549e5b6f6b 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2476,12 +2476,25 @@ static void test_filter(void)
 	CU_TEST(tep_filter_add_filter_str(filter,
 			"sched_switch: (next_pid == 1) (prev_pid == 2)") < 0);
 
-	/* A negated parenthesis, and an item after the last expression */
+	/* A negated parenthesis */
 	tep_filter_reset(filter);
 	CU_TEST(tep_filter_add_filter_str(filter,
 			"sched_switch: !(next_pid == 1)") == 0);
+	/* Expressions not joined by && or || */
 	CU_TEST(tep_filter_add_filter_str(filter,
-			"sched_switch: next_pid == 1 1") == 0);
+			"sched_switch: next_pid == 1 1") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: next_pid == 1 prev_pid == 2") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: (next_pid == 1) prev_pid == 2") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: next_pid == 1 (prev_pid == 2)") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: next_pid == 1 !(prev_pid == 2)") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: next_pid == 1 && (prev_pid == 2) 3") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: next_pid == 1 && (prev_pid == 2) (prev_pid == 3)") < 0);
 
 	tep_filter_free(copy);
 	tep_filter_free(filter);
-- 
2.53.0

