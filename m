Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.129.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528152;
	b=XpoMebRlEzFoDb2gbxpUd14vZ30vOFIavpzoKhIP5C3OCm18G2jNHdpll0zoUOJ0t6dt
	 mEV4fp9qFF1hjA1fe+ECpUv3mV9oIpd/BAfTAeYPfNFWvgb9dABAFlS+GEksMdSKA+Yud
	 fH+R9PDJzJnhrYunplwPe8fNcYcQz9MceUJ7pGAOBN/5bpMMxfDpKZIo4iNtp3DzgnHaa
	 q1eyx/oGcDyyNISh53xiH/NuDbA/Q8yhT4NpxqI5JQ/hU1++19yrW0lIHPO3v6XXHu6xW
	 Dub84VoxqAFAzeRnybzUNFEP/eLHQO3oZypif6ZuGNX9xqqdg5qjZgJKARznJ6O0WHA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528152;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=I9GHTgXo4c0rs5pJHhI9ynwPOVxyAbiTWjICIPVNfBo=;
	b=wxlQVZG3MPBE4Ht45dOAgSMG/8aH+OPYQXWBY1fnx7g0PMClabK5J3ZcMaybNPOwyX2V
	 Uah6MYYwDetlgbq8buT8jomDNLCIPNzYkIG+bTxTmSUPHKvSBUDWi5BxKGgTdoPIn10P+
	 W9s+FxPX74fIgHCYx6VXY9qOY41DP4IPwFoq2yDv+00jkKkhxcPJCUlUdWN9vXu8h3g1w
	 lOd5ByHN0M5UjfcPR4zmeYGqCuAr+vunVLu4KEk+g+GzWICOIHXG/v3xT/cI5/DXLEMGo
	 QYr6V4c0qUDE5+8DYoAh69UL4XqNL1f/njBdzAavc03Cbhs3uEuP0XdyqaViubW/MVg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=hc9ys6I3;
	arc=none smtp.remote-ip=170.10.129.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.129.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 5FB44606A684
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:27 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 5FB44606A684
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=hc9ys6I3
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528146;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=I9GHTgXo4c0rs5pJHhI9ynwPOVxyAbiTWjICIPVNfBo=;
	b=hc9ys6I33NYHOvZ2vAkUiJtFUw5kBSzgNcrh/LbCyN0Gqg+VJyuuG7FOBLdCsdfIgyuBvK
	P8KWEfbJEyA3Q50g8FSUFManGxfGtmU2V8znXFJ0O634788kJfUStFFIYgNkIGolbxn4SC
	aZ8gnN89YSQVIbCaclYWPyIQTnzrj0Q=
Received: from mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-235-VeJS7w-gPxC1d6TH8O7dOw-1; Thu,
 17 Dec 2026 17:22:23 +0000
X-MC-Unique: VeJS7w-gPxC1d6TH8O7dOw-1
X-Mimecast-MFC-AGG-ID: VeJS7w-gPxC1d6TH8O7dOw_1797528142
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id C903719560BB;
	Thu, 17 Dec 2026 17:22:22 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id CCC4030010E9;
	Thu, 17 Dec 2026 17:22:21 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 18/40] libtracecmd: Prevent buffer overflow in ntoh_ptp_results()
Date: Thu, 17 Dec 2026 18:21:32 +0100
Message-ID: <20261217172154.749973-19-jmarchan@redhat.com>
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

In ptp_clock_server() we receive a struct ptp_clock_result_msg over
the network and the pass the result to ntoh_ptp_results() which then
proceed to trust the value of the count field of that struct to access
trhe samples array. This could lead to out-of-bound access.

Make sure that the size of the message received is the one expected,
and that msg.count is lower than PTP_SYNC_LOOP.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-timesync-ptp.c | 4 +++-
 1 file changed, 3 insertions(+), 1 deletion(-)

diff --git a/lib/trace-cmd/trace-timesync-ptp.c b/lib/trace-cmd/trace-timesync-ptp.c
index 7ad9df6e..4fdb7329 100644
--- a/lib/trace-cmd/trace-timesync-ptp.c
+++ b/lib/trace-cmd/trace-timesync-ptp.c
@@ -608,7 +608,9 @@ static int ptp_clock_server(struct tracecmd_time_sync *tsync,
 					  sync_proto, &sync_msg,
 					  &size, (char **)&results);
 	if (ret || strncmp(sync_proto, PTP_NAME, TRACECMD_TSYNC_PNAME_LENGTH) ||
-	    sync_msg != PTP_SYNC_PKT_PROBES || size == 0 || results == NULL) {
+	    sync_msg != PTP_SYNC_PKT_PROBES ||
+	    size != sizeof(struct ptp_clock_result_msg) || results == NULL ||
+	    ntohl(results->count) > PTP_SYNC_LOOP) {
 		free(results);
 		return -1;
 	}
-- 
2.56.1

