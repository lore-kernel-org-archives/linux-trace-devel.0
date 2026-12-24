Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=zR29CTv5k82EfkyvojUYtKOQ2tlIaH0vJ7jcXWSIZdDV11okIdVP2F8SHZ8hzwO0W/Vg
	 nWLENgvyC1EFnDTHdccQ+P0MgIY1SSi3oylX2OA7CXdLDbkrg/UicoDhSDK8w7rMik3Lb
	 S0Kyp6OFu2Mijl1tVMs+B9vEP2GuykfPwhoyPlBvhuAdqVGgZ1ldKTx5S8xQdMq13CQdA
	 HGyQztI9Ghl99NlECcKgaciP2I0VoNTuCRPwXm7SaEhQA9LR1V2Uokb7VutQYtuAPlxFu
	 ZQRxvMmYWvwHLVgLTzSRUV8xVk1VWgLp300CCT7r3rahHyMNxE16gfaNMcOHgzXfEEQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=l1DI1RptaTYc3BwAhA6ZC00evqZsnUT67081tMoxEWc=;
	b=22Spvohou1cJUU9LVYxS8zkMVeGAON2RkJT/YCOZNBAuwre024Bb1b2MOUpE+tAhhc5X
	 X8BrMdzZIt6tGuaGsQtCRu9A5brFxMCkqf3TUSRul8p5zaDIEbWyzUvM2OW/dLIb5QiEm
	 Eo0KYF3UVBzqdP5fW9AT2uj4WD2mcN9FPXxXyuTW7njv41B3J7U8SOuLj0a4CikzYwXpr
	 oxWBfTZeo6LvgpLFmwau/F+K0CXN1r6+a8qL+83UeiJcEa92RjJONkL8VT3ASLImXKJ0M
	 EMnsgn+UqUjBKQdGE9ewUeCChpMy89F1Zg/MhHGH8mmrzkcOrSy8ED0F5BcC7eEeW7A==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 448D4606A6B3
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 338DC1F00AFE;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hv3-2Cuh;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 67/85] libtraceevent: Fix leaks in process_filter()
Date: Thu, 24 Dec 2026 16:30:59 -0500
Message-ID: <20261224213805.2312680-68-rostedt@goodmis.org>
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

process_filter() keeps the item it reads before an operator in
left_item, and adds it to the tree only when the comparison or
expression operator after it comes. Until then nothing owns it, and
every path that drops left_item before that leaks it:

 - a failure: "next_pid", "next_pid = 1", "next_pid == 1 || prev_pid";
 - the return at a ')': "(next_pid == 1 1)";
 - success, with an item after the last expression: "next_pid == 1 1".

When add_left() refuses the item, as in "1 == 1", the comparison
operator just created is leaked too if there is no current_op that it
was added to: it is dropped before the failure path, which would free
it.

Keep the item that is not yet in the tree, and free it on all of those
paths. Free the comparison operator on the add_left() failure when no
current_op holds it.

Also free the "(" token on the return for a negated parenthesis, as in
"!(next_pid == 1)", which leaked it.

No filter is accepted or refused differently: "next_pid == 1 1" is still
accepted, and the trailing item is still ignored.

Add these filters to the unit test. Under valgrind, the test lost 6
filter args, one comparison and one token before this change, and none
after it. Each of the filters above also ran without leaks or memory
errors in a small program under valgrind.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/parse-filter.c           | 17 ++++++++++++++---
 utest/traceevent-api-utest.c | 12 ++++++++++++
 2 files changed, 26 insertions(+), 3 deletions(-)

diff --git a/src/parse-filter.c b/src/parse-filter.c
index 3d7411d3cfe7..118e8e7965f5 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -945,6 +945,8 @@ process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 	struct tep_filter_arg *current_op = NULL;
 	struct tep_filter_arg *current_exp = NULL;
 	struct tep_filter_arg *left_item = NULL;
+	/* An item read, but not yet added to the tree */
+	struct tep_filter_arg *item = NULL;
 	struct tep_filter_arg *arg = NULL;
 	enum op_type op_type;
 	enum tep_filter_op_type btype;
@@ -964,9 +966,10 @@ process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 			ret = create_arg_item(event, token, type, &arg, error_str);
 			if (ret < 0)
 				goto fail;
-			if (!left_item)
+			if (!left_item) {
 				left_item = arg;
-			else if (current_exp) {
+				item = arg;
+			} else if (current_exp) {
 				ret = add_right(event->tep, current_exp, arg, error_str);
 				if (ret < 0)
 					goto fail;
@@ -1022,6 +1025,7 @@ process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 					if (current_op)
 						goto fail_syntax;
 					*parg = arg;
+					free(token);
 					return 0;
 				}
 
@@ -1047,6 +1051,7 @@ process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 					*parg = current_op;
 				else
 					*parg = current_exp;
+				free_arg(item);
 				free(token);
 				return TEP_ERRNO__UNBALANCED_PAREN;
 			}
@@ -1125,9 +1130,12 @@ process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 					goto fail;
 				ret = add_left(arg, left_item);
 				if (ret < 0) {
-					arg = NULL;
+					/* Without current_op, nothing has arg */
+					if (current_op)
+						arg = NULL;
 					goto fail_syntax;
 				}
+				item = NULL;
 				current_exp = arg;
 				break;
 			default:
@@ -1164,6 +1172,8 @@ process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 	if (ret < 0)
 		goto fail;
 
+	/* An item after the last expression is not used */
+	free_arg(item);
 	free(token);
 	return 0;
 
@@ -1181,6 +1191,7 @@ process_filter(struct tep_event *event, struct tep_filter_arg **parg,
 	free_arg(current_op);
 	free_arg(current_exp);
 	free_arg(arg);
+	free_arg(item);
 	free(token);
 	return ret;
 }
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index a018cbc594e2..d4401dacc746 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2452,9 +2452,21 @@ static void test_filter(void)
 			"sched_switch: (next_pid == 1 && prev_pid ==)") < 0);
 	CU_TEST(tep_filter_add_filter_str(filter,
 			"sched_switch: next_pid = 1") < 0);
+	/* Items that never make it into an expression */
+	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: next_pid") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: 1 == 1") < 0);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: next_pid == 1 || prev_pid") < 0);
 	CU_TEST(tep_event_filtered(filter, CAP_SCHED_SWITCH_ID) == 0);
 	CU_TEST(tep_filter_strerror(filter, 0, buf, sizeof(buf)) == -1);
 
+	/* A negated parenthesis, and an item after the last expression */
+	tep_filter_reset(filter);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: !(next_pid == 1)") == 0);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: next_pid == 1 1") == 0);
+
 	tep_filter_free(copy);
 	tep_filter_free(filter);
 	CU_TEST(tep_get_ref(tep) == 1);
-- 
2.53.0

