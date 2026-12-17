Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528160;
	b=HoANqMinovDjHqGGOPJdQFpvObKugEsIQjFGl8TQ27+zHGp1Ygi2xNQWkpzl5OxJWSd8
	 V7+rDTQoqIY6ZWyz1OITHgf9JFJdBFbxBXQj+JFl51wDbtnJJs4o3Atuekn9xq7ZX6aK3
	 xaIz0P4rKFhB4DaYJm4fZ0VB9JXJB1145jDGRSr9KvbLBB/4IG/OoUF6tKFGuSorKTFiv
	 mG+tAyEojkI5JZEGUht92Ac/26Yy3hovsevfz66jlJn4VD96C5hsY3EZpHZcTjkUPuBY5
	 joLayHvPQscmrtsFcpaDUsQwe5m5vz6/FhdMWRhud8D3y84J/xMS8MgnOnjM8Imal4Q==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528160;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=xST8Iqsvh4YJVDCy7yOdJYbCK2J9w+w4Nus/qGcDPNQ=;
	b=AqzXqTJNoKe6UEjJHexLobC913HaBFRvxCxYNMHnOFuGa5EsX5rwNGluHfK5dsFpFFRt
	 wcOeZzsVjyer6mpKKtEJkXt3+4k1u25XoSXV6KzFtjLmqCffYzn9NmRxLsNkJWKkJy9T1
	 nWZOhcmqyAFl/vYGbGNXaSbP8ClHSQFWztvZtvXmVhnokapjuY1LomrDvDvUl46WZ3hCP
	 +rDtNZKk8jvjomttY6rSf9xqpeF5NjJzEjQGnCt/m0b/6hhuGRj7FjRWb2DFwpVtszLbp
	 /0H4QBqTAC27TV+lw3FYaWUpvrhQas26evVdKPvrul+3mGTj3hQX/BHkdddheoqch9A==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=DX3H2lkD;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 861C4606A688
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:39 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 861C4606A688
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=DX3H2lkD
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528158;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=xST8Iqsvh4YJVDCy7yOdJYbCK2J9w+w4Nus/qGcDPNQ=;
	b=DX3H2lkDznftHc3m4RrPVansnwbb+ajlGwRJ3mHFv8kAp6zsa3DsmT2euVFVRiDEq3AMtv
	+6/Ivxzd0IUUAfQNH/POGqrLHRZvsfD4rZcuEPkdFtqHrEmk6eqyRCW+CcOYmtBsly2606
	oNy8SrTw54/6x9GsVmHS6jUzZ45oQwE=
Received: from mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-35-165-154-97.us-west-2.compute.amazonaws.com [35.165.154.97]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-650-C2taRAYWP3Swp4-gWA2upw-1; Thu,
 17 Dec 2026 17:22:36 +0000
X-MC-Unique: C2taRAYWP3Swp4-gWA2upw-1
X-Mimecast-MFC-AGG-ID: C2taRAYWP3Swp4-gWA2upw_1797528155
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 7FC59180034F;
	Thu, 17 Dec 2026 17:22:35 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 8255530000E7;
	Thu, 17 Dec 2026 17:22:34 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 27/40] libtracecmd: Rejects chunk size that are not multiple of page size
Date: Thu, 17 Dec 2026 18:21:41 +0100
Message-ID: <20261217172154.749973-28-jmarchan@redhat.com>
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

When chunk sizes are no aligned on page size, read_zpage() can returns
a pointer to a memory region that is smaller than a page. The current
code seem to try to address the case when chunk->size < page_size, but
only that one. Reading from a malformed trace file could lead to error
such as out-of-bound access or null pointer dererefence later on.

AFAICT, there is no reason to encounter a chunck size that isn't a
multiple of page_size.

Have zpage_read() fails when it encounters chunk size that are not
multiple of page size. Also make sure it's strictly positive.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-input.c | 7 ++++++-
 1 file changed, 6 insertions(+), 1 deletion(-)

diff --git a/lib/trace-cmd/trace-input.c b/lib/trace-cmd/trace-input.c
index 5728b370..23b74b71 100644
--- a/lib/trace-cmd/trace-input.c
+++ b/lib/trace-cmd/trace-input.c
@@ -1466,7 +1466,12 @@ static void *read_zpage(struct tracecmd_input *handle, int cpu, off_t offset)
 	if (!chunk)
 		return NULL;
 
-	size = handle->page_size > chunk->size ? handle->page_size : chunk->size;
+	size = chunk->size;
+	if (size <= 0 || size % handle->page_size) {
+		tracecmd_critical("Invalid chunk size!");
+		return NULL;
+	}
+
 	map = malloc(size);
 	if (!map)
 		return NULL;
-- 
2.56.1

