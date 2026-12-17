Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.129.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528148;
	b=dVEGo5ydJbkrM3mCVlqJRNU+Fpdt8PW7h6ivkP+32P/2m+Z0Vp2uX4L/akjo7W8anmN8
	 TBTonmnlmFS1VRTElPjm+JL03qG21Nv4KhMvDDK4kuKTmmOYvF4mSI0zkSofgvea2dC2l
	 KrZ48U8VQ3EoAT3em1L6wOy7kj07HlDoAdcf5Zw8fC8Gd+Pb2ACkwcau3n49b/RndH2mk
	 tJJ06B6OkHaOzXeaI7ddKcMKTcvNfJwX6PC/HqQjMEGnJGlQ4hQx2hO/q4A/vnPSMaUE/
	 ab9cD4OojJ+kdjkhq5opr6z8Cla+7Tq1mpROTXvQlreYa0T+tDrnlSzhd2Ra4/7eDqQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528148;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=4E/m+/igrkpqyP7C7oHWaSXdbP1FhL3nPmf9PWMa/ss=;
	b=apozQk1hquhL5UFTvCTjAodZJwBohYszDHsVdh4behO0tLxgBenCXJYff+TSaB34k4Ip
	 DWJLBQCiW3/OZZOFjWgEnDHHIC/rsc3fKXL3Nn+1QAi3n5lwopudmh8INtuTR61ZqG+UF
	 0Ng8t4e7rVfaXpQE2CueeUkcB8zpNpYGqP4fH/9yR1VlhlXInSCvB4VYRAP64Ugk8K9TW
	 IjFuT2E7VPEOtKBPwbhtm4ra4zFcX08KEstSvIFP+hxAQ+ibiJ/K5dM+ZmP3gJFNrTkxs
	 Yi/gHJw0xxOz8XY0905QMlZJsd3uCF0V+kxi1rimiMBtD14yXTg67OqekeWS+yRL6Bg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=ON6MKJTw;
	arc=none smtp.remote-ip=170.10.129.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.129.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 5FB7F606A687
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:27 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 5FB7F606A687
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=ON6MKJTw
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528146;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=4E/m+/igrkpqyP7C7oHWaSXdbP1FhL3nPmf9PWMa/ss=;
	b=ON6MKJTwlmiUfX6rEeeDdKnD2jK90leHjU7R/ulDlnv/Lj6AQJ8ZbsT1/MBDnSmhpNnaj1
	USKG/C1VfKdRGZWjB1UxJ2jXjSEIc8TGm69TqMjPFlZ3YtwtCCGgS5N/lNcutlWxQkB/se
	ypYNTBh36kR1QTvGaL6Bb8rKCo1pxjM=
Received: from mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-35-165-154-97.us-west-2.compute.amazonaws.com [35.165.154.97]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-687-FHyFGvozNo2QlOgoa8yEOA-1; Thu,
 17 Dec 2026 17:22:22 +0000
X-MC-Unique: FHyFGvozNo2QlOgoa8yEOA-1
X-Mimecast-MFC-AGG-ID: FHyFGvozNo2QlOgoa8yEOA_1797528141
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 7462718004E2;
	Thu, 17 Dec 2026 17:22:21 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 6C2C530000E7;
	Thu, 17 Dec 2026 17:22:20 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 17/40] trace-cmd record: Prevent a null pointer dereference in tracecmd_msg_handle()
Date: Thu, 17 Dec 2026 18:21:31 +0100
Message-ID: <20261217172154.749973-18-jmarchan@redhat.com>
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

In tracecmd_msg_handle(), if the connexion fails right away, there is
no msg_hangle to close. Make sure msh_handle is not null before
calling tracecmd_msg_handle_close().

Fixes: 52946308c37e ("trace-cmd record: Prevent memory leak in setup_network()")
Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 tracecmd/trace-record.c | 3 ++-
 1 file changed, 2 insertions(+), 1 deletion(-)

diff --git a/tracecmd/trace-record.c b/tracecmd/trace-record.c
index 383938b2..b87d869f 100644
--- a/tracecmd/trace-record.c
+++ b/tracecmd/trace-record.c
@@ -3911,7 +3911,8 @@ static struct tracecmd_msg_handle *setup_network(struct buffer_instance *instanc
 
 	if (sfd < 0) {
 		free(thost);
-		tracecmd_msg_handle_close(msg_handle);
+		if (msg_handle)
+			tracecmd_msg_handle_close(msg_handle);
 		return NULL;
 	}
 
-- 
2.56.1

