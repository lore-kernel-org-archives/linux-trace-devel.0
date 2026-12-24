Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148289;
	b=1H20c02J31ZgJLDB2CPH/MXvZS4anxK8tUvFZNgquqTngZkqu+7HQx3YOfJIjItKD7/f
	 me7FlkJBE9oM79+dTXR1VNP1V4MGyRkoL911iM1ILhe7XQDC5TPilII0AUxofyCHfGefX
	 gSqQOEEi+Y/fZ4BOW0W1uFDV7rxyAX4lmPlMiMrSCyr1hyWvp519py/7b+wrhIbdrf/GH
	 gvaSVqqN9bJA3wZIOvYwa0ddRR7ofWaC38OTLdeZ7I6Qcrczq11umyZF22tiEjFT5ZbU4
	 FCmCq7imwbFvAe+njfhD6fyMTqfdh9RyD8SVq44yQD6FX7wylltijazEhVqA/KY2Xug==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148289;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=VuxEDOE8T/j9912Vsxzf/hrMXru00kLNXcw+sL57SCY=;
	b=apmCbFBlzOxWU+pvOEvPPOAaSFHiz5edIrLngsPGuZzsH0Z2+k/7i2hhNkUANXr/IOTk
	 Vng1a71TgYQ+sGogilL/D7TnHCfo5IX6WIgxe3pQWn/oX4pcOApxasWU79tfy9yKk/ERH
	 1rnjJ03PkioG6prn7bI9Tu7Zi70/zfD0xkfCtLcdLHwRg092ZsFVhk3hgOSoCOhWad1ye
	 5MRfGevZ5mPzLsByPEecbKw5y1lNn13WqjKL8dscGw9cSatOv08GTbWHEDdNj0M8Ux/ox
	 XSq/PhBeben9O1L/MthtXBaGDgRxIAK1kOdmzzen4BS168oPTUp9qJuoKuH9lIeQMPg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id BAFEA606A690
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id AA70F1F00AF4;
	Thu, 24 Dec 2026 21:38:09 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009htc-0AeA;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 49/85] libtraceevent: Make boolean plugin option values case insensitive
Date: Thu, 24 Dec 2026 16:30:41 -0500
Message-ID: <20261224213805.2312680-50-rostedt@goodmis.org>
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

update_option_value() makes a lower case copy of the value given to a
boolean plugin option, so that "TRUE" or "False" can be used, but then
compares the original value with "1", "true", "0" and "false". Values
that are not all lower case are ignored.

Compare the lower case copy. In the unit test, setting an option to
"FALSE" or "True" did not change it without this.

Fixes: 5374e0e30b56 ("tools lib traceevent: Make plugin options either string or boolean")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/event-plugin.c | 4 ++--
 1 file changed, 2 insertions(+), 2 deletions(-)

diff --git a/src/event-plugin.c b/src/event-plugin.c
index 89df336504e2..2520686090a5 100644
--- a/src/event-plugin.c
+++ b/src/event-plugin.c
@@ -82,9 +82,9 @@ static int update_option_value(struct tep_plugin_option *op, const char *val)
 		return -1;
 	lower_case(op_val);
 
-	if (strcmp(val, "1") == 0 || strcmp(val, "true") == 0)
+	if (strcmp(op_val, "1") == 0 || strcmp(op_val, "true") == 0)
 		op->set = 1;
-	else if (strcmp(val, "0") == 0 || strcmp(val, "false") == 0)
+	else if (strcmp(op_val, "0") == 0 || strcmp(op_val, "false") == 0)
 		op->set = 0;
 	free(op_val);
 
-- 
2.53.0

