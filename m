Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528135;
	b=smNHysH9OWzSL7EuSvJzxU3ivBD/QWLLZlEU/sm2dcn5eOZw804KJ0LguSIvMfjcw8Cx
	 rORdn53RRPfg70Bo7T0DlaCwaUCSd6CnIqUg7CSjAB9p0yk7SQpXrojVct0e5F2WeznXD
	 qKfCTDBy8+KjJnnpOaitGpfIfI4m4JTDYGVeYHW+KCEzBRaI4Ps6fHzD1Lgl1xByjSN7N
	 bToKahlMCwB5P2MHucUlZbSDFcie39aRLZ9OE+h6/JvtWdfTlEB8zeMq+tip3GBeHiKpY
	 8jNECSnsv7mehWMTugNo7lPMQjNP1iCTHUfmDIEA3135ARVw+KihNn4fsgZnXRihk5Q==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528135;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=RupcHAxflMsBhUgOxopmus6TCamrp3Mlgl5yzdisLSE=;
	b=x9yirGNGaM9H9QATleuLmwc95hZe5Q/YIpnfpvnSokO3QxOJJZ2t3AWyKEPSRGk6/0q7
	 v4PF4XLZREmMlNhJ3yQr0ZvuaarZ7R3e5S/1C5Ag8M9fndfvTQer3kYIerM9eZ5y6HSet
	 TuS4wsTIZt7Xx/EViCVZO7U9gCZA9R66WWEZq8tpaliegkUNAcCNmDgA3UpoxWRjkwpm9
	 OfN+zVWNbz6Fy+h0ZXWe835apkzyQwgls/m8QWVXWCWwWzdRM/AH111qktZEuZdedfS8m
	 cXfrkeBgYntfLOMPKK+xSaQIsp6zkCy0tLWHdn3YR7oj4TGi9dBh5RFz+W81z2w8I6w==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b="V/bRtGTm";
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 60AB4606A685
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:12 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 60AB4606A685
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=V/bRtGTm
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528131;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=RupcHAxflMsBhUgOxopmus6TCamrp3Mlgl5yzdisLSE=;
	b=V/bRtGTmeme7WqCCy/p06Pdm19jI4qdqv5ZbrTX7zduckNCOTg7+Wrzm3e8u+MDCd2r6ZK
	X5yRr3+CMT2ztb+J3hBjMsTQEl5ZDxy1jJdpH1vMXvXQTSNan/i2tk8vVzWrKjJmRv1z7a
	jPYnD67mWB+6mEW/wFsjVOyqEfIDH4k=
Received: from mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-376-5C7lZDpROTKfB2X3qbiMJw-1; Thu,
 17 Dec 2026 17:22:07 +0000
X-MC-Unique: 5C7lZDpROTKfB2X3qbiMJw-1
X-Mimecast-MFC-AGG-ID: 5C7lZDpROTKfB2X3qbiMJw_1797528126
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 0D573195608C;
	Thu, 17 Dec 2026 17:22:06 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 060953000F09;
	Thu, 17 Dec 2026 17:22:04 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 06/40] libtracecmd: Make sure map isn't NULL in tracecmd_get_cpu_map
Date: Thu, 17 Dec 2026 18:21:20 +0100
Message-ID: <20261217172154.749973-7-jmarchan@redhat.com>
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

Check that the map returned by tcmd_get_guest_map() in
tracecmd_get_cpu_map() isn't NULL before dereferncing it.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-maps.c | 2 ++
 1 file changed, 2 insertions(+)

diff --git a/lib/trace-cmd/trace-maps.c b/lib/trace-cmd/trace-maps.c
index d445ffea..02c23a52 100644
--- a/lib/trace-cmd/trace-maps.c
+++ b/lib/trace-cmd/trace-maps.c
@@ -169,6 +169,8 @@ struct tracecmd_cpu_map *tracecmd_get_cpu_map(struct tracecmd_input *handle, int
 	int cnt;
 
 	map = tcmd_get_guest_map(handle);
+	if (!map)
+		return NULL;
 	/* Make sure it's for the guest handle, as this could be a host handle */
 	map = map->self;
 	cnt = tcmd_get_guest_map_cnt(map->guest_handle);
-- 
2.56.1

