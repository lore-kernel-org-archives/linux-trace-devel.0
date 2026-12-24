Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=KSbEe8vh7JR50p25yj4barZk3qYS9vozjBhhC9zYcrTHgg2K/XPNz5eSTDffb8ZbkoOr
	 c8fph/oIfgBPPdLhFob/pY09TfdLlAf+4+z23ZaXMUNWKg60KAoZg+pZD61S56a/bdIcb
	 qTyndSdnjpO5LEvBsR+36nF1N2I4bGi8K0sRFAdsKoal+b24pjegUbPgd89Uxs2I5Wiky
	 Q5EwyiMfUIOSV5U+SbMY76eE81T0COh85pCYGQ4Q0jQUnXlTHvPmfIxR5zM4NpLb9Fpm6
	 CQNmz9PbzdHqpotZFsCAFa3JIGQkDjoWNSgbAUMk+qVm9KhSQSmb/P806HDzJGOL1ow==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=77/sjJSCO6OGa6IuGFTeSxK/i08DGo5lDZHiu+VLqB0=;
	b=Gkg3kOF65d5jvZ93g2kRICA0PpU3uOY5g+m3JuufTek1NUak+/OF13j5NNqtcvNdg5UM
	 erzHRpRk31sfJtDXkVrZm1TXmrD8dLjjwHk+IhlSGnyPhy4sj/aE2dU855wxXaGlhuY9x
	 n9o5KEQyGJyeVNrWwkiRX56JKDCh4D+HNX3Fs4DzvNCNnePTWl0Ta2sHNJzZQf81gfiHj
	 I2tZjWslenyB+lku3bR0eNRWpNDJaaMRTspv+irMI7dZ4NgLVRU63ou3uXQGBKVr/FGmx
	 ZqZCJP/iomP1MMe1JXUHCa3x6vHJgEkkfbDfPwFYPoYmRkwXdGSkMLlRLY4vzd8tYFw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 3C3E0606A6AB
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 299CD1F00AF6;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009hux-244z;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 66/85] libtraceevent: Free the tep_btf descriptor in btf_free()
Date: Thu, 24 Dec 2026 16:30:58 -0500
Message-ID: <20261224213805.2312680-67-rostedt@goodmis.org>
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

btf_free() frees the types, functions and raw data of a tep_btf, but not
the tep_btf itself, which btf_init() allocated with calloc(). Every
tep_load_btf() leaks it: on failure, when BTF is loaded again, and at
tep_free().

Free it too. All callers drop their pointer to it after the call.

Under valgrind, the unit tests lost 72 bytes for each of their five BTF
loads before this change, and none after it.

Fixes: 87f30d98e3cd ("libtraceevent: Add loading of BTF to the tep handle")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/trace-btf.c | 1 +
 1 file changed, 1 insertion(+)

diff --git a/src/trace-btf.c b/src/trace-btf.c
index b3b684575676..3a60a46d9dde 100644
--- a/src/trace-btf.c
+++ b/src/trace-btf.c
@@ -239,6 +239,7 @@ __hidden void btf_free(struct tep_btf *btf)
 	free(btf->types);
 	free(btf->funcs);
 	free(btf->raw_data);
+	free(btf);
 }
 
 static struct tep_btf *btf_init(void *raw_data, size_t data_size)
-- 
2.53.0

