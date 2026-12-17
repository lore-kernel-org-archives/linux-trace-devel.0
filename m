Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.129.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528135;
	b=huv3lC1z9+SNf20z9/1PoA2UdqknCJKAqA5ICkaIW71OMLfl/k0ddgFLErMPtDFaBpMd
	 MwH5g8iFwEW0/0PLUPclKEdI2OYoJjNM4NqOVTpfBOcnbHuUcEhEvaB/9rRe56lmdVEJY
	 fCfrMZdcgj3y4AJOKX/YQqD4F6NHTZtiZNze2Dre8phTtjxtJ0sM3QiHPnIgGdOd2pc+Y
	 IfhBFk1ciCYH89AkN2oV1A4Q2myd28pnxAPUPoHbu0XrpAGH3akas3EE+gytSPp3D7fmQ
	 Y0gJqbGR0Db/FRMuyLBUBSrr12TjtnN+4KxX4YNpNtJRQ4yIBAfke925y8Q63x7MRUA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528135;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=0NepT+um0Mp0HR7PXurVTKmn2UaPlDZpwzdynNIBuTA=;
	b=U2w6/WiP6Dj0gm6IG3eOC4/2UBvW1GbTmjYGel4pZyquM4k4qKuCnmjvlDvBflCJt6qa
	 cktkPDcNPijC++3lQewfxTamPuf5TenjEQjaG8TlhEJfoBdOg2dj7s6ZvwPVvB/rTfZVE
	 GnZnr77ePcNdcgn7I6QRTsH6mBjXrugMh6pe1NUQERdq8Uy2dBv+gQnBmdqJj4UfpIE2T
	 h4+PtF0Gu03g7Lw2UW4EDOKeXvHTT+5OKzNR5SOIs0yavhJEiNReHuv2ihtCOmdKvvDb9
	 zipChaJlyti0b7GV2QAzpIOWvjVJ/bhtloVoRzQsXIpvMK8xkbWaPZayEMR6ma4IIuA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=OJSf3Egy;
	arc=none smtp.remote-ip=170.10.129.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.129.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 41348606A684
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:12 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 41348606A684
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=OJSf3Egy
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528132;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=0NepT+um0Mp0HR7PXurVTKmn2UaPlDZpwzdynNIBuTA=;
	b=OJSf3EgyKtVesy8C1lOFFFFvz/PjWIyUSoLsgw4Q0CjTI27/oEUL91T3e7J6IUvuErgkj1
	07AygfRYMkzkxSxgl4e0DkAd1wg/p5d25/hU9b7hRzkbOz2fYMRzY3sAsiHK1CYvxxVd9W
	6cjLeDHjD0wDbCVatG9YhPgOh9Xs4iw=
Received: from mx-prod-mc-06.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-35-165-154-97.us-west-2.compute.amazonaws.com [35.165.154.97]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-393-6gKhYMpvME2hDrR4NAURnw-1; Thu,
 17 Dec 2026 17:22:08 +0000
X-MC-Unique: 6gKhYMpvME2hDrR4NAURnw-1
X-Mimecast-MFC-AGG-ID: 6gKhYMpvME2hDrR4NAURnw_1797528127
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-06.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 6297A18004D8;
	Thu, 17 Dec 2026 17:22:07 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 64B9C30000E7;
	Thu, 17 Dec 2026 17:22:06 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 07/40] libtracecmd: Fix the memset size in tracecmd_map_vcpus
Date: Thu, 17 Dec 2026 18:21:21 +0100
Message-ID: <20261217172154.749973-8-jmarchan@redhat.com>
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

In tracecmd_map_vcpus() vcpu_maps is reallocated for every guest, and
the room for the new guest map is zeroed by a call to memset() each
time. However, the size argument of that memset() call is wrong:

map = realloc(vcpu_maps, sizeof(*map) * (nr_vcpu_maps + vcpu_count));
if (!map)
        goto fail;
memset(map + nr_vcpu_maps, 0, sizeof(*map) * (vcpu_count - nr_vcpu_maps));

That doesn't make sense. Not to mention that vcpu_count - nr_vcpu_maps
could very well be negative.

The size should be sizeof(*map) * vcpu_count.

Fixes: 14a7aca5f90e ("trace-cmd library: Add API for mapping between host and guests")
Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-maps.c | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)

diff --git a/lib/trace-cmd/trace-maps.c b/lib/trace-cmd/trace-maps.c
index 02c23a52..bea4085e 100644
--- a/lib/trace-cmd/trace-maps.c
+++ b/lib/trace-cmd/trace-maps.c
@@ -81,7 +81,7 @@ int tracecmd_map_vcpus(struct tracecmd_input **handles, int nr_handles)
 		map = realloc(vcpu_maps, sizeof(*map) * (nr_vcpu_maps + vcpu_count));
 		if (!map)
 			goto fail;
-		memset(map + nr_vcpu_maps, 0, sizeof(*map) * (vcpu_count - nr_vcpu_maps));
+		memset(map + nr_vcpu_maps, 0, sizeof(*map) * vcpu_count);
 
 		vcpu_maps = map;
 		map += nr_vcpu_maps;
-- 
2.56.1

