Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528129;
	b=MkKaqyU/HVKwwtcFdCTiKSyYf7NXmA6nPxk8M3F2JeQfy8DwbToiQAWJoElb6D9kALUY
	 IRNv6EItHq+oevRHqaRJnjxd2q3lKEj+9zgiermrAWRTUkLkufAHPOQhIgmdxIpxzus4j
	 mwhTCU2OwS6DnAQAtpXW3hOrwyVKn08ZIsTp6Uh0TkUGFt0Ks6BncnCDTRUpEEZJpnIo2
	 OCzmcP3F9OeKHGc33ap6wonMCuQXJ0V7vrAmtuYXLMT/PXRZaDotsH4O5Cd38ce7WtWlt
	 q7qp/9rXQYXt93n/X1yhMj7khLj8xgmX+kqjoxWZWD18u0/MgGEsvNmsvG0Ltk7Tk1Q==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528129;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=qvgaq45g+JsIZJDwFSBISuuWF/U/WR9CqMS9sxhaYos=;
	b=iS32ACa4JWIgkxiA6MC6HAts12VQOYAveJKFmp9tHDueQIst9fZiqy0F6pklX2jlDlJy
	 2/UrJndGai8NXkf722QoelfP392H+mY1EF9awXg1Qr+xWTkovEjh21FgB/p7u1lzjCpAI
	 Mp4TZBszJGa8NPULSUECjNmJkWMMlf+iK8cCVtVzpnIIN8YFm1VVz5Xqmv2ZkexNG33lB
	 A5I/vzB6mRMpLUVQeZZcLWgomayvaftYzglzwPECvJwAzTmhOtDkila5EN9yFmdLTKEqt
	 eVe8LMe+4PRUMkI4N5ADwZnHIjI/9D2kgyVi8mfxxF/27nYmptPyKlZQH5HUfrPW5xA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=dbX0UP9X;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 9607F606A68C
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:08 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 9607F606A68C
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=dbX0UP9X
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528127;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=qvgaq45g+JsIZJDwFSBISuuWF/U/WR9CqMS9sxhaYos=;
	b=dbX0UP9X3RW9F15yTSwtaDZVQ1HQ9zLieQj9ea13WD7k6hj2KSfDNsa7tb3iSm4LZWnjZJ
	ZKg3Ufcyp/BpPt6uIMjdcWGHUIiDhYkTlmlH8hGvPC9MxUhHt8XSC3RWCIqPF2Pw7mcQWm
	nCOOWK49zqpmsk3EGGP6XPnYoiJI2BA=
Received: from mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-35-165-154-97.us-west-2.compute.amazonaws.com [35.165.154.97]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-266-43yqMuuRP0-0yWO5kopeTQ-1; Thu,
 17 Dec 2026 17:22:05 +0000
X-MC-Unique: 43yqMuuRP0-0yWO5kopeTQ-1
X-Mimecast-MFC-AGG-ID: 43yqMuuRP0-0yWO5kopeTQ_1797528124
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-08.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id A1CEB1800372;
	Thu, 17 Dec 2026 17:22:04 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id A609B3001448;
	Thu, 17 Dec 2026 17:22:03 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 05/40] libtracecmd: Prevents out-of-bound access of filter->last_printed
Date: Thu, 17 Dec 2026 18:21:19 +0100
Message-ID: <20261217172154.749973-6-jmarchan@redhat.com>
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

In tcmd_filter_match() the size of filter->last_printed
(filter->nr_cpus) is taken from tep_get_cpus(tep) which is from the
CPUCOUNT option in the trace file. On the other hand, the index
record->cpu that is used to access the same array in
tcmd_filter_match() and test_stacktrace() is the CPU ID from the
BUFFER option in the trace file.

Reading a crafted trace.dat with a artificialy lower CPUCOUNT results
in out-of-bound access.

Check that record->cpu is within bound before accessing
filter->last_printed.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-filter.c | 5 ++++-
 1 file changed, 4 insertions(+), 1 deletion(-)

diff --git a/lib/trace-cmd/trace-filter.c b/lib/trace-cmd/trace-filter.c
index 4ec822db..7beea37e 100644
--- a/lib/trace-cmd/trace-filter.c
+++ b/lib/trace-cmd/trace-filter.c
@@ -35,6 +35,9 @@ static bool test_stacktrace(struct tracecmd_filter *filter, struct tep_record *r
 	if (id != stacktrace_id)
 		return false;
 
+	if (record->cpu >= filter->nr_cpus)
+		return false;
+
 	return filter->last_printed[record->cpu];
 }
 
@@ -112,7 +115,7 @@ tcmd_filter_match(struct tracecmd_filter *filter, struct tep_record *record)
 			break;
 	}
 
-	if (filter->last_printed)
+	if (filter->last_printed && record->cpu < filter->nr_cpus)
 		filter->last_printed[record->cpu] = !is_stack && !found;
 
 	return found ? TRACECMD_FILTER_MISS : TRACECMD_FILTER_MATCH;
-- 
2.56.1

