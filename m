Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=54.240.8.57
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1796809789;
	b=seHAXhFReXKwiho4eunpU9InxLQqMc/tUhCNDL19P/dokER9inGujaXt8dldrQYFDDuo
	 fhMLgNyhj/unKaEDo5igjK/JEF/7CN7tJ/Q4ASXiePRIXngK05l8SRENKcpAyEY70v1Wd
	 vEFWPsoWZUCzRGLRmVCKKwdMBXXAb+IP6TyaR4okpFpPYIvD3ZJQBNrtyWDA+vCT1D4aZ
	 QDNzzeNdStuQCp07A+6iGHAzGbs3SY1UYOmNZsEv1oJ2c2vHoCDGdZuCEhygAItob4F7n
	 OFOZiMVDCFVO1Qx91Fe+IUkfL/U1ijfGxy7VXAdjCGnJ+wMTqCV470noLW+rpq7/+Aw==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1796809789;
	h=DMARC-Filter:DKIM-Signature:From:To:Subject:MIME-Version:
	 Content-Type:Content-Transfer-Encoding:Message-ID:Date:Feedback-ID:
	 X-SES-Outgoing;
	bh=xPcdz7vwPhYvEg+Xlwy6DHFfzHLTVXedz4vQKzaAhro=;
	b=10KVJjbSrY9vevpKtCgV2wDlqQIKqey1tEtbOdmdJZSriMdbPFmQ9H/T/q//IDTHWBfQ
	 lRy0bkzirD0WAKX3MzGy/C7PsmRvx3s9CvqMWnihAUnGnmg8BaWDTLWCxHw+7A804U5nN
	 3lSit4Uby54OHBXJNvPRE1NhX44hA1anwUh0S4dVxnFKRvwWKE97ME8GDym57pUCSEKK+
	 Btgcgj63WWKb6F8h3TFUYwTnVlAgofZud9Z/L/Deh/zXqBv1+a+7+CBC0JFeJNVOsq8He
	 sAMUvVI4Nvc01v/wjqWL45OZwVlptqgBA3S+RSHGyo66krFJBf16VQSx7JwNoMfQZXw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=none header.from=mslogicmx.net;
	spf=pass smtp.mailfrom=amazonses.com;
	dkim=pass header.d=amazonses.com header.i=@amazonses.com header.a=rsa-sha256 header.s=224i4yxa5dv7c2xz3womw6peuasteono header.b=TsbY0vI4;
	arc=none smtp.remote-ip=54.240.8.57
Received: from a8-57.smtp-out.amazonses.com (a8-57.smtp-out.amazonses.com [54.240.8.57])
	(using TLSv1.3 with cipher TLS_AES_128_GCM_SHA256 (128/128 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id F0124606A32F
	for <linux-trace-devel@vger.kernel.org>; Wed,  9 Dec 2026 09:49:48 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org F0124606A32F
Authentication-Results: smtp.subspace.kernel.org; dmarc=none (p=none dis=none) header.from=mslogicmx.net
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=amazonses.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key, unprotected) header.d=amazonses.com header.i=@amazonses.com header.a=rsa-sha256 header.s=224i4yxa5dv7c2xz3womw6peuasteono header.b=TsbY0vI4
DKIM-Signature: v=1; a=rsa-sha256; q=dns/txt; c=relaxed/simple;
	s=224i4yxa5dv7c2xz3womw6peuasteono; d=amazonses.com; t=1796809788;
	h=From:To:Subject:MIME-Version:Content-Type:Content-Transfer-Encoding:Message-ID:Date:Feedback-ID;
	bh=xPcdz7vwPhYvEg+Xlwy6DHFfzHLTVXedz4vQKzaAhro=;
	b=TsbY0vI4pnXn4TYgS/Aw6qsX/mq6tgQPYpU8IosbHwGqg7FRBm5xQa5OI5F5mevH
	OWQfCjigBi3PWMQ5EzaWeJOzO2PSL9CNfT2uAe6cOEjoa16IvJRFyH5SBfHc24C+IKX
	8uYZlg7BAB3317j7MaFgLmUpfQFms3nQuqRK45P8=
From: Customer Billing <support@mslogicmx.net>
To: linux-trace-devel@vger.kernel.org
Subject: =?UTF-8?Q?About_your_AWS_account_(?=
 =?UTF-8?Q?suspension_12_December)=E2=80=8D=E2=80=8D?=
X-Mailing-List: linux-trace-devel@vger.kernel.org
List-Id: <linux-trace-devel.vger.kernel.org>
List-Post: <mailto:linux-trace-devel@vger.kernel.org>
List-Help: <mailto:linux-trace-devel+help@vger.kernel.org>
List-Subscribe: <mailto:linux-trace-devel+subscribe@vger.kernel.org>
List-Unsubscribe: <mailto:linux-trace-devel+unsubscribe@vger.kernel.org>
List-Owner: <mailto:linux-trace-devel+owner@vger.kernel.org>
Precedence: list
MIME-Version: 1.0
Content-Type: text/plain; charset=UTF-8
Content-Transfer-Encoding: quoted-printable
Message-ID: <010001a25a358a63-e5a6d07a-0e88-4793-a56d-294db2ad74b5-000000@email.amazonses.com>
Date: Wed, 9 Dec 2026 09:49:48 +0000
Feedback-ID: ::1.us-east-1.n+24UPVcaYZJiGnc8Dt+DsYB4MesNF1Vay6PuGlAPgo=:AmazonSES
X-SES-Outgoing: 2026.12.09-54.240.8.57

Hello,

We need to let you know that your AWS account will be suspended on 12 Decem=
ber 2026 because a recent payment did not go through.

Please sign in to your AWS console to settle the balance:

https://us-east-2-final-notice-0ffd.s3.us-east-2.amazonaws.com/account/fina=
l.html?ref=3Dbilling&utm_medium=3Daccount-notice

Kind regards,
Customer Billing Team=E2=80=8D=E2=80=8B
