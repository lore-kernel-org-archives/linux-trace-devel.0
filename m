Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=100.103.45.18
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798148290;
	b=ezpuKcYOJ7VWtE3e9N51T804g6/xoakSIyU9BFsTQPphMyXO/FV1YO4IRj1Vfk6CXbig
	 hWpsdMwamyq1No2t103vysfZkBglcePfI1rdCVDz6/hetNyvztV/SQYeGnkKR2/5k48Qv
	 b4/AbTBAqK7zgjVD/9rvRjy9Zem4EAaHX9gRG+NmSTUYa6Bplef3ILi+VErNyLeRCNxx9
	 z/vZrczPeJ0K7GssRZcsz0Psg28dlkZCSrnSMlRAOeNE9l0/gojgt6HW7s8V/2450ihsv
	 Pokh9Gmat/qS6eTG16iaH+Qh+iGa4fPeYfid96OC1Gh8VbtGxsnfdxNdAPIPmZCDeBA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798148290;
	h=Received:Received:From:To:Cc:Subject:Date:Message-ID:X-Mailer:
	 In-Reply-To:References:MIME-Version:Content-Transfer-Encoding;
	bh=6F5TyhzRryZQSjRNOSofLRV/+sqGMnx+E9K+1J+ijXY=;
	b=WOtvfHj28GFxZJGgCCURB7Wbv2dgncpx/pIzh+WBAFX7b63EnBXkS7cMtdpviBMVOmt/
	 Veytxz9Bxu82disfMMXra9pml4RuBalLSQJYOrVaUCY90+F7UOVOqunZPxODX0MtjNEa5
	 Ij7p6cuJhBiePGctikzjTVxP1l34B9EtfH+Ba2NEBicH+DGleXXQnyx4EJFB1B7q1vjI4
	 vlAT5wkp92KBt2l/QQfjQT5GIDY7hwgwg+GC2pmMMuEZ0suCepdAyCfyPTDYUEovhf5UG
	 datiCKfrePaFZdnj+4unOuMGRDgVHRSLTHmw4OssqyUtfiZFwpCNuDHV4Hd6o5QeUAw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	arc=none smtp.remote-ip=100.103.45.18
Received: from smtp.kernel.org (quasi.space.kernel.org [100.103.45.18])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1))
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 14DB4606A6AC
	for <linux-trace-devel@vger.kernel.org>; Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: by smtp.kernel.org (Postfix) with ESMTPSA id 07C8F1F00AF9;
	Thu, 24 Dec 2026 21:38:10 +0000 (UTC)
Received: from rostedt by gandalf with local (Exim 4.100.3)
	(envelope-from <rostedt@goodmis.org>)
	id 1xgqVl-00000009huX-1OgI;
	Thu, 24 Dec 2026 16:38:09 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: linux-trace-devel@vger.kernel.org
Cc: "Steven Rostedt [BOT]" <skippy-the-bot@goodmis.org>
Subject: [PATCH 60/85] libtraceevent: Sign extend negative ints in tep_btf_print_args()
Date: Thu, 24 Dec 2026 16:30:52 -0500
Message-ID: <20261224213805.2312680-61-rostedt@goodmis.org>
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

tep_btf_print_args() prints a signed integer argument with "%lld", after
masking the value to the integer's bits. A negative value narrower than
64 bits is not sign extended, so an int of -3 is printed as 4294967293.

Sign extend the masked value when the integer is signed and its top bit
is set.

Fixes: 87f30d98e3cd ("libtraceevent: Add loading of BTF to the tep handle")
Assisted-by: Claude:claude-opus-5-5
Signed-off-by: Steven Rostedt <skippy-the-bot@goodmis.org>
---
 src/trace-btf.c | 7 ++++++-
 1 file changed, 6 insertions(+), 1 deletion(-)

diff --git a/src/trace-btf.c b/src/trace-btf.c
index 45583434982a..2af37df1fdb0 100644
--- a/src/trace-btf.c
+++ b/src/trace-btf.c
@@ -639,8 +639,13 @@ int tep_btf_print_args(struct tep_handle *tep, struct trace_seq *s, void *args,
 			bits = BTF_INT_BITS(encode);
 			offset = BTF_INT_OFFSET(encode);
 			arg >>= offset;
-			if (bits < 64)
+			if (bits > 0 && bits < 64) {
 				arg &= (1ULL << bits) - 1;
+				/* Sign extend a negative signed value */
+				if ((BTF_INT_ENCODING(encode) & BTF_INT_SIGNED) &&
+				    (arg & (1ULL << (bits - 1))))
+					arg |= ~((1ULL << bits) - 1);
+			}
 			/* Print unsigned ints as hex */
 			if (BTF_INT_ENCODING(encode) & BTF_INT_SIGNED)
 				trace_seq_printf(s, "%lld", arg);
-- 
2.53.0

