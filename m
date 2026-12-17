Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528160;
	b=lIhZ1Uf6KaSWKgMG7Dp3J5wvPh6hQLqpx6TlDhqnYFEe7+/YYzagmAs+nM87ogVTWY2B
	 ACMGv2JiZepRKqkBpRxy6LJYpimClmIUsheBT/71TMJlau1pce2TMDxM/GHsXDq0jGX+t
	 9jF9MHg/Gi4m/hixni+YIf5w3+M7Td4Vo0VZ+jhaJYuHX2LncZ8j186lhCIh91/FCDdUB
	 1Ri6Hv1WseK6ADm+829sOMV46rZzAajwlni5b+Nrpv9S8TYSqERZxp7bg4SSIZVgf+YP0
	 uCMTEUhm2Bf7muYb8HTYDg7z6YqFqkb5mRU3ptR+gDxdmMwvOt55wrsoGh9+ex+ZyIA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528160;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=fjuXwH037smclLusZqJHw26NzwzJIBPQIajIF3Iw1Cg=;
	b=uFIFOgVVTpCJONTjOIa7rtUFIEHMpNqIELS1JvoOwygUXZgrqPa9BxUEigqoa2Dk9SVH
	 8tMGoE/0wTSI5zwhOBKSJFbIDi5RYW9PqnlPi+b3O5tS1GjNXuZNN5BkWipg6C8bHKvfx
	 EG+8PdGbRCrtPXrTLi+r/ozehyNwfdNDrAu7LwZN8vsxuIBJjH7SC/XLdTa/Ao04gomWw
	 7AGJUbtCYdbOarEIrW+E9q7IURpvwfVSzo8KpNHUcpfwDrDvrpQWEGiahpvJTOfXvQfSh
	 6qj+WRdG5zD+hVlHwdGKQxofVweb9tmBr+97LkzZAEQXYoR9seFYvSUb15Mg96SArkQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=VkKEuOeD;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id B1ACA606A33E
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:32 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org B1ACA606A33E
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=VkKEuOeD
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528151;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=fjuXwH037smclLusZqJHw26NzwzJIBPQIajIF3Iw1Cg=;
	b=VkKEuOeDksRX2dj/zJcfwuqpdO/qwKbCJSNtGNJq6qkKoNcaKs8GFv3Fd6nz6VomcWe+qh
	hd0b5o/k/sHd/Qh2+pcf4b9wOvP2BMuJJivW+uHlaalvAIJ+ax6gIvsEBzac7cbVVdc9D4
	XZz1KTErcCf7kaIZvfDcOlfeeewkQuc=
Received: from mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-35-165-154-97.us-west-2.compute.amazonaws.com [35.165.154.97]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-78-bJdsqkVrOy6U9mvPexEl3w-1; Thu,
 17 Dec 2026 17:22:29 +0000
X-MC-Unique: bJdsqkVrOy6U9mvPexEl3w-1
X-Mimecast-MFC-AGG-ID: bJdsqkVrOy6U9mvPexEl3w_1797528148
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id A725A1800353;
	Thu, 17 Dec 2026 17:22:28 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id A1A513001076;
	Thu, 17 Dec 2026 17:22:27 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 22/40] libtracecmd: Prevent and out-of-bound access in read_copy_data()
Date: Thu, 17 Dec 2026 18:21:36 +0100
Message-ID: <20261217172154.749973-23-jmarchan@redhat.com>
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

read_copy_data() takes a unsigned long long size argument, which on
some arches could exceed size_t capacity and wrap around  SIZE_MAX.
Thus, the buffer allocated by malloc could be smaller than expected
leading to out-of-bound access later on.

Check that size does not exceed SIZE_MAX in read_copy_data().

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-input.c | 2 ++
 1 file changed, 2 insertions(+)

diff --git a/lib/trace-cmd/trace-input.c b/lib/trace-cmd/trace-input.c
index b36a631f..58078de9 100644
--- a/lib/trace-cmd/trace-input.c
+++ b/lib/trace-cmd/trace-input.c
@@ -5409,6 +5409,8 @@ static int read_copy_data(struct tracecmd_input *in_handle,
 {
 	char *buf;
 
+	if (size > SIZE_MAX)
+		return -1;
 	buf = malloc(size);
 	if (!buf)
 		return -1;
-- 
2.56.1

