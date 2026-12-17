Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.129.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528176;
	b=riHEGt0nlZ8ciTL0StayJiE0mFqKMaMk28DwDVrd/xEwBB0cCU9Lt090Dr5lySllCYKw
	 zrDFB6vIHWa0sF0dyIzDXpBjNDxVzf6hXPAwP83BeVYc2H+SNGXkOl424MfPzV9K/4/F1
	 5cjDSjvbp9zOkHvHy7fTOvGd/SlgVcojRi5Pi+LDXKUQI1E5f7GuIcUpXYOiReFv5LdWP
	 6DtGGzR1uBdrObk7PbmpV7zUgyLmU3ycc4rXnweaI7r+ftcBaOia0NPMZ6Br5lVyQksuu
	 lYfdkGT7RkScCQ0D4/C38Gmv6QGpIdvwWxsJ9QHpbzaUbxIRymiGAKemoecXUiINaYg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528176;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=tmcOT1Wy5EsOMd16C4NYgbc0ylPmFFYWX2/b8otcAdA=;
	b=gcjQcNU7IIKXz+OS8CmLjLrVkRUH+5W3WAF+xv7jAwla88qL/ZlyaeFfQ6LbXrZ8r3KT
	 BPyvJ/OhfmmPGZOXAuQlo5nwrw8KXxEBgTVQ9STKAHsEtf0LSS4dvF4b0SQz1tabEpGSP
	 PMTTqOp41QUJ8Rl7GeVp+zmJo3y4uyG83dUpSSyQjeCpQshcvAP/hjhqVcBNidzPBLKFI
	 4v9nmDmFVPLiq8w0yb6nPNpqVIkUvgXQYOo/7LkvEdG8R07fJyxs6EvKgtESZ6t5ymdOh
	 l5unCWtfyoxNMaaxF+F3a9egc9mRMxC1hUwDVoHOlfpdorD17FoeihHNDQxoeC1n5JQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=Eelak5Za;
	arc=none smtp.remote-ip=170.10.129.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.129.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 63363606A687
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:55 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 63363606A687
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=Eelak5Za
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528174;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=tmcOT1Wy5EsOMd16C4NYgbc0ylPmFFYWX2/b8otcAdA=;
	b=Eelak5ZaaeibfnRMwoS8cBsYURbipPFMX7cuppTP7dEdZf5gbr4rkjflkgR7ajUowKdvTT
	x7fwv7RXMKkC+uTjf+YKbxLBhehZ2vfyjxBuLOdxikEzyXdnWLia4RlL7pVcoVD0Zk86st
	sqqVPVVco42TTSjXC+g58J22NO6454c=
Received: from mx-prod-mc-06.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-35-165-154-97.us-west-2.compute.amazonaws.com [35.165.154.97]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-85-UKVmW4atMvKo1jqk6XtwrQ-1; Thu,
 17 Dec 2026 17:22:50 +0000
X-MC-Unique: UKVmW4atMvKo1jqk6XtwrQ-1
X-Mimecast-MFC-AGG-ID: UKVmW4atMvKo1jqk6XtwrQ_1797528169
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-06.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 260B118004BB;
	Thu, 17 Dec 2026 17:22:49 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 2A3793001449;
	Thu, 17 Dec 2026 17:22:47 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 37/40] libtracecmd: Check that the provide page size value is sane
Date: Thu, 17 Dec 2026 18:21:51 +0100
Message-ID: <20261217172154.749973-38-jmarchan@redhat.com>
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

In tracecmd_alloc_fd() and handle_buffer_option() we get the page size
from the file but never check the value. In the first  case, we don't
even check that the read succeeded unlike most other reads in that
function. This value is used later in multiple place.

Check that the read succeeds and add some sanity checks to the page
size value: make sure it's not zero, a power of two and not bigger
than INT_MAX to prevent overflow issues down the line.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-input.c | 17 +++++++++++++++--
 1 file changed, 15 insertions(+), 2 deletions(-)

diff --git a/lib/trace-cmd/trace-input.c b/lib/trace-cmd/trace-input.c
index 8267b981..cf28cc93 100644
--- a/lib/trace-cmd/trace-input.c
+++ b/lib/trace-cmd/trace-input.c
@@ -4025,6 +4025,11 @@ static int handle_buffer_option(struct tracecmd_input *handle,
 	if (id == TRACECMD_OPTION_BUFFER) {
 		if (save_read_number(handle->pevent, data, &size, &rsize, 4, &tmp))
 			return -1;
+		/* Make sure the page size is a sane value */
+		if (!tmp || tmp > INT_MAX || (tmp & (tmp - 1))) {
+			tracecmd_warning("Invalid page size %llu", tmp);
+			return -1;
+		}
 		buff->page_size = tmp;
 
 		if (save_read_number(handle->pevent, data, &size, &rsize, 4, &tmp))
@@ -5095,11 +5100,19 @@ struct tracecmd_input *tracecmd_alloc_fd(int fd, int flags)
 
 	tep_set_file_bigendian(handle->pevent, buf[0]);
 
-	do_read_check(handle, buf, 1);
+	if (do_read_check(handle, buf, 1))
+		goto failed_read;
 	handle->long_size = buf[0];
 	tep_set_long_size(handle->pevent, handle->long_size);
 
-	read4(handle, &page_size);
+	if (read4(handle, &page_size))
+		goto failed_read;
+	/* Make sure the page size is a sane value */
+	if (!page_size || page_size > INT_MAX ||
+	    (page_size & (page_size - 1))) {
+		tracecmd_warning("Invalid page size %u", page_size);
+		goto failed_read;
+	}
 	handle->page_size = page_size;
 	handle->next_offset = page_size;
 
-- 
2.56.1

