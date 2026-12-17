Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.129.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528165;
	b=GcP3TAY7yFtD/tHUwjY5M/DS/Nib75v+AYlAsrW2ac3jMqdEuco2cBL3SILonPlFhQ9y
	 T+3Fz2q5qVZwZvxh6AGHNTC0STt1CYCo3DM63eHQQPZGqKwTfxKedUeaa6Z2hVhJuHhI/
	 2P8fczcrYnIb87+QA8H+Id+8SILX2n1RM1CK+Htgyk5/jgFM3K5z117QXSmaXn7augoSD
	 uUgRX549gqJSbwFIWyDj9x/Kp7ryjobvjUladP9yHdxRRr33RMge3FF4juL/cvgFwfxIu
	 HFs0IWJalDxVgI1IgvSBf5okSTp72H96P+ziL4qvgj3KOa0nYpW7Del7Np3SYpoc4aA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528165;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=J3Y7hERggPdWGNytW09e8UAWI8NvrOcqWdftjSZQOXg=;
	b=xKtJmiponcTBCVTEPGPbIP4U5OLT0nMsfh46KaBY/AW6DLI9HbHbT6JOMXBqToq/2Gvi
	 9R04nz1SUsbfFFOgw3McQL5UUpByWYYLIHtJsHBhBHiLMfx+9SjwoJ7/cqIZqE+r0XaIe
	 UHgXVqXYkTH0C7NnXbmEfNb8AsAGetwoidLstmcHXCehjav1DBDAn+8O1ZSXeCvlZOcih
	 9keeVc8n0WWeENpgdu/s3qgizR8M32yHevwyw952/kF7UShhp5dHkFvVorSDn4rjZflhf
	 JQN9qcoIMLJE3L3dqnxo7aPLYkGRdqrZlXRNawGTQMLWn6HwzyoaJRxW6uiyjCbFyaQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=TPrVWefo;
	arc=none smtp.remote-ip=170.10.129.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.129.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 6745A606A685
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:44 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 6745A606A685
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=TPrVWefo
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528163;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=J3Y7hERggPdWGNytW09e8UAWI8NvrOcqWdftjSZQOXg=;
	b=TPrVWefoxGcRk5zw6d/ZbU9Ze6qpD6gTHAq3glucyDh/C6IWtfHrgcsHlzRRZBjAQXRrIF
	Kl2gGT0tWHDJvmE0NZNM1WpncZxPu+fHwgAiuPZP/R8cL9Bk+BDjmkeGPP9KHMF2j1MzKa
	pGiNEAvWvsK9hUYwF9jIDEddRJtEZHk=
Received: from mx-prod-mc-06.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-35-165-154-97.us-west-2.compute.amazonaws.com [35.165.154.97]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-197-daQuBJZyNt6d2X8nTpEcjQ-1; Thu,
 17 Dec 2026 17:22:40 +0000
X-MC-Unique: daQuBJZyNt6d2X8nTpEcjQ-1
X-Mimecast-MFC-AGG-ID: daQuBJZyNt6d2X8nTpEcjQ_1797528159
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-06.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 9605818004D2;
	Thu, 17 Dec 2026 17:22:39 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 9958630000E7;
	Thu, 17 Dec 2026 17:22:38 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 30/40] trace-cmd dump: Fix time shift option size check
Date: Thu, 17 Dec 2026 18:21:44 +0100
Message-ID: <20261217172154.749973-31-jmarchan@redhat.com>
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

The size check at the beginning of dump_option_timeshift() still
assume an older version of the time shift section format. It checks
that size is >= 12, but goes right away to read 16 bytes without any
further check.

It's unclear to me how to maintain backward compatibility after the
addition of the flags field by commit e14501916612 ("trace-cmd: Add
time sync protocol flags"). Anyway, dump_option_timeshift() is
currently broken for older and current format so we should at least
fix it for the current one.

Check that the size is at least 16 bytes and update the option
format description.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 tracecmd/trace-dump.c | 18 ++++++++++++++----
 1 file changed, 14 insertions(+), 4 deletions(-)

diff --git a/tracecmd/trace-dump.c b/tracecmd/trace-dump.c
index f3b5c4fd..6172d065 100644
--- a/tracecmd/trace-dump.c
+++ b/tracecmd/trace-dump.c
@@ -603,12 +603,22 @@ static void dump_option_timeshift(int fd, size_t size)
 
 	/*
 	 * long long int (8 bytes) trace session ID
-	 * int (4 bytes) count of timestamp offsets.
-	 * long long array of size [count] of times,
+	 * int (4 bytes) protocol flags.
+	 * int (4 bytes) CPU count.
+	 * array of size [CPU count]:
+	 * [
+	 *  int (4 bytes) count of timestamp offsets.
+	 *  long long array of size [count] of times,
 	 *      when the offsets were calculated.
-	 * long long array of size [count] of timestamp offsets.
+	 *  long long array of size [count] of timestamp offsets.
+	 *  long long array of size [count] of timestamp scaling ratios.
+	 * ]
+	 * optional, array of size [CPU count]:
+	 * [
+	 *  long long array of size [count] of timestamp scaling fraction bits.
+	 * ]
 	 */
-	if (size < 12) {
+	if (size < 16) {
 		do_print(OPTIONS, "Broken time shift option, size %zu", size);
 		return;
 	}
-- 
2.56.1

