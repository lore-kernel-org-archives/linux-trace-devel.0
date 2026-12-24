Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=H4JbViHaYJftFJu+ZfOd68eio+hapdwJo2RSaiFf/Y9tcV6juW5fgvWKN0tye26eHOvU
	 EgQ/EvOX9QirH+HPB0qa4SMGLzJzLm4zAAgjhqAZDZyHeXUJ8W36NGibAmxAK5uuqUdhp
	 vv0Hi+aR7PKEkm2ohZUoHaHYdppn+urfaiVcUMwRZPWastAa+dvkE8POXpHNplhRg1fxj
	 gPAtVhIUfHkQuOeQFCKXGmTfZRyv0erdUlzzVEHHkfUMfu3cOtZiMCFPydST4cHOpk7+n
	 IMeuy72pizsFbPgGAZEqx12aEIHAsIInB28+SdExR5xuqNICMtLIOItqXrQeJFqxtKQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=CzoK8dgvi2xR04eVzM8Sn2lBvgWS9hCYXiQjBt+Be+I=;
	b=o/Frx3QG9SMqg6AQccoavJ0oT6B5lSEPsm85FLgHCB5nvD1Sz0lAodNsVCR0Ig5PB/Aw
	 ahZOTiN1eQM2Xjb8Xi/3RovhhpffgZ1sPumtNcbp9fL0JSl2yPUcSTzFjA1ac0iijF8Wd
	 V9uZUgKYU6HOVwxpYJc/7WhQLYsXJERLkIypNSwexQTVsNXG0sxCW/PQZ1bvWVoU732hl
	 y2qOER9ll1m035ncHvmvbtSb0KiWq5kuPJSEBqFIsyZpKj3lHwdY/BzA/45+ef17WWupp
	 7dBXuT415mKn2TfiT7XiDJn6xT7vTKJH8Xod1Il9EwRT7/Iy3vIVd31yd/8YtniASDg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 4620B606A6B4
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 375D41F00AF1;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hv9-2KfL;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 68/85] libtraceevent utest: Do not initialize the suite's trace_seq again
Date: Thu, 24 Dec 2026 16:31:00 -0500
Message-ID: <20261224213805.2312680-69-rostedt@goodmis.org>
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

test_btf_read() prints into test_seq, the trace_seq the suite's init
function already initialized, after calling trace_seq_init() on it
again. That allocates a new buffer over the first one, which is then
leaked.

Reset it instead, as the other tests do.

With this, valgrind reports no leaks for the unit tests.

Fixes: 0294b73f17e9 ("libtraceevent utest: Add simple test to test BTF parsing")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 utest/traceevent-utest.c | 3 ++-
 1 file changed, 2 insertions(+), 1 deletion(-)

diff --git a/utest/traceevent-utest.c b/utest/traceevent-utest.c
index f181ff965807..bd297f179dff 100644
--- a/utest/traceevent-utest.c
+++ b/utest/traceevent-utest.c
@@ -699,7 +699,8 @@ static void test_btf_read(void)
 	}
 	close(fd);
 
-	trace_seq_init(s);
+	/* The suite's seq is already initialized */
+	trace_seq_reset(s);
 	trace_seq_printf(s, "%s(", func);
 
 	CU_TEST(tep_btf_print_args(test_tep, s, args, nr, sizeof(*args), func) == 0);
-- 
2.53.0

