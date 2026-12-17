Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528176;
	b=rcCxw0sql0LwRsC4lOeYs1oecAkyi4dUwT9MlWyN/Lc7q4QOboqRUAIUzg5NOgf/iy1T
	 BOlkM5X2J36HclEOHt6jUl7eMmIvqplcY0+MnPyyb/AaLyRgl8SV+hnt/pvHWI2oMoU9+
	 oomEAMz7Z7FL0tK5coyFi9/aXQke2ER8lMqvi04OGsvKrz54WjyM5ubHXeDZObXtCjfFY
	 5lyKw62foGApigXR0VTFBI4MxOdLxmS8oEoABsE+T7pZtjBd1LoUvTLS549WtTkGuJJVa
	 YriCMIY4jXYdlzT8tbUkNVf7TcgR7PPhx3o5JEIEmbaHbF9RMDv+VqKg7AtXjcpp4PQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528176;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=o+yBWk7HEcoSQRHwyyjvrki9H21tL9+kmzzSGDf709U=;
	b=ft7fYkuVLkdg+LLeDoMvrpiX2xj41G854B7EIq8FQanKOBqS8AXIkRUR58KxTc6JK2S8
	 qOVJFYkc5IEEXmkmdkj3jtHXrJIn/6ErGjo8uCJgIa4Vp9e8Wchk4viS00ixMvrsJJPty
	 SErHQ1kO+xAq8nx1jG+VXwKyIezoUUvx8E8P5YYn2SCihTtv/hOj7klsg3np5+NBS9iBE
	 7C3G9RFuia0P0rnDMzjXdjks9vuphjEiGG4uSQ4/83aqervtU+rYwmzT+VvZv+sNFcABa
	 e3QkXjWB5KddaYS21oEhfaVs0DMcFcPmpIwcBaARoXKaQd/YXyqcCznh8bq7a2lvcJw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b="FAwnT/3B";
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id B1598606A683
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:53 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org B1598606A683
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=FAwnT/3B
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528172;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=o+yBWk7HEcoSQRHwyyjvrki9H21tL9+kmzzSGDf709U=;
	b=FAwnT/3BN+JAzkFPy4KeUXvcHsQpTHB10tGyfPANBqZi8yj18exR6ZEzDfwAl2jkBxMtQm
	mNECQuTR7oLy0BmPycyXmeT6QxV0DAag1+SOEEgA89TnWW1oD+TJniAye8Kf8TJR3Q8fHT
	cuboFO8UqIlGxXjAmWIBLihZPbUpkGc=
Received: from mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-116-VaBqa1yqOiqyj0Pz-NVhzA-1; Thu,
 17 Dec 2026 17:22:48 +0000
X-MC-Unique: VaBqa1yqOiqyj0Pz-NVhzA-1
X-Mimecast-MFC-AGG-ID: VaBqa1yqOiqyj0Pz-NVhzA_1797528167
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id C68281956096;
	Thu, 17 Dec 2026 17:22:47 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id C008D300144B;
	Thu, 17 Dec 2026 17:22:46 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 36/40] libtracecmd: Check that cmd_size <= MSG_MAX_DATA_LEN
Date: Thu, 17 Dec 2026 18:21:50 +0100
Message-ID: <20261217172154.749973-37-jmarchan@redhat.com>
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

In msg_read_extra() it is not checked whether cmd_size exceed
MSG_MAX_DATA_LEN. That could lead to out-of-bound write to scratch_buf
later on.

Have msg_read_extra() returns -EIVAL if cmd_size >
MSG_MAX_DATA_LEN.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-msg.c | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)

diff --git a/lib/trace-cmd/trace-msg.c b/lib/trace-cmd/trace-msg.c
index 8739b1b7..a4ef0044 100644
--- a/lib/trace-cmd/trace-msg.c
+++ b/lib/trace-cmd/trace-msg.c
@@ -373,7 +373,7 @@ static int msg_read_extra(int fd, struct tracecmd_msg *msg,
 		return -EINVAL;
 
 	cmd_size = ntohl(msg->hdr.cmd_size);
-	if (cmd_size < 0)
+	if (cmd_size < 0 || cmd_size > MSG_MAX_DATA_LEN)
 		return -EINVAL;
 
 	if (cmd_size > 0) {
-- 
2.56.1

