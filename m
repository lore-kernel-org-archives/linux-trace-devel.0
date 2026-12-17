Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528143;
	b=CArsJdEdTUmHs++xQenyHx/mrDybI/qA0aoBtW16afYE31r8y/8LvF2wlEBF5I/sjJ+i
	 LDweyTQFVNXfjYzDsEWilUlMTYfoe57HzglSTQ7rINEWkQxj9xPrtNzxDVzA0Fmt7aM4s
	 Q7YTZ74Ime/dX7oriVdUDEMP8S1ikUaYj21n1yyQGdBFe9ADrYeL+xu4jl6sxtcYRG1AW
	 7NDRyNUNVNwER7s2vQX6FhC0GwVrocck4pZZ/S2iM0jFrLz4VNCxCkpRpb/F3yTuZR99A
	 qBJE86vWLDFribmMSGnGbr1CthcMPRbw8V2ByZkMMrlAmusMMMf84LjwmZmXODyhgaA==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528143;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=JlxXMIdm2WbWrZFQelJuiRd4eCwsZc0nV0aDei8gXXw=;
	b=5g3lb57NQyUpSONqwIwOaYtymZ/mHykoUR1Zv+OHFg4ztN7V+zR9Q1Ykb3DQ3IHxZAVn
	 nHSSnsLRA41kHeTWyz+PoX/mhgEvqL4M0ODFppYDW+qUtu+TEFfYAYqbCgxEy+/QnwN/Q
	 pT0DwodvmeghomxIQyKxGurg2AoziMJKvw/G9wiTE2yrtSgd1Sw8r1sJDDzWBXZ17eVZj
	 2uZujDfah4beOpkMw1p4ad2empAN4w7I+fY0nwlJlCFhW8fkAn4ha5wShEhioYr4zVFa9
	 we6eakfGhQOH4tGW+6FRDQtpAdn0dwWNPv8OsbUa5O5Cs+zYLLVczT3PfkQgqRQQ2VQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b="Pp5e/lYs";
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 8AD57606A681
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:22 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 8AD57606A681
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=Pp5e/lYs
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528141;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=JlxXMIdm2WbWrZFQelJuiRd4eCwsZc0nV0aDei8gXXw=;
	b=Pp5e/lYsk0k3NJBEAser1syPBdmIxQiMd7DmA0sciz55XCvL2a6Ca6R1FoI7KnekZYXvb1
	50PQoFFn1xY10cn6AL6y3hz8Dev8/E1PWcoWhBMW4QdznwSyBAAOjDiZ/9T1dGqhxv5AhV
	0OGr9WEFh5nsp/mwbGjzh/fvD6IHLgI=
Received: from mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-602-tZl0hcS0Oo-2zp00g1dF3g-1; Thu,
 17 Dec 2026 17:22:18 +0000
X-MC-Unique: tZl0hcS0Oo-2zp00g1dF3g-1
X-Mimecast-MFC-AGG-ID: tZl0hcS0Oo-2zp00g1dF3g_1797528137
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 342751956089;
	Thu, 17 Dec 2026 17:22:17 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 390A430010E9;
	Thu, 17 Dec 2026 17:22:16 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 14/40] libtracecmd: Prevent a data leak in ptp_clock_client()
Date: Thu, 17 Dec 2026 18:21:28 +0100
Message-ID: <20261217172154.749973-15-jmarchan@redhat.com>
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

In ptp_clock_client() the struct ptp_markers_context ctx is never
fully initialized. Only the client half of the ctx.msg buffer is
filled before the message is sent, possibly leaking sensitive data.

Zero initialize ctx at declaration to prevent sending uninitialized
data. Although there is no data leak AFAICT in that case, also
initialize ctx in ptp_clock_server().

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-timesync-ptp.c | 4 ++--
 1 file changed, 2 insertions(+), 2 deletions(-)

diff --git a/lib/trace-cmd/trace-timesync-ptp.c b/lib/trace-cmd/trace-timesync-ptp.c
index 402edeb2..7ad9df6e 100644
--- a/lib/trace-cmd/trace-timesync-ptp.c
+++ b/lib/trace-cmd/trace-timesync-ptp.c
@@ -431,7 +431,7 @@ static int ptp_clock_client(struct tracecmd_time_sync *tsync,
 	struct clock_sync_context *clock_context;
 	struct ptp_clock_offset_msg res_offset;
 	struct ptp_clock_start_msg start;
-	struct ptp_markers_context ctx;
+	struct ptp_markers_context ctx = {0};
 	struct ptp_clock_sync *ptp;
 	struct ptp_marker marker;
 	unsigned int sync_msg;
@@ -526,7 +526,7 @@ static int ptp_clock_server(struct tracecmd_time_sync *tsync,
 	struct clock_sync_context *clock_context;
 	struct ptp_clock_offset_msg res_offset;
 	struct ptp_clock_start_msg start;
-	struct ptp_markers_context ctx;
+	struct ptp_markers_context ctx = {0};
 	int sync_loop = PTP_SYNC_LOOP;
 	struct ptp_clock_sync *ptp;
 	struct ptp_marker marker;
-- 
2.56.1

