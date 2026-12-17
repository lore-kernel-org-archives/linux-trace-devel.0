Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528168;
	b=uIeYnJX0A/bFJT00kjizmp6g7XMcCbTeuQ5y4hc+OzBgxnEgGE4CBEXZDnOnbB7vVLW0
	 INNWIB5k5wBlGn/Ly9bpPrHIQ61fGs3Rumuu5YIrTkd9vaEGmFkfZOy3TpI/U2tJqLEFg
	 CqSaaD7OTGfiwLVhEUr42rV3qMHYKx+G88HN/O/RNkanC8MRYKVxtKzX4Qedkr2NfrsqW
	 zjEl6iI1n1QpgvVuvB0siIwWscbG4h6VdjnOD6Db4xR9Y/6cC6FZHYSTiZTK5LPPJlNvV
	 G+K705SGJ57mfeZdWEj47oHYuCAsuY8pIO1bHGbAe0DP3CJha4uO24Ye8nWXNRa3kVA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528168;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=UaEbbHTQqyIs2R1MaLNyPAA0uyEXkwe4kjSoZ+/uv3I=;
	b=vhxayQHeg/Q+lULFi/1lQDaeeHW1I/xBqW22OIt2Tw9ugS0FWcAJ5PJV9cAvJzbo6MRY
	 9AMMKrZXGV+VPXIZtXDPty70Zcjg1AWFLgH0oYe/IEPh5Gn/XXNB9byAiNGRovQYlSGWR
	 eNpMUhW5dhNwPJnp0n6O81dmJVNVUbefb2SdLcLBY++Gq1bh+Peukxcrjrd0zX3r754mT
	 OHttKt3nxbXJlZzghLWPhO+GbiNIQ6txK6wiMizJgbYyHsYCKzxpmK+D5zB12SIqL99dn
	 NGU8wFFzfESat69WtrAV8coGOnXX7e8RBi3NyCwCWv26GtiBQu43jrdq3bEfVbKolbw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=Cu3x10gm;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id A8A54606A684
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:46 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org A8A54606A684
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=Cu3x10gm
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528165;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=UaEbbHTQqyIs2R1MaLNyPAA0uyEXkwe4kjSoZ+/uv3I=;
	b=Cu3x10gmPjOXvzVUPmppaU0MWy5MB8WjkoRghoVpMQcgZEx1/oyAg48fISHczUU7zo5HFt
	6SfVVYhKVjyxJmY/zNOAhosu5SJGk/eXhPsQttAcBVp3vx3gYWu9tCEMrLaxPNL+a7Avqi
	yCdBPPIQ4mY262yXdQPiYsKrDKa2Uwg=
Received: from mx-prod-mc-06.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-35-165-154-97.us-west-2.compute.amazonaws.com [35.165.154.97]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-638-g4lL7pHEOTyu1FmVkAeGig-1; Thu,
 17 Dec 2026 17:22:41 +0000
X-MC-Unique: g4lL7pHEOTyu1FmVkAeGig-1
X-Mimecast-MFC-AGG-ID: g4lL7pHEOTyu1FmVkAeGig_1797528161
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-06.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id E94E9180047A;
	Thu, 17 Dec 2026 17:22:40 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id EDD1330000E7;
	Thu, 17 Dec 2026 17:22:39 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 31/40] libtracecmd: Don't set errno to a negative value
Date: Thu, 17 Dec 2026 18:21:45 +0100
Message-ID: <20261217172154.749973-32-jmarchan@redhat.com>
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

In multiple place in the code, errno is set to a negative value. The
habit of returning -ERRNO has obviously hidden those mistakes to our
human eyes.

Set errno to positive erro number.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-compress-zlib.c | 18 +++++++++---------
 lib/trace-cmd/trace-compress-zstd.c |  2 +-
 lib/trace-cmd/trace-input.c         |  6 +++---
 3 files changed, 13 insertions(+), 13 deletions(-)

