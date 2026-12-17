Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.129.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528128;
	b=T0L+Y4TIa75vpyBhvKykMi/Yl5kDzL8RwwqV+dNRgwQfh+pnCDyAFWMQxQoRVGcfa7oP
	 Ur+NrVWfybGJS4UiV2XIsya9BBquv1+oUHm3nvlDQhzl65RA7h0g3K+nLD6dWAk5Bzn4N
	 Y5JY7pj0XXS6V71mj57bYFTdO6lPWIV5uIS867hTtkQAUu5CFLVJns2V9M7wFXQnr+Trz
	 V3lMZl+fOsrNPlsdDSJdEfM/m+oLvtZ9RxcfMTg8fT4JSpQldyEBwx7lBoSwzFZHrhgu0
	 LxEQdoGjhsuVbc6siL75fGpbi388fPu2xc6ozfMYq8z5RpbbeYkC4O20IoREJFn/X9A==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528128;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=LHSBb2V4Nd4KCwRG/hKTYCPgKktYoaMUvudr/HsN7OQ=;
	b=fTLcNCRAfCCTYtRTV10cXN5WPIvDeckA/lykeTUXqYDoBk8JOpUkAMsW6KU9OkEMATqo
	 UpZI7374WlYGWDJ1KkaoeEOAFe8+CHPXsEdISXdIQa30lRzfbqC+olUhGe6vlM7P33No9
	 io+88Dh6jMa97ysm50nvc8cQK5eSyV8KDGK9Ls1yZRMuJrnd+3FtmeCNC4Uag1YNiHMSP
	 wuJBiq2FMbwDGnSxrhPDGgRMCrkW15Mk7cHNExOokVrg0EmFVnzxffVotkB3bussPMsg+
	 dkyDJq8SY1EZajMD37aMeCIFRyhX/CWrJd5nk0o/UfUcuN7roNvXnj/2eIPXqAIohgg==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=CqprqO4t;
	arc=none smtp.remote-ip=170.10.129.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.129.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 71CB8606A683
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:07 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 71CB8606A683
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=CqprqO4t
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528126;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=LHSBb2V4Nd4KCwRG/hKTYCPgKktYoaMUvudr/HsN7OQ=;
	b=CqprqO4tnri3OON+PJCAbQSBPBMejTKdWjlvJLuNbbNa88KUwfrn9cQ1VE+t3Esaw9kr9x
	JE2/Q6AGZIwEeWTiUBJdVT17mAWfpv+9x14PsUVx8pK0kSuihyINrDgZFKU9T2qmu0xG+0
	UmA15L8DwmCWp1BaxgeAsWh6Xqtzcv8=
Received: from mx-prod-mc-06.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-35-165-154-97.us-west-2.compute.amazonaws.com [35.165.154.97]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-479-M8AbIaYFPOi8-E8zJEqjNQ-1; Thu,
 17 Dec 2026 17:22:04 +0000
X-MC-Unique: M8AbIaYFPOi8-E8zJEqjNQ-1
X-Mimecast-MFC-AGG-ID: M8AbIaYFPOi8-E8zJEqjNQ_1797528123
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-06.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 4DA8E1800378;
	Thu, 17 Dec 2026 17:22:03 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 280C030010E9;
	Thu, 17 Dec 2026 17:22:01 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 04/40] trace-cmd listen: Make sure the option buffer is null terminated
Date: Thu, 17 Dec 2026 18:21:18 +0100
Message-ID: <20261217172154.749973-5-jmarchan@redhat.com>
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

In communicate_with_client(), we rely on the client to send a
null-terminated option. If it isn't, there could be out-of-bound
access of the option buffer in process_option().

Make sure the option buffer is null-terminated.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 tracecmd/trace-listen.c | 1 +
 1 file changed, 1 insertion(+)

diff --git a/tracecmd/trace-listen.c b/tracecmd/trace-listen.c
index 2f505b73..97c66c41 100644
--- a/tracecmd/trace-listen.c
+++ b/tracecmd/trace-listen.c
@@ -465,6 +465,7 @@ static int communicate_with_client(struct tracecmd_msg_handle *msg_handle)
 				s = size - t;
 			} while (t);
 
+			option[size - 1] = '\0';
 			s = process_option(msg_handle, option);
 			free(option);
 			/* do we understand this option? */
-- 
2.56.1

