Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=m2M7PgtXpqUtgja6Yn2teNA1ZbkonfUINR3p5/d+mLdL2sCemdarTE+d0mMYykK/rI8Q
	 5Fa7lvWWSNOdkLAQ424a3jDxmfZP2UC9Yw6T9EF/qUG/CTjM8MqAi1je+V7PrrPbV4aPR
	 VRVRFXy7UVEcILRj/OsVhqc4BxnKDGQQpobtkABbjthV8DfU8aLgVBDauYan9YdYSrWse
	 1zxwLOnm2hBSbDorzZIoG3CydB95Ul3Njwh/u1R5CFWZfeekSH7gM5M5VbkL9pt17r1r4
	 tsKUZioViga++ivt2D55TKwjPmuxHz5iSP7vFKpkAYt6l3raKdZv5PgsEuPsuabPhMw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=2lML2f0CF3F9dKB66HMlGr7ATiretwPdnGgYQ8WLNnU=;
	b=Nf/0KbdxA9CLvkzB6P7k0XT8EHYKPlc0WAryoaF7uy0FOCaw5+PuUma/tk0xub9gMfG+
	 fIZZm0aKxZgo9uV1NHjM3h9nnOhay+OXFBeEh6lcBlHepNyE1FQrcDjBsPgNWQnurVZ1E
	 FNdHUx19ScSeGE9+GHY7dtIQ3+sFp4EGeFLBzrbgZY57+pi1VLpokQqC5fu+3gcZB2h7y
	 W7X10ZjaqgGGskz9ADVd+ze8g//mtb/psFBX42a7/OFZvSFTg/gsqHzp8GRsPjEFOG35a
	 LJ/1VlGPjyPgm9jaYjAW5P9DO42PsqQWTm71CcjThDTNjuo6HVE8kPwXn8i9f7ucMiA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id B5382606A6B3
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 9AB401F01557;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hwR-45tg;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 84/85] libtraceevent: Refuse filter numbers that do not fit in 64 bits
Date: Thu, 24 Dec 2026 16:31:16 -0500
Message-ID: <20261224213805.2312680-85-rostedt@goodmis.org>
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

A number in a filter is read with strtoull(), or strtoll() when it is
negative, without checking for an overflow:

  common_type == 99999999999999999999  is taken as
  common_type == 18446744073709551615

  next_pid > -99999999999999999999     is taken as
  next_pid > -9223372036854775808

The kernel reads the number with kstrtoull() or kstrtoll(), and refuses
such filters.

Refuse a number out of the range of 64 bits, with
TEP_ERRNO__ILLEGAL_RVALUE, and say so in the man page.

Add such numbers to the filter syntax unit test, which fails 6 checks
without this change.

Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 Documentation/libtraceevent-filter.txt |  4 +++-
 src/parse-filter.c                     | 21 +++++++++++++--------
 utest/traceevent-api-utest.c           | 20 ++++++++++++++++++++
 3 files changed, 36 insertions(+), 9 deletions(-)

diff --git a/Documentation/libtraceevent-filter.txt b/Documentation/libtraceevent-filter.txt
index 8c30f7e11af1..99af109afe46 100644
--- a/Documentation/libtraceevent-filter.txt
+++ b/Documentation/libtraceevent-filter.txt
@@ -65,7 +65,9 @@ compared with an unsigned field, and a number compared with a signed field can
 not be larger than 9223372036854775807. A signed field, and "CPU", are compared
 as signed numbers. An expression is signed when all its fields are, and then
 divides, takes the remainder and shifts right as signed numbers: with next_pid at
-62, "next_pid - 100 < 0" is true, and "next_pid / -2" is -31.
+62, "next_pid - 100 < 0" is true, and "next_pid / -2" is -31. A number must fit
+in 64 bits, from -9223372036854775808 to 18446744073709551615: a number out of
+that range is refused.
 
 A number field can be combined with a number by one of "pass:[+]", "-", "pass:[*]",
 "/", "%", "pass:specialcharacters[<<]", "pass:specialcharacters[>>]", "&", "|" and
diff --git a/src/parse-filter.c b/src/parse-filter.c
index 5ab2d8289225..356408bf3e5f 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -361,16 +361,21 @@ create_arg_item(struct tep_event *event, const char *token,
 		break;
 	case TEP_EVENT_ITEM:
 		/* if it is a number, then convert it */
-		if (token[0] == '-' && isdigit(token[1])) {
+		if (isdigit(token[0]) || (token[0] == '-' && isdigit(token[1]))) {
 			arg->type = TEP_FILTER_ARG_VALUE;
 			arg->value.type = TEP_FILTER_NUMBER;
-			arg->value.val = strtoll(token, NULL, 0);
-			break;
-		}
-		if (isdigit(token[0])) {
-			arg->type = TEP_FILTER_ARG_VALUE;
-			arg->value.type = TEP_FILTER_NUMBER;
-			arg->value.val = strtoull(token, NULL, 0);
+			errno = 0;
+			if (token[0] == '-')
+				arg->value.val = strtoll(token, NULL, 0);
+			else
+				arg->value.val = strtoull(token, NULL, 0);
+			/* As in the kernel, it must fit in 64 bits */
+			if (errno == ERANGE) {
+				free_arg(arg);
+				show_error(event->tep, error_str,
+					   "Number out of range: %s", token);
+				return TEP_ERRNO__ILLEGAL_RVALUE;
+			}
 			break;
 		}
 		/* Consider this a field */
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index a60b3dc60806..170ddf791aae 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2632,6 +2632,26 @@ static void test_filter_syntax(void)
 		TEP_ERRNO__ILLEGAL_RVALUE);
 	tep_filter_free(filter);
 
+	/* Numbers must fit in 64 bits, as in the kernel */
+	check_filter(tep, "common_type != 18446744073709551615",
+		     "common_type != 18446744073709551615", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "prev_state > -9223372036854775808",
+		     "prev_state > -9223372036854775808", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "prev_state > -0x8000000000000000",
+		     "prev_state > -9223372036854775808", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "common_type != 18446744073709551616", NULL, 0);
+	check_filter(tep, "common_type != 0x10000000000000000", NULL, 0);
+	check_filter(tep, "prev_state > -9223372036854775809", NULL, 0);
+	check_filter(tep, "prev_state > -0x8000000000000001", NULL, 0);
+	check_filter(tep, "next_pid + 99999999999999999999 > 1", NULL, 0);
+	check_filter(tep, "next_pid == 62 && prev_pid < 99999999999999999999", NULL, 0);
+	filter = tep_filter_alloc(tep);
+	CU_TEST_FATAL(filter != NULL);
+	CU_TEST(tep_filter_add_filter_str(filter,
+			"sched_switch: next_pid > -99999999999999999999") ==
+		TEP_ERRNO__ILLEGAL_RVALUE);
+	tep_filter_free(filter);
+
 	/* CPU compared as a string, as its value in hex (record 1 is on CPU 0) */
 	check_filter(tep, "CPU == \"0x0\"", "CPU == \"0x0\"", TEP_ERRNO__FILTER_MATCH);
 	check_filter(tep, "CPU =~ \"1\"", "CPU =~ \"1\"", TEP_ERRNO__FILTER_MISS);
-- 
2.53.0

