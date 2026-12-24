Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=WBw8uDsc1vprEN/D77Mz0GisRyIzfMt9RAABkSvygTeMtR8nPdGifvLapyTfPawAe/PD
	 8LQ0+gGPVFH91/ilOYp/l9QOHelypMydqSJQF1Bfz3fLTb/Md+jCDRg66a5OW/dkTj+jS
	 Qn28AGe4oKXiwCMIsiQiQlHOhlPtY4zcjNhfQJWPkki0EtjvSBGSyR14hkKNScwl/AKv6
	 b2wptrroW07HYA8YjS+7QOiB1J1ks+gnuSGZ/5ZXsjlZwLhaupBdxtJWMW+1l50eRlo3P
	 QAFbt7ffuCdhG3upnOm8yIKc/52KZjfZm5NnymoIODFsQDYqNus6TRl90wMofYGrcOg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=spdV6OZEgf4iydzlh+NWJ7OgL40xONIwf5kpPLecYVo=;
	b=p6apPdRJH/wmSqfqkS/7u3eqfJRsYBZABZtjJ4NStVNdmI1CYaNnr8LmNTSlGZOkFzaT
	 QUbSYWgmXQQ7Hy5K507YyM9t8FEXHtexdDiNuXNI3r6G4NxD1Ac5nt5nv6IztsR9LEHpN
	 31m3mb86VrwDUKqM38oTHA4eBhnJ5NlOaflHJEhCBFw6pC0GV7dS0Z7WQkbUODPSFKIwM
	 Hvxmb6ftVKaDch+qtqWSzM1wndg0YbTpXtVI3o4aBNZKmzkzjPuBLTWquWsBzF0yqoJwU
	 90YJIxrKaIowpSeE3nAqr5Diiho2au2JDB5AGGst44oBae+VgF0Q1+ihwOEmGm6KolQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id BC3A960A2607
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id ACD6E1F00AE7;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hwW-4C7u;
	Thu, 24 Dec 2026 16:38:10 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 85/85] libtraceevent: Refuse a filter number with anything after its digits
Date: Thu, 24 Dec 2026 16:31:17 -0500
Message-ID: <20261224213805.2312680-86-rostedt@goodmis.org>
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

A number in a filter is read with strtoull() or strtoll(), and whatever
follows its digits is ignored:

  next_pid == 08    is taken as  next_pid == 0 (08 is not octal)
  next_pid == 62ms  is taken as  next_pid == 62
  next_pid < 1e3    is taken as  next_pid < 1

The kernel reads the number with kstrtoull() or kstrtoll(), which refuse
anything after it, so it refuses all of these filters.

Refuse a number with anything after its digits, with
TEP_ERRNO__ILLEGAL_RVALUE, and say so in the man page.

Add such numbers to the filter syntax unit test, which fails 9 checks
without this change.

Fixes: 6582b0aea1cc ("tools/events: Add files to create libtraceevent.a")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 Documentation/libtraceevent-filter.txt |  4 +++-
 src/parse-filter.c                     | 16 ++++++++++++++--
 utest/traceevent-api-utest.c           | 18 ++++++++++++++++++
 3 files changed, 35 insertions(+), 3 deletions(-)

diff --git a/Documentation/libtraceevent-filter.txt b/Documentation/libtraceevent-filter.txt
index 99af109afe46..25bfdca9d7b3 100644
--- a/Documentation/libtraceevent-filter.txt
+++ b/Documentation/libtraceevent-filter.txt
@@ -67,7 +67,9 @@ as signed numbers. An expression is signed when all its fields are, and then
 divides, takes the remainder and shifts right as signed numbers: with next_pid at
 62, "next_pid - 100 < 0" is true, and "next_pid / -2" is -31. A number must fit
 in 64 bits, from -9223372036854775808 to 18446744073709551615: a number out of
-that range is refused.
+that range is refused. A number starting with "0x" is hexadecimal, and one
+starting with "0" is octal. As in the kernel, nothing can follow the digits of a
+number: "next_pid == 08" and "next_pid == 62ms" are refused.
 
 A number field can be combined with a number by one of "pass:[+]", "-", "pass:[*]",
 "/", "%", "pass:specialcharacters[<<]", "pass:specialcharacters[>>]", "&", "|" and
diff --git a/src/parse-filter.c b/src/parse-filter.c
index 356408bf3e5f..7c646c260c4d 100644
--- a/src/parse-filter.c
+++ b/src/parse-filter.c
@@ -362,13 +362,15 @@ create_arg_item(struct tep_event *event, const char *token,
 	case TEP_EVENT_ITEM:
 		/* if it is a number, then convert it */
 		if (isdigit(token[0]) || (token[0] == '-' && isdigit(token[1]))) {
+			char *end;
+
 			arg->type = TEP_FILTER_ARG_VALUE;
 			arg->value.type = TEP_FILTER_NUMBER;
 			errno = 0;
 			if (token[0] == '-')
-				arg->value.val = strtoll(token, NULL, 0);
+				arg->value.val = strtoll(token, &end, 0);
 			else
-				arg->value.val = strtoull(token, NULL, 0);
+				arg->value.val = strtoull(token, &end, 0);
 			/* As in the kernel, it must fit in 64 bits */
 			if (errno == ERANGE) {
 				free_arg(arg);
@@ -376,6 +378,16 @@ create_arg_item(struct tep_event *event, const char *token,
 					   "Number out of range: %s", token);
 				return TEP_ERRNO__ILLEGAL_RVALUE;
 			}
+			/*
+			 * As in the kernel, nothing can follow the number:
+			 * "08" is not 0, nor "62ms" 62.
+			 */
+			if (*end) {
+				free_arg(arg);
+				show_error(event->tep, error_str,
+					   "Invalid number: %s", token);
+				return TEP_ERRNO__ILLEGAL_RVALUE;
+			}
 			break;
 		}
 		/* Consider this a field */
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 170ddf791aae..8839074603fc 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -2632,6 +2632,24 @@ static void test_filter_syntax(void)
 		TEP_ERRNO__ILLEGAL_RVALUE);
 	tep_filter_free(filter);
 
+	/* Nothing can follow the digits of a number, as in the kernel */
+	check_filter(tep, "next_pid == 076", "next_pid == 62", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid == 0x3E", "next_pid == 62", TEP_ERRNO__FILTER_MATCH);
+	check_filter(tep, "next_pid == 0", "next_pid == 0", TEP_ERRNO__FILTER_MISS);
+	check_filter(tep, "next_pid == 08", NULL, 0);
+	check_filter(tep, "next_pid == -09", NULL, 0);
+	check_filter(tep, "next_pid == 62ms", NULL, 0);
+	check_filter(tep, "next_pid < 1e3", NULL, 0);
+	check_filter(tep, "next_pid == 0x", NULL, 0);
+	check_filter(tep, "next_pid == 0x3g", NULL, 0);
+	check_filter(tep, "next_pid + 1x == 63", NULL, 0);
+	check_filter(tep, "prev_pid == 1 && next_pid == 62x", NULL, 0);
+	filter = tep_filter_alloc(tep);
+	CU_TEST_FATAL(filter != NULL);
+	CU_TEST(tep_filter_add_filter_str(filter, "sched_switch: next_pid == 08") ==
+		TEP_ERRNO__ILLEGAL_RVALUE);
+	tep_filter_free(filter);
+
 	/* Numbers must fit in 64 bits, as in the kernel */
 	check_filter(tep, "common_type != 18446744073709551615",
 		     "common_type != 18446744073709551615", TEP_ERRNO__FILTER_MATCH);
-- 
2.53.0

