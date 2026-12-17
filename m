Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.129.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528127;
	b=zy/OJ9xj+z40SSee1WccneHiZDta8ZrCnJJyrzZUoN0/nJiUy3OKJEItWXEAAfj9kv6L
	 anFgADns2/4cymVv6f0IWMGCpphzBLvvr90+UPyIol6b0KMGIVQAoOkHXt2hcx6vctW2a
	 TC3JCdNTtA30IKiEoNLrlEUFARg5HyPnm+Ed3jAMUyKAlNg1eO2/nbB5mRF2rOZ1aokOX
	 LM4V5c8voyZEEymiR6TABlU76dUs5JahcG6lY7SXP0ItNY6BJ1ZO/hD4lftKTWZfXmQKu
	 dWIclgqSnzWbW1VtdhETK++7Ctm+ZNN7k/IQB2+Y3Nlj23oz0lHKRCLAO6Xjz4gkH1g==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528127;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=IR6HEaFI7XAVrWC9CmyGUJ4k/EjRoDk5eQeTNRbDXdo=;
	b=YKhDrcBy3EyxABCJfog5s8Af2ZdkMTRUrVpcwcNU7voq0ueA20+KFJMudG5OloDYhWEq
	 wD3J1WBJzTr2C466iR/adT2DSbF0y7mZBuksNEnSt+abAGxyeyvEfFGdt7sqrt3zgDtG3
	 Dmgm5WifUkhCbLvImhf4+bQY6ZfEZWlbF2/EH1gQLJzdPMAUu6m8Ncw8ahy/Uegk6rqLG
	 j8yDZpALlkdWVTqA38bgND/Ux1RTNUbmm3t0FqpjZHbcmCw5vZtaNAAHlW6D4mL0BBma3
	 k81sloahbZdBXfRhYHalua3YrrDu1MRbo5Na9Cej9wJOIxDTOO3zFATAcKulgo0mLjg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=HgGs4jOh;
	arc=none smtp.remote-ip=170.10.129.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.129.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 44F10606A685
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:06 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 44F10606A685
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=HgGs4jOh
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528125;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=IR6HEaFI7XAVrWC9CmyGUJ4k/EjRoDk5eQeTNRbDXdo=;
	b=HgGs4jOhyytYc/FivweyLRfVackI2tz2m3oPLMd/5JISNHGjJl7S/PsDI/HVfVT2SSSg9U
	pIP2PzMxRvVGJB7jGI01oOCPxb7O9I9+oosUPs9rr5ntaNRcj3CEOJXWJYvQKwvrgCNne7
	mg8vtBwY6LSaUP7ygRcbe3mBNV8MuYM=
Received: from mx-prod-mc-03.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-21-UwUqW9t1NgmgGAQA8OU_iA-1; Thu,
 17 Dec 2026 17:22:02 +0000
X-MC-Unique: UwUqW9t1NgmgGAQA8OU_iA-1
X-Mimecast-MFC-AGG-ID: UwUqW9t1NgmgGAQA8OU_iA_1797528122
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-03.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id C48B01944DE8;
	Thu, 17 Dec 2026 17:22:01 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id BE49F30000E7;
	Thu, 17 Dec 2026 17:22:00 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 03/40] libtracecmd: fix off by one mistake in read_string()
Date: Thu, 17 Dec 2026 18:21:17 +0100
Message-ID: <20261217172154.749973-4-jmarchan@redhat.com>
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

In read_string(), the final copy of long strings is off by one byte:

if (str) {
	size += i + 1;
	str = realloc(str, size);
	if (!str)
		return NULL;
	memcpy(str + (size - i), buf, i + 1);
} else {

The new size is 'old_size + i + 1', so 'size - 1' is 'old_size + 1'.
That leaves one byte uninitialized and cause an out-of-bound write for
the last byte.

It should be :

        memcpy(str + (size - i - 1), buf, i + 1);

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-input.c | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)

diff --git a/lib/trace-cmd/trace-input.c b/lib/trace-cmd/trace-input.c
index fd4d7506..2ee44edf 100644
--- a/lib/trace-cmd/trace-input.c
+++ b/lib/trace-cmd/trace-input.c
@@ -447,7 +447,7 @@ static char *read_string(struct tracecmd_input *handle)
 		str = realloc(str, size);
 		if (!str)
 			return NULL;
-		memcpy(str + (size - i), buf, i + 1);
+		memcpy(str + (size - i - 1), buf, i + 1);
 	} else {
 		size = i + 1;
 		str = malloc(size);
-- 
2.56.1

