Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.129.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528172;
	b=w5Ej6VHYXxvOc40zKoboqqI6CCCQE36uNHJkBMgTPhMD2Sx7tyZG+/xbWaUyl2O8EijB
	 bgvMkXsRFGGn68VifHUV8K8EgCHaxnW5gSj5eJ4A1Tf3rqILJdUvp4gxOHO5LaGD0yVr9
	 8TTuF7I180cH7mWmymy6jFrlIW5nU8ASNEBt7jpbKDYg8gRfOIgvvz+tXjBmLVlsHgdJn
	 eNniomTqwCDCaKu5tVhlvJUQbKXxRjBVPmIJV4OFSRBXmL05NNOhyiOZBa7OCpnV7LWEA
	 SaWqlACDKXKgfRYPmdIbxgB4aT79MEhTo65Ctqz3UmkelKgaWK0e09MZGg060UD5c6Q==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528172;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=mw/YJrKM+SZQXMlSYzXO4tzFn9nXY3c4I+g08Wro0gw=;
	b=XDqx0dkKHz6sWlbNPs8oUsNN7IMBEnLBD/S/rynbTw6+LnQwg6xsDug+qMdXkCZohewn
	 GSto4A9ew3xbgIu62X1B70OQUS3KX2hydTJN2CShUXf4OZs9kmSoPWhimVbe2Z7RWyika
	 BGz8IakKo891d7Th4ECOezcZqXvMgNJQwxjxl1MzrX96M/u6NDZNCTEHrzchu+Lt7R2/H
	 CrnxTCmT9U8I3No+2ldE4c7tl5RlhvXYgE4SF+Z3QVxOVd7zXA5BJqsdFlSjaUrIjlKFF
	 U5cNWEf76fNM+skgGBIEwVTu9ELpcCND/oiZONpxNObM+Pa54twFM4ig53XbZKoT4cg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=RjdcyTWx;
	arc=none smtp.remote-ip=170.10.129.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.129.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 7E95A606A683
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:50 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 7E95A606A683
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=RjdcyTWx
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528169;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=mw/YJrKM+SZQXMlSYzXO4tzFn9nXY3c4I+g08Wro0gw=;
	b=RjdcyTWxsaA/yRJI7NsWkOLm1KmL57ezUmrdzjUtLFkWbo8BiqvOG5Y4PwXBXG4jDM70zV
	J5EqaAKrIsP5R3UE178R96e751h7cIbOae66tckUKuB8qNPEvWmrunLgLSRsiI09JsCteA
	SAyAQnaDasUS/TyzN+IE+3qNqgssbX4=
Received: from mx-prod-mc-06.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-35-165-154-97.us-west-2.compute.amazonaws.com [35.165.154.97]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-587-T68Z5DupPyefAG0lM6bFEA-1; Thu,
 17 Dec 2026 17:22:46 +0000
X-MC-Unique: T68Z5DupPyefAG0lM6bFEA-1
X-Mimecast-MFC-AGG-ID: T68Z5DupPyefAG0lM6bFEA_1797528165
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-06.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 12E4F180047F;
	Thu, 17 Dec 2026 17:22:45 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 170453000F09;
	Thu, 17 Dec 2026 17:22:43 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 34/40] trace-cmd: libtracemd: Use off_t for do_lseek()
Date: Thu, 17 Dec 2026 18:21:48 +0100
Message-ID: <20261217172154.749973-35-jmarchan@redhat.com>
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

The do_lseek() functions in trace-input.c and trace-dump.c uses have a
int offset argument and return an int. This is unconsistent with both
the standard C lseek and tracecmd_compress_lseek() function called by
this function.

Use off_t offset argument and return value.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-input.c | 2 +-
 tracecmd/trace-dump.c       | 2 +-
 2 files changed, 2 insertions(+), 2 deletions(-)

diff --git a/lib/trace-cmd/trace-input.c b/lib/trace-cmd/trace-input.c
index 21ff94b9..8267b981 100644
--- a/lib/trace-cmd/trace-input.c
+++ b/lib/trace-cmd/trace-input.c
@@ -372,7 +372,7 @@ static ssize_t do_read_fd(int fd, void *data, size_t size)
 	return tot;
 }
 
-static inline int do_lseek(struct tracecmd_input *handle, int offset, int whence)
+static inline off_t do_lseek(struct tracecmd_input *handle, off_t offset, int whence)
 {
 	if (handle->read_compress)
 		return tracecmd_compress_lseek(handle->compress, offset, whence);
diff --git a/tracecmd/trace-dump.c b/tracecmd/trace-dump.c
index 6172d065..ad044e41 100644
--- a/tracecmd/trace-dump.c
+++ b/tracecmd/trace-dump.c
@@ -98,7 +98,7 @@ static int read_compressed(int fd, char *dst, size_t len)
 	return read_fd(fd, dst, len);
 }
 
-static int do_lseek(int fd, int offset, int whence)
+static off_t do_lseek(int fd, off_t offset, int whence)
 {
 	if (read_compress)
 		return tracecmd_compress_lseek(compress, offset, whence);
-- 
2.56.1

