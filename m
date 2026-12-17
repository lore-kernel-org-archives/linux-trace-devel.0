Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.129.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528128;
	b=exk9bCUyAXYar3pTEBsqcAmWAkufy209XsOcR4Zbrr0pfk768V6xwwGa3BSdXHa9xDGb
	 yJcE9nSgEUoh6+KaftJTw+LPIU/NI+1eQGMAWxPjk5mZBJCtUjRoXfUM+aGWvf96FN9e4
	 Kw2mhNVMrDopkvb3eTc8Wh1lhN9nZb78MCpUNycy+7ss6uFDQAggAmERuyBDmyRnCblwK
	 55g1hRUtHqaPcBNszJ+D9pFGQZ2Fj8q++A8MVpoj/Vjf4Tah55Tbs1wOQ5CQfLAs6v/E6
	 /re/vAlCeSZVl135tBrC9AbBqXKfv2COWCOa0AC8jCwwaNlQhxhF5mPpwPZzlpqxwEg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528128;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=TQIgkgwEGjiALJgqfXUU1dW+NYNydhUiZivahSH4rIs=;
	b=hirwzVgcxVHw62fZm4Oq2an+njo92Ob803MYXPbEfu5pUgxLrDkmdUVnByvPNRsnQzln
	 goD5tX3yw6od7aLuRMyDIBT2De0Y+wZlvCi0cKRrjSMZM2jQmYyTLB438jrakDt/gtIqw
	 1/0vwP03nFcJ8Vmba5OjyRTIl+J3USAWVBkPpZnICy8emwEEMH0uQFwNTCN9jMCIX+xXC
	 SQhWyQaWKM2av/KSWm5t+mPRMJm2L/N8yTGUKsaI5YTdkp2TgAncB7ljizo0iseqatN05
	 PhXrIuWFo9BSvh3yRLU5WRsCWtFcHovd5NgDE0wFJNautRNKhM3EjT7U0ETisvVzG0w==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=FZckie40;
	arc=none smtp.remote-ip=170.10.129.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.129.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 065F3606A681
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:05 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 065F3606A681
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=FZckie40
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528125;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=TQIgkgwEGjiALJgqfXUU1dW+NYNydhUiZivahSH4rIs=;
	b=FZckie40ECVfieHJ536ahVyu+fc3YzQzwjXNjqiBWRe3Dpujn255cBC+DItxUUy2pQFek5
	GSFYrivV4WdX1nd8i9o8v9htMBFe7AqojWYF0ZdZ8eUZSz+Sjchr7fjTrO6CG6izeDQjg7
	GzT7nBgkU97W7WQwCmNLKQRUygwnwuk=
Received: from mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-447-hSsiRBrdMaiWc2hQhdsDQA-1; Thu,
 17 Dec 2026 17:22:01 +0000
X-MC-Unique: hSsiRBrdMaiWc2hQhdsDQA-1
X-Mimecast-MFC-AGG-ID: hSsiRBrdMaiWc2hQhdsDQA_1797528120
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 665F719560BD;
	Thu, 17 Dec 2026 17:22:00 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 2EE3E3001076;
	Thu, 17 Dec 2026 17:21:58 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 02/40] libtracecmd: Use an unsigned int to get the number of CPUs in trace_guest_load()
Date: Thu, 17 Dec 2026 18:21:16 +0100
Message-ID: <20261217172154.749973-3-jmarchan@redhat.com>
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

A crafted trace.dat file could contains a number of guest CPUs that
would be interpreted as a negative number for a signed int. That lead
to a out-of-bound write when we then write to guest->cpu_pid[cpu].

Of course, this could be fixed by checking that cpu is positive.
However there doesn't seem to be any reason for the cpu variable to be
signed in the first place (tep_read_number() returns a unsigned lon
long). So make cpu unsigned instead.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-input.c | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)

diff --git a/lib/trace-cmd/trace-input.c b/lib/trace-cmd/trace-input.c
index a203425a..fd4d7506 100644
--- a/lib/trace-cmd/trace-input.c
+++ b/lib/trace-cmd/trace-input.c
@@ -3704,7 +3704,7 @@ static void trace_guests_free(struct tracecmd_input *handle)
 static int trace_guest_load(struct tracecmd_input *handle, char *buf, int size)
 {
 	struct guest_trace_info *guest = NULL;
-	int cpu;
+	unsigned int cpu;
 	int i;
 
 	guest = calloc(1, sizeof(struct guest_trace_info));
-- 
2.56.1

