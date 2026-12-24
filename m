Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=N0VXSqJ9hb8tb56tkyevf5OaMLqsMBeTWgQpE8bE3jE2uYIR+BmRAzOoMncwGzcPY+s9
	 vt/xNi3kLMcGdNdDjNiGKmn43P8AQK+RD6PfYhKTc4FN438tnlnlrMG6KK0aAar7GNCfn
	 lA6KuB84ELnPHSf0KxaU3fOTppSheyN4iFZMFGruAiNHYW+sUJKHKJz2Ca6tAsxT6g4c4
	 AJtGMOvEhyqv9J/LOyFuMS2ocBAZFUQQrCPNvUxi6vBwAHxn31wJkWGwQ9Tb4Y1FXfBo8
	 Vjb/6AbvHiaJyhMCx8mRUIC/HxVf8/iewVFCN9/thoDyfZjNZl9/zmTZ9saHG7xJI9g==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=j9XuIRrWRptaTqLrQ+ce7zg33H4MR6ZcwCPwUXfkjIM=;
	b=Cd/X8Qsb0SjEFSR2Nh57omg1IOBezWZnygl5sV1qBKVli1NYmVI499GDcn+/PhwKuGrH
	 fAc53mkKhCdPNTZ8eKdzDdgwcor9SzeF3hCZLOft7ZAghs9SMSgk5zNV7taqJbxVnBfiu
	 yfKi/hzjLZW3MkybK2nfGPLLY+I5pZ/N0BJS1nYGOuKRRSIfDyz/xEWHp3413RfyCjJna
	 f8/p3OEeCVYh82FX8VMWHvGoLou2HDMePe7WVs6nL04sdtmIc2Q0R1RMTU+8IeoycOhZ2
	 RahNGQ5kvtBIWAa+FVsKtW15m1B3U94WcV97+91p5bfOaw6Rr/ELv3aUM12K+EPW5qw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 2FEBC606A6AA
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 1EA941F00AF8;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hus-1xiU;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 65/85] libtraceevent: Do not read a NULL args in tep_btf_print_args()
Date: Thu, 24 Dec 2026 16:30:57 -0500
Message-ID: <20261224213805.2312680-66-rostedt@goodmis.org>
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

tep_btf_print_args() reads nmem values from args for the parameters of
the function. With args NULL and nmem > 0, it dereferences NULL as soon
as the function is found in the BTF. A negative nmem never matches the
count of values, so it reads past the end of args. Without BTF, or if
the function is not found, a NULL args is already handled, as no
values.

Take a NULL args, or a negative nmem, as no values: nmem of 0. The
parameters are then printed as "...", as they are when there are fewer
values than parameters. Say so in the man page.

Under AddressSanitizer, the new test crashed with a SEGV in assign_arg()
before this change, and passes after it.

Fixes: 87f30d98e3cd ("libtraceevent: Add loading of BTF to the tep handle")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 Documentation/libtraceevent-btf.txt |  3 ++-
 src/trace-btf.c                     |  4 ++++
 utest/traceevent-api-utest.c        | 11 +++++++++++
 3 files changed, 17 insertions(+), 1 deletion(-)

diff --git a/Documentation/libtraceevent-btf.txt b/Documentation/libtraceevent-btf.txt
index b35362063a2e..f0e743416425 100644
--- a/Documentation/libtraceevent-btf.txt
+++ b/Documentation/libtraceevent-btf.txt
@@ -44,7 +44,8 @@ enumerator in brackets, e.g. "3 [NAME]". Other types (structures, for example)
 are written as their type followed by the raw value in brackets; one larger than
 a long takes several values from _args_. If the function has more parameters
 than _nmem_ values in _args_, the list ends with "...". _nmem_ values beyond
-the function's parameters are ignored.
+the function's parameters are ignored. If _args_ is NULL, or _nmem_ is
+negative, there are no values: _nmem_ is taken as 0.
 
 If BTF is not loaded or the _func_ name is not found, it writes all _nmem_
 values of _args_ into _s_ in hex, without a "0x" prefix, separated by ", ",
diff --git a/src/trace-btf.c b/src/trace-btf.c
index 2af37df1fdb0..b3b684575676 100644
--- a/src/trace-btf.c
+++ b/src/trace-btf.c
@@ -575,6 +575,10 @@ int tep_btf_print_args(struct tep_handle *tep, struct trace_seq *s, void *args,
 	if (!func)
 		return -1;
 
+	/* Without args there are no values to print */
+	if (!args || nmem < 0)
+		nmem = 0;
+
 	if (init_btf_func(btf, s, args, nmem, size, func, &type) < 0)
 		return -1;
 
diff --git a/utest/traceevent-api-utest.c b/utest/traceevent-api-utest.c
index 5b1dbdb900f8..a018cbc594e2 100644
--- a/utest/traceevent-api-utest.c
+++ b/utest/traceevent-api-utest.c
@@ -3131,6 +3131,17 @@ static void test_btf_print_args(void)
 		       "") == 0);
 	CU_TEST(ret == 0);
 
+	/* No args: no values, whatever nmem says */
+	CU_TEST(strcmp(btf_print(tep, &s, NULL, 2, 8, "test_func", &ret),
+		       "...") == 0);
+	CU_TEST(ret == 0);
+	CU_TEST(strcmp(btf_print(tep, &s, args, -1, 8, "test_func", &ret),
+		       "...") == 0);
+	CU_TEST(ret == 0);
+	CU_TEST(strcmp(btf_print(tep, &s, NULL, 2, 8, "test_none", &ret),
+		       "") == 0);
+	CU_TEST(ret == 0);
+
 	/* Not found: the values in hex */
 	CU_TEST(strcmp(btf_print(tep, &s, args, 1, 8, "test_none", &ret),
 		       "ffff8880deadbeef") == 0);
-- 
2.53.0

