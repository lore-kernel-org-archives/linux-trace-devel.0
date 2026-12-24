Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=SCWB7Gfh0WGyhK+mLGT3XyCrOlOBNsHkJLjPlSXjxeHpB1/ZWUqwtrlDUzRR2RNSGg5h
	 TzRQGy8l3fUxU814SBv/dMZPElDAoWFnZM1xJQiG42wdrDb+UfYLgD3uB0fgy4g6KEEaW
	 PQQbTHl+7LnEScJvqAkQeB9Q1NFG25525R//FchbYjvqQMe2MY6dyd3rtTg7vJRrwaetF
	 d0HV02ERQxmXutH4Ixkq+4L++DFtgY/Cp2Gs8W7R59eEAywshLjmWyDxKgWzzt95BsPZZ
	 J+B29LxTTetycVP8DI5LfriWSTkNKue+IFPyUBS2MCp+giSkFpjZqaksNS9zJnpYzRA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=XpAMedPcVtg/tEajk2apwLUmtv/in5008ZzOYzo9hhE=;
	b=v7dBuiFJ1gq25rMuZszpXa37KbOE53/C5arXUiIuk26yQSO0cXAPJ7F28si627ZWJAHZ
	 /nA6aob0Ixd2fobtJd5wjV8F/fnzsIVqliW70HKgP/OZirNjw0aVfDnFIjbH/Rl7MTiVh
	 iQ53CIgRLILTRGbPecM91Hl4G17mYkApYjoswTQHj7o1wFKxbLRDNieczsEs9nAvgEGU8
	 aa9P22Fgl7uLd6cCM+UU+hXt4tZaVHXd7IKZ+Hr4FuTX7FgUk46qMQpVr4fFWN7Y+DL80
	 ay1iOOkrIUBd1T/Rd/yb7UGLdm2XXPhDLryuU5KrY7aFrK/ETnwFb1/PhnZHo/W3KzA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 55204606A6B7
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 47CB81F01541;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hvH-2X2a;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 70/85] libtraceevent: Make an operator right after another one a syntax error
Date: Thu, 24 Dec 2026 16:31:02 -0500
Message-ID: <20261224213805.2312680-71-rostedt@goodmis.org>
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

process_filter() keeps the item read before an operator in left_item
after the operator's node takes it, so that the value read next goes to
the node's right side. But a second operator in a row finds left_item
still set, and makes a new node with the same item on its left. The
first node is dropped from the tree and leaked, and the filter tests
something other than what was written:

  next_pid == - 1          is taken as  next_pid - 1
  next_pid & & 1           is taken as  next_pid & 1
  next_pid > -1            is taken as  next_pid - 1

Refuse an operator while the expression before it still waits for its
right side. As there are no negative numbers, the last one is refused
too: say so in the man page.

Add such filters to the filter syntax unit test, which fails 6 checks,
and leaks under valgrind, without this change.

Fixes: 6582b0aea1cc ("tools/events: Add files to create libtraceevent.a")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 Documentation/libtraceevent-filter.txt |  5 ++++-
 src/parse-filter.c                     |  3 +++
 utest/traceevent-api-utest.c           | 10 ++++++++++
 3 files changed, 17 insertions(+), 1 deletion(-)

diff --git a/Documentation/libtraceevent-filter.txt b/Documentation/libtraceevent-filter.txt
index f3eacf6662bb..edb2a0d1afae 100644
--- a/Documentation/libtraceevent-filter.txt
+++ b/Documentation/libtraceevent-filter.txt
@@ -44,7 +44,10 @@ The *tep_filter_reset()* function removes all rules from an event filter and
 resets it.
 
 The *tep_filter_add_filter_str()* function adds a new rule to the _filter_. The
-_filter_str_ argument is the filter string, that contains the rule.
+_filter_str_ argument is the filter string, that contains the rule. An operator
+right after another one, as in "next_pid == - 1", is a syntax error. There are
+no negative numbers: "next_pid > -1" is such an operator after another one, and
+a syntax error.
 
 The *tep_event_filtered()* function checks if the event with _event_id_ has
 _filter_.
diff --git a/src/parse-filter.c b/src/parse-filter.c
index 1947e1a75902..f39fb1981858 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -1078,6 +1078,9 @@ process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 			case OP_CMP:
 				if (!left_item)
 					goto fail_syntax;
+				/* Not right after another operator */
+				if (current_exp && !check_op_done(current_exp))
+					goto fail_syntax;
 				break;
 			case OP_NONE:
 				show_error(event->tep, error_str,
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 6530b40fdfd2..9db2119a9401 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2457,6 +2457,16 @@ static void test_filter(void)
 	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: 1 == 1") < 0);
 	CU_TEST(tep_filter_add_filter_str(filter,
 			"sched_switch: next_pid == 1 || prev_pid") < 0);
+	/* An operator right after another one (checked for leaks by valgrind) */
+	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: next_pid == - 1") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: next_pid + - 1") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: next_pid & & 1") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: next_pid == == 1") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: next_pid > -1") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: prev_pid == 1 && next_pid == - 1") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: foo != +") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: 62 + +") < 0);
 	CU_TEST(tep_event_filtered(filter, CAP_SCHED_SWITCH_ID) == 0);
 	CU_TEST(tep_filter_strerror(filter, 0, buf, sizeof(buf)) == -1);
 
-- 
2.53.0

