Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528169;
	b=VD4rrs2nYlAvWn+8g0QlgXNO/3xGS5M6u71aKLN5tUMaIeMWvtdkulVe1M6cqC2SgPM8
	 8vEeuNHCCdPbU5brVv9C3HdpbXqEyNpGHLoOsytarXeLwSmxhOOg7MrF67JRuHidgIkbG
	 o6wajDmVsMJmP0jg+HlegnW6emVmfZN719jK1jFfbFgIHABYzomrxpGPmVgenARlkg/I0
	 5DlDOLFSasYEqkvX7wTKHEn4uHcD3q+d5peFDRvBjjLS0q37/t5pUCyHYkFrRuKmFEFxs
	 VMsglB13JADDeUcVbLEIudS1GaONbQJUXe7ql4fCuNI5c+ktv4e3Iw04AVdpL6mWL3g==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528169;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=dWgie9zpOAEE9tgL5sOotdfGlK43pR+GqM0js85Fg6c=;
	b=SBFsnnMIprvRz6w1OjZUrDz953hYTba5vl10EsAFrWfALJ1aIZ8H4puXZP9k7Vh+rXSz
	 0JkNj11Xx8BfLmtGmSKLf6nlihlv1B+nM9+COBk4kf/CmAufeD/tX9L3Vi35j6BsIJy5F
	 zdkiSYpBSioU9thl0e0tEDNKIzaYJ6furywcqBwqhHtrqwiPJsiRNeHPti0chVFsUME8Q
	 LVPHQZQgUGko9sFs2tgGq5Daw9XqQLTsw92fC/8iHU+rRCeMsKzbjEN7ttK4nad6Cfmoi
	 hBQ1TE+BQjBW7Q3w62tjCo74ND30Z+BkDNG60HdG/exv+BPJB5HEphSJ76q9aKmVaWA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=FDgspGgP;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 3153A606A683
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:47 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 3153A606A683
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=FDgspGgP
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528167;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=dWgie9zpOAEE9tgL5sOotdfGlK43pR+GqM0js85Fg6c=;
	b=FDgspGgPIeQna0ZZcyzvVEITJcYFc56j4SDDqNw3sMX43PdX8+E7kH80YM2ASmbmYbiMxQ
	OuCV2mqvuBm9MVD+JQJCAr3O6VpqHGCa7l5tGu/hz+LA1ust6D6Hh68ocAXhEZ59YZQiai
	W7NwVbs7SQ35s/lPGMk2fhfpebxC810=
Received: from mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-35-165-154-97.us-west-2.compute.amazonaws.com [35.165.154.97]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-80-SoDArPcvPWeaSxBaR-lslQ-1; Thu,
 17 Dec 2026 17:22:44 +0000
X-MC-Unique: SoDArPcvPWeaSxBaR-lslQ-1
X-Mimecast-MFC-AGG-ID: SoDArPcvPWeaSxBaR-lslQ_1797528163
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id B299718003FD;
	Thu, 17 Dec 2026 17:22:43 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id ACF6E30000E7;
	Thu, 17 Dec 2026 17:22:42 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 33/40] libtracecmd: Check that nr_args isn't zero in get_trace_req_args()
Date: Thu, 17 Dec 2026 18:21:47 +0100
Message-ID: <20261217172154.749973-34-jmarchan@redhat.com>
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

In get_trace_req_args(), if we receive a zero nr_args, the function
nonetheless succeed and return a non-null argv although it is empty.
Also args_buf is leaked in that case.

Have get_trace_req_args() fails if nr_args is zero.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-msg.c | 4 ++++
 1 file changed, 4 insertions(+)

diff --git a/lib/trace-cmd/trace-msg.c b/lib/trace-cmd/trace-msg.c
index 332fee80..8739b1b7 100644
--- a/lib/trace-cmd/trace-msg.c
+++ b/lib/trace-cmd/trace-msg.c
@@ -1267,6 +1267,10 @@ static int get_trace_req_args(char *buf, int length, int *argc, char ***argv)
 
 	memcpy(&nr_args, buf, sizeof(nr_args));
 	nr_args = ntohl(nr_args);
+	if (nr_args == 0) {
+		ret = -EINVAL;
+		goto out;
+	}
 	buf += sizeof(int);
 	length -= sizeof(int);
 
-- 
2.56.1

