Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.129.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528149;
	b=z3bGVSdx3tHKa5R7Q2I30v3M5mhp1Dj/i1ejyhk6PIjbgUOgzBgLNbyAlV4x1EVkvnVy
	 vWUvOv0LGEH4eUu4FtAGWjeCreZ2/aWFybBFVeXVIBeB6Nk4mdzdXcapfEUSaoMujxDbe
	 bLe29irK41dSKNeDll6YSsFTIBrJH5yEioY+eBzLRtgLUqMU/UaiOVl6FnvaozYwLGWhC
	 Ky04gVLM2XZ6LoFbrxvVw4ZWvdsFwEpUjmEDnGUmB6U8l55qoL2capUkyQXbV4pR08IZK
	 G9J6euYvd3EELr/LcyHOIB4mXwKAb0/+wgYh/Di/8xXVvSJqpdNJdPo/Uo/x955ozZA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528149;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=qmG5I+tP878vBzU8MxRqkuhRkGLdCdTXLFpzgZWI3cA=;
	b=Dv2alN0FcK6uYKNtPIr8Mg82WzcM/V/VUL/hfn96OKgivW2hrcktoK3fniw/R9HiwRN8
	 EN+zzs5uX9cNCG5IY8Z61hm9lCj42VjiM1rnt84DqWGWx6bOnisCyA49dFe5QYdgngQJR
	 g80uioh+QZTdwItMe7ZDh0d/TFNL8DiZQRzvE2Cup2g7fjCaljTBfJLQnG1wqjZQAf2X+
	 pJx/mD1Y06/D33zLSwCTHRf5BS7U27ylTQorJAoz53YjLeUGAGTMAz/KCaWPnYJ9SsgQR
	 qEIg7DczNKPRUltrVqbuhb1y2wATYrYZMEZqd0F0lr7nGO87cBaw6OaA+60ukd/XVTg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=Aj0CF4aG;
	arc=none smtp.remote-ip=170.10.129.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.129.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 51535606A33F
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:26 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 51535606A33F
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=Aj0CF4aG
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528145;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=qmG5I+tP878vBzU8MxRqkuhRkGLdCdTXLFpzgZWI3cA=;
	b=Aj0CF4aGlWKXT0xNleUuMNZ8dKihax7DPDOVC67zmZkR6Fr91Z3dKVepOQkSBIZX/EFeYl
	zOFTPNNU62d0vzsn3RcBJQG5yDtgyrKnMNseGp89zBiVSjWbETLIiiz94Q8PyMCnsv37Wn
	XliIV04gorWW6VCiznIpM3dy5NsvIao=
Received: from mx-prod-mc-03.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-695-RhwlWzDbOSmebgACnOk54g-1; Thu,
 17 Dec 2026 17:22:21 +0000
X-MC-Unique: RhwlWzDbOSmebgACnOk54g-1
X-Mimecast-MFC-AGG-ID: RhwlWzDbOSmebgACnOk54g_1797528140
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-03.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 1347419560AD;
	Thu, 17 Dec 2026 17:22:20 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id E4BF130010E9;
	Thu, 17 Dec 2026 17:22:18 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 16/40] libtracecmd: Print a proper error message when receiving a message fails
Date: Thu, 17 Dec 2026 18:21:30 +0100
Message-ID: <20261217172154.749973-17-jmarchan@redhat.com>
In-Reply-To: <20261217172154.749973-1-jmarchan@redhat.com>
References: <20261217172154.749973-1-jmarchan@redhat.com>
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
X-Scanned-By: MIMEDefang 3.4.1 on 10.30.177.4

In read_msg_data(), when tracecmd_msg_recv_wait() fails, it prints
strerror(ret), when ret is negative (-ERRNO), which is an unknown
error number:

    reading client -110 (Unknown error -110)

It should print strerror(-ret).

    reading client -110 (Connection timed out)

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-msg.c | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)

diff --git a/lib/trace-cmd/trace-msg.c b/lib/trace-cmd/trace-msg.c
index ba2ca904..f8b921e9 100644
--- a/lib/trace-cmd/trace-msg.c
+++ b/lib/trace-cmd/trace-msg.c
@@ -914,7 +914,7 @@ static int read_msg_data(struct tracecmd_msg_handle *msg_handle,
 
 	ret = tracecmd_msg_recv_wait(msg_handle->fd, msg);
 	if (ret < 0) {
-		tracecmd_warning("reading client %d (%s)", ret, strerror(ret));
+		tracecmd_warning("reading client %d (%s)", ret, strerror(-ret));
 		return ret;
 	}
 
-- 
2.56.1

