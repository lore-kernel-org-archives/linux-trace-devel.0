Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.129.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528163;
	b=oZOCEd2bQb/AD+eQHWtipY4jS5me182zNW0vxHEno/EAqA67HQI7KECaSmEnoN70FBLL
	 bj11xsnhy9l7p5mff8M2tfehcntSQHHUzBXV1Vr0X4R+mH1flmaY+Lj3/sMjtxPXFlJwj
	 ma+a2gr6T2t8u8LnV5hnLbP1tc4sEFZWd0xLtZZU9rFRpn5w+wRRZQTYlS4Jtu+ttCsNN
	 VsMuHh53k+F7kVTVlt5XcY05nN55VX2xdyNva3wFgP92XIqeLht1axCLpmUE08jsbRPc7
	 jYmTsjDKLVLPwuV4xOTTJPi7kRXm4Gce9N+KiTjuGGAPQeVRdKR3gQ6gU6efExUyuuw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528163;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:In-Reply-To:References:MIME-Version:
	 Content-Transfer-Encoding:X-Scanned-By;
	bh=j59t22jAJ+PjHYG/YNgqrL/jNLmo8XS4F08EVZ1wVto=;
	b=0+luv9uY7zMAnE7HYvE2fdh/hCk2QLh0t8/yZKovFjBRYXVW7R1ttHVFxgmOPr7+4Mkx
	 uYuXq3y1ENK5jA+VZg2e/i7w5e6DXuyIOUalnZx8C07egPrzR2cwy9ks0hMy/3IbtmKcX
	 ar8JgcP/ucPhqbxb8zCwvHhKWWzYZVFvVdP6mwin5MUMS/ceiR4bPP3bJzbzjg1oyIjkL
	 cWCoQT6Pd7z5oLSyh5kvFe+hsz/+9vLKVf2I/vzCXQIceIUv+UpZa8Np6YRgPx6Tb3Ha4
	 SlPSLfvckGlIRAm/4UpY0njxu6TWpjnEnkFL/1u9Rd3Oq7Bxdn+Ea87K8CTWkHZpuTw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b="QDAFYVj/";
	arc=none smtp.remote-ip=170.10.129.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.129.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 81224606A680
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:40 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 81224606A680
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=QDAFYVj/
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528159;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding:
	 in-reply-to:in-reply-to:references:references;
	bh=j59t22jAJ+PjHYG/YNgqrL/jNLmo8XS4F08EVZ1wVto=;
	b=QDAFYVj/wVrgmCONZ1Yh+9k9YzaEpgyik37xGhVDVeauzMhPQIuT5GzZSlLezU30hJAxCA
	7ryNHG7a/jLBSNjum3ne4gD4r2O6Pmvapml1yeo9WLg5AuxUOTT5Rj0TZ74GEwZzWOfqXW
	j+ll3HePMjaNpqrK08ZJg10dVMbjklw=
Received: from mx-prod-mc-05.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-54-186-198-63.us-west-2.compute.amazonaws.com [54.186.198.63]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-467-vU4AFvE1Mcu9ptVL553yWA-1; Thu,
 17 Dec 2026 17:22:35 +0000
X-MC-Unique: vU4AFvE1Mcu9ptVL553yWA-1
X-Mimecast-MFC-AGG-ID: vU4AFvE1Mcu9ptVL553yWA_1797528154
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-05.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 2A06519560B9;
	Thu, 17 Dec 2026 17:22:34 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 230AA30000E7;
	Thu, 17 Dec 2026 17:22:32 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 26/40] libtracecmd: tracecmd_create_event_hook
Date: Thu, 17 Dec 2026 18:21:40 +0100
Message-ID: <20261217172154.749973-27-jmarchan@redhat.com>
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

When parsing TRACECMD_OPTION_HOOK option, we don't check that
tracecmd_create_event_hook() returns a valid pointer. A malformed hook
string can lead to a null pointer dereference.

Check that tracecmd_create_event_hook() doesn't returns a null
pointer.

Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
---
 lib/trace-cmd/trace-input.c | 4 ++++
 1 file changed, 4 insertions(+)

diff --git a/lib/trace-cmd/trace-input.c b/lib/trace-cmd/trace-input.c
index 18edbc6e..5728b370 100644
--- a/lib/trace-cmd/trace-input.c
+++ b/lib/trace-cmd/trace-input.c
@@ -4258,6 +4258,10 @@ static int handle_options(struct tracecmd_input *handle)
 			break;
 		case TRACECMD_OPTION_HOOK:
 			hook = tracecmd_create_event_hook(buf);
+			if (!hook) {
+				ret = -EINVAL;
+				goto out;
+			}
 			hook->next = handle->hooks;
 			handle->hooks = hook;
 			break;
-- 
2.56.1

