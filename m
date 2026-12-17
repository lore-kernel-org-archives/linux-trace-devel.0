Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.129.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528155;
	b=FPAG6nooNfXvNegRVMODm3/Kj+PCVz4n/xqodVEODacSV8x17y2dk5nBynA98Vcca+9K
	 iNoTufMVGQZknS0CVEY1HiUZeROZDd7QVYhfFctAIDCZbE/8fBde9EoCNeE7ohtK+LsL+
	 oMgnm15ZpoJ39qBKpOP0rHfJ3lpXQHK2wpmMp1PU8lIEnZrCiSYytYhnVYloYwO7XCSe5
	 kxGWaD7Ne0T8W+CuDdnwXZ0C/AmJUK1XOroaNVR/VbMg6cvMIZOeC49PkVlgbR8KTLCfd
	 3mn4Jl2vVlbppb33oH4b1CAUK6hZPgIyhNYmMI+43xN7mCqZaG63UX7XIwYIxcg7XnQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528155;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=8igVyvvXAGi5KOfeq9H/EJ5+hqufxt0mFK4YYRUQD5g=;
	b=wUsampJN+mfzuIXtjJIfir+RAKtMhIygeXbAnDclMRM6mlKWLVwAEsCVMXDWOl3zFcOa
	 1dvBSXFShFSAJZ8l66MHBz9wm6YLup1lmpNETL7zqLvjv5vJuFqPCBGbRe432APAR6DM+
	 Pz2l4aBHshM/DzmCDxlHegS/ijDF0CbdyncBifT2T3ZA8cy+zDXBeX8hKgCNVrKcolWGY
	 tKeaQX0cLdfFnPUr41tfZ/q+k+Ty9o3irEGuPlbmUQvy7XmG8ftar1ssPiEpGnJXO8sS+
	 +agOI70Qi6aU7/eAN8VhBz1BlhUkGhkDewG0yGRmwoZ5bi1bmRCN0BIcIPPoxDzL89A==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=IgSNU9az;
	arc=none smtp.remote-ip=170.10.129.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.129.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id F0038606A681
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:30 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org F0038606A681
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=IgSNU9az
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528150;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=8igVyvvXAGi5KOfeq9H/EJ5+hqufxt0mFK4YYRUQD5g=;
	b=IgSNU9azgY/AMV7dNzX89w9JPYMnm3hiEfJ764Bh6HDSax4B0n3XCsM2nrXZeaWUtZjAOr
	GR+OUIujcp77GDh1e8FVxNJOxG2Oh3MUfi+eKsGM5KNiolp03q+odEqcbE6LAP4tQVOEAc
	Aqv81hwfmDxhM1MFCvbLXZPx1XFLKd8=
Received: from mx-prod-mc-05.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-681-0icN3odvNgO8FQDkZzl9eQ-1; Thu,
 17 Dec 2026 17:22:27 +0000
X-MC-Unique: 0icN3odvNgO8FQDkZzl9eQ-1
X-Mimecast-MFC-AGG-ID: 0icN3odvNgO8FQDkZzl9eQ_1797528147
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-05.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id DECB7195609F;
	Thu, 17 Dec 2026 17:22:26 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id D7E0630000E7;
	Thu, 17 Dec 2026 17:22:25 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 21/40] libtracecmd: Use unsigned int for the size arg of init_metadata_strings()
Date: Thu, 17 Dec 2026 18:21:35 +0100
Message-ID: <20261217172154.749973-22-jmarchan@redhat.com>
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

This is consistent with the type of handle->strings_size and the type
of the value pass to init_metadata_strings() by
read_metadata_strings().

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-input.c | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)

diff --git a/lib/trace-cmd/trace-input.c b/lib/trace-cmd/trace-input.c
index 14bb4443..b36a631f 100644
--- a/lib/trace-cmd/trace-input.c
+++ b/lib/trace-cmd/trace-input.c
@@ -4932,7 +4932,7 @@ struct hook_list *tracecmd_hooks(struct tracecmd_input *handle)
 	return handle->hooks;
 }
 
-static int init_metadata_strings(struct tracecmd_input *handle, int size)
+static int init_metadata_strings(struct tracecmd_input *handle, unsigned int size)
 {
 	char *tmp;
 
-- 
2.56.1