diff --git a/lib/trace-cmd/trace-compress-zlib.c b/lib/trace-cmd/trace-compress-zlib.c
index 744a5c10..06274b6e 100644
--- a/lib/trace-cmd/trace-compress-zlib.c
+++ b/lib/trace-cmd/trace-compress-zlib.c
@@ -24,23 +24,23 @@ static int zlib_compress(void *ctx, const void *in, int in_bytes, void *out, int
 	switch (ret) {
 	case Z_OK:
 		if (obytes > INT_MAX) {
-			errno = -ERANGE;
+			errno = ERANGE;
 			break;
 		}
 		return obytes;
 	case Z_BUF_ERROR:
-		errno = -ENOBUFS;
+		errno = ENOBUFS;
 		break;
 	case Z_MEM_ERROR:
-		errno = -ENOMEM;
+		errno = ENOMEM;
 		break;
 	case Z_STREAM_ERROR:
-		errno = -EINVAL;
+		errno = EINVAL;
 		break;
 	case Z_ERRNO:
 		break;
 	default:
-		errno = -EFAULT;
+		errno = EFAULT;
 		break;
 	}
 
@@ -58,18 +58,18 @@ static int zlib_decompress(void *ctx, const void *in, int in_bytes, void *out, i
 	case Z_OK:
 		return obytes;
 	case Z_BUF_ERROR:
-		errno = -ENOBUFS;
+		errno = ENOBUFS;
 		break;
 	case Z_MEM_ERROR:
-		errno = -ENOMEM;
+		errno = ENOMEM;
 		break;
 	case Z_DATA_ERROR:
-		errno = -EINVAL;
+		errno = EINVAL;
 		break;
 	case Z_ERRNO:
 		break;
 	default:
-		errno = -EFAULT;
+		errno = EFAULT;
 		break;
 	}
 
diff --git a/lib/trace-cmd/trace-compress-zstd.c b/lib/trace-cmd/trace-compress-zstd.c
index 0bf56c87..c0266a3e 100644
--- a/lib/trace-cmd/trace-compress-zstd.c
+++ b/lib/trace-cmd/trace-compress-zstd.c
@@ -43,7 +43,7 @@ static int zstd_decompress(void *ctx, const void *in, int in_bytes, void *out, i
 
 	ret = ZSTD_decompressDCtx(context->ctx_d, out, out_bytes, in, in_bytes);
 	if (ZSTD_isError(ret)) {
-		errno = -EINVAL;
+		errno = EINVAL;
 		return -1;
 	}
 
diff --git a/lib/trace-cmd/trace-input.c b/lib/trace-cmd/trace-input.c
index 23b74b71..21ff94b9 100644
--- a/lib/trace-cmd/trace-input.c
+++ b/lib/trace-cmd/trace-input.c
@@ -1913,7 +1913,7 @@ static int get_page(struct tracecmd_input *handle, int cpu,
 		return -1;
 
 	if (offset & (handle->page_size - 1)) {
-		errno = -EINVAL;
+		errno = EINVAL;
 		tracecmd_critical("bad page offset %llx", offset);
 		return -1;
 	}
@@ -1921,7 +1921,7 @@ static int get_page(struct tracecmd_input *handle, int cpu,
 	if (offset < handle->cpu_data[cpu].file_offset ||
 	    offset > handle->cpu_data[cpu].file_offset +
 	    handle->cpu_data[cpu].file_size) {
-		errno = -EINVAL;
+		errno = EINVAL;
 		tracecmd_critical("bad page offset %llx", offset);
 		return -1;
 	}
@@ -2268,7 +2268,7 @@ tracecmd_set_cpu_to_timestamp(struct tracecmd_input *handle, int cpu,
 	off_t start, end, next;
 
 	if (cpu < 0 || cpu >= handle->cpus) {
-		errno = -EINVAL;
+		errno = EINVAL;
 		return -1;
 	}
 
-- 
2.56.1

