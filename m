Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.129.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528152;
	b=XR/0x8t8jiqKG9aD2EaVvCDItyBtbUbamdVTeO3oaezmODySKcY+LdJI2EsqyP28Lydp
	 5TukHMEU/8XgxTMtFaaYWEG+ziTx6T5m5DgeBQvGycWbD5vuXvty2E85y8kgsW5mPVZ5+
	 PYyCjcwxBI+PEawRObS7dllil5LKC6EoACUalWXo8U5AXsj/5R+mDCxDkUwh5tXXEITeE
	 RRC4vVxWm79+LWNQrrDZtCLCQi459H8Zsol0qdP9hSFMq8UvpTyMkqSzWiED6hYPMLcOW
	 EiIG15zdZ2ABHGWO+Co8s61gPP7KkHP8979KE3cD4Ynx5R5AAg/Jm6xak1MtrrpC8Wg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528152;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=YXItgdioF+8/0/0ii/doJNBu4Mhz7evGychfr5w1rA4=;
	b=TFb7W69dx+SLcrYCaAgZCAsaeEYJPH+qSjF4oiu4pPMHmlzR1si5EPFCiKn1LsI4X5TP
	 Y6tSucdeCzzUwetS9PhKeANdXMBa8+cEJEIrRQS9EjRt6DEDf9QLVWEc8RiQH8UwNltwp
	 ufCLGa98wmujd86puxMDH/ioOU+4MaVeuAPwyZQ+p4+RiZCObvFjCHYm8xlneCJojKqkr
	 V9PKQ7BrN2hGyxidjGJ0T+NwxPVmdx+UZ3B7fw2JD3LSSvnipZ1d99bc48GzcnGNrCQy3
	 jrZ3gHdzwDecq6RNSNZJTzSlRo6jZJxEUPT340+05EAvAQa/JRQiVoqD5KfQqQ7oqmw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=XgVieSuO;
	arc=none smtp.remote-ip=170.10.129.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.129.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id B8E28606A686
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:31 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org B8E28606A686
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=XgVieSuO
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528150;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=YXItgdioF+8/0/0ii/doJNBu4Mhz7evGychfr5w1rA4=;
	b=XgVieSuOy1RNW9EhpXyxbuiO5ueaNnYSthq4bsiOOXY9yGOucwOazXPmHNtFTD2ymgaSp/
	Zf2xdAdSQmGhGKyHJ80I/4Oa9DauuCYZuG3o8PK6ZI/UasCY/1nklTerJFDw9Y015dfNtB
	DfTw1M8gDs1aLpKqmANvyqLXPP/lG7s=
Received: from mx-prod-mc-03.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-617-OUf8033yPsy191XV8SyuDw-1; Thu,
 17 Dec 2026 17:22:26 +0000
X-MC-Unique: OUf8033yPsy191XV8SyuDw-1
X-Mimecast-MFC-AGG-ID: OUf8033yPsy191XV8SyuDw_1797528145
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-03.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 7F8C91956040;
	Thu, 17 Dec 2026 17:22:25 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 8294430000E7;
	Thu, 17 Dec 2026 17:22:24 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 20/40] libtracecmd: Prevent signedness overflow in compression layer
Date: Thu, 17 Dec 2026 18:21:34 +0100
Message-ID: <20261217172154.749973-21-jmarchan@redhat.com>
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

The compression code in tracecmd_uncompress_block(),
tracecmd_uncompress_chunk() and tracecmd_uncompress_copy_to() reads
unsigned sizes from trace files and passes them to signed int
parameters. Values exceeding INT_MAX become negative, then get
reinterpreted as huge sizes by decompression backends, causing
overflow.

Add bounds checks in tracecmd_uncompress_block(),
tracecmd_uncompress_chunk(), and tracecmd_uncompress_copy_to() to
reject sizes > INT_MAX before conversion.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-compress.c | 11 +++++++++++
 1 file changed, 11 insertions(+)

diff --git a/lib/trace-cmd/trace-compress.c b/lib/trace-cmd/trace-compress.c
index 87bc6efc..c5304d05 100644
--- a/lib/trace-cmd/trace-compress.c
+++ b/lib/trace-cmd/trace-compress.c
@@ -275,6 +275,10 @@ int tracecmd_uncompress_block(struct tracecmd_compression *handle)
 		return -1;
 
 	s_uncompressed = tep_read_number(handle->tep, buf, 4);
+
+	if (s_compressed > INT_MAX || s_uncompressed > INT_MAX)
+		return -1;
+
 	size = s_uncompressed > s_compressed ? s_uncompressed : s_compressed;
 
 	handle->buffer = malloc(size);
@@ -922,6 +926,9 @@ int tracecmd_uncompress_chunk(struct tracecmd_compression *handle,
 	if (lseek(handle->fd, chunk->zoffset + 8, SEEK_SET) == (off_t)-1)
 		return -1;
 
+	if (chunk->zsize > INT_MAX || chunk->size > INT_MAX)
+		goto out;
+
 	bytes_in = malloc(chunk->zsize);
 	if (!bytes_in)
 		return -1;
@@ -994,6 +1001,10 @@ int tracecmd_uncompress_copy_to(struct tracecmd_compression *handle, int fd,
 
 		s_uncompressed = tep_read_number(handle->tep, buf, 4);
 		rsize += 4;
+
+		if (s_compressed > INT_MAX || s_uncompressed > INT_MAX)
+			break;
+
 		if (!bytes_in || size_in < s_compressed) {
 			tmp = realloc(bytes_in, s_compressed);
 			if (!tmp)
-- 
2.56.1

