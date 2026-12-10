Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=23.251.234.3
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1796892549;
	b=zzxmbOlktLd9moOOj26GyC8NPHMXZHoLH9uTVmuKZ26xsedMuv30GbzrB+6HCT1LnSvG
	 PLEvLsjLI86zIWTWm0Mo1VSPktga/8sd9PfaaOGKTaYNzAyUPMGRaW/jtLzZq6vCsbeY7
	 kNR2FftHRnTf0z/CjiFiUj5G3fg5+SNGrXDg5YcYknsgo1CFL2KFXkCF9/mrju0D9w6yB
	 MijJT55Rz7fogU5l0GIXZhVSmaBvpUX9ATKg41nGmo/OdmtQYEQLLUaYGbw9+XlXN2srs
	 NcJRT9E+kqwt5EoBeVPUKHUFzJwEWem2pWNASjD4Qk0jOjxVObt5sP02NNMG7TkYR1Q==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1796892549;
	h=DMARC-Filter:DKIM-Signature:DKIM-Signature:From:To:Subject:
	 MIME-Version:Content-Type:Content-Transfer-Encoding:Message-ID:Date:
	 Feedback-ID:X-SES-Outgoing;
	bh=JqVucHWzh31BbLCHUp5N2moXb6RslyPMhoAOz6d0hZc=;
	b=mp91BMt4TvfNokvrqhSkLfGVBuMBAED01qlYYKB+XQBzFgayo93NgJwXiPaRkbwEffNJ
	 BvFkbHxNBvHDbx5WapWPekeV2Ks1suVdmS0NN3qhIQFDmuy+AKq0w1jMNkEM8FOvXkY7g
	 vFUTe2+bju+cOf4BQHqFPtfyDRCp45Gv9MeO4npWvFRmddfGkzKhQ5M2MFZQhjRYpD7+0
	 cRqMY8X6WOF7HfW79BiSAuOVGb7cuyUNKbFnJ3szaxC1Byb4b7kNqiF/Z/+bZ5Sxsb8bT
	 cACGE3iLnzKBe7dQRBSpIWr6NJdS6fhS7cT7kl2YeUnhyTsH2k+2uH8A9zlC1Tc4c8g==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=none header.from=chinamailservice.com;
	spf=pass smtp.mailfrom=ap-northeast-1.amazonses.com;
	dkim=pass header.d=chinamailservice.com header.i=@chinamailservice.com header.a=rsa-sha256 header.s=dhsz5z7vkfw4ydv63ebsk4cxzpnfwm3n header.b=f9ywAUjT;
	dkim=pass header.d=amazonses.com header.i=@amazonses.com header.a=rsa-sha256 header.s=zh4gjftm6etwoq6afzugpky45synznly header.b=fSm6xQc4;
	arc=none smtp.remote-ip=23.251.234.3
Received: from e234-3.smtp-out.ap-northeast-1.amazonses.com (e234-3.smtp-out.ap-northeast-1.amazonses.com [23.251.234.3])
	(using TLSv1.3 with cipher TLS_AES_128_GCM_SHA256 (128/128 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id D4A8A606A32D
	for <linux-trace-devel@vger.kernel.org>; Thu, 10 Dec 2026 08:49:08 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org D4A8A606A32D
Authentication-Results: smtp.subspace.kernel.org; dmarc=none (p=none dis=none) header.from=chinamailservice.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=ap-northeast-1.amazonses.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (2048-bit key, unprotected) header.d=chinamailservice.com header.i=@chinamailservice.com header.a=rsa-sha256 header.s=dhsz5z7vkfw4ydv63ebsk4cxzpnfwm3n header.b=f9ywAUjT;
	dkim=pass (1024-bit key, unprotected) header.d=amazonses.com header.i=@amazonses.com header.a=rsa-sha256 header.s=zh4gjftm6etwoq6afzugpky45synznly header.b=fSm6xQc4
DKIM-Signature: v=1; a=rsa-sha256; q=dns/txt; c=relaxed/simple;
	s=dhsz5z7vkfw4ydv63ebsk4cxzpnfwm3n; d=chinamailservice.com;
	t=1796892547;
	h=From:To:Subject:MIME-Version:Content-Type:Content-Transfer-Encoding:Message-ID:Date;
	bh=JqVucHWzh31BbLCHUp5N2moXb6RslyPMhoAOz6d0hZc=;
	b=f9ywAUjTwU5v+aXG0T8dJfd6ih/k8z+0IWAsS1ym4EYPK6to+MUsElVD0KCBpGE1
	Mgf9XovBsR5MPuRcdRwvAKu1iIDxuk48aUx1FMqZpMdRutn4d2/fhgPf73YApvgRA4+
	MVQK7UCQfrvc7Id9rPqX7VgOPtqygKl77fKv2PgO0s5AJmr4rmSBsXJBH8exFYcoSZO
	6BLs2CT1zd6Pq0wKuv7YaECrRO/5bGmhAWzvl5/uLWk1Rng+LdF1vERDzLy5fknJwKu
	Bzlz0cirwumRXJBcYJKskj3v3pZrDZzyFojyPtZe5ffNJu4p4Oi4Y/e/sEKrmjC/Buz
	/7lYjx4gTA==
DKIM-Signature: v=1; a=rsa-sha256; q=dns/txt; c=relaxed/simple;
	s=zh4gjftm6etwoq6afzugpky45synznly; d=amazonses.com; t=1796892547;
	h=From:To:Subject:MIME-Version:Content-Type:Content-Transfer-Encoding:Message-ID:Date:Feedback-ID;
	bh=JqVucHWzh31BbLCHUp5N2moXb6RslyPMhoAOz6d0hZc=;
	b=fSm6xQc4CjaeOTwCHqVAESiar3793O3ZZTx29NLOg4BTMikLrPs3WFAeMLac6Jsf
	O1jQ5niTWYLS7DxfWVK9o2OGRIRULssSxrwiOx+pd1vXmMSEjd1bxGGPQFgSQSWU/tS
	4pPut/Gpl7AhY2kjp5ku5EnivBY/rZepuL5bdJWM=
From: Customer Care <care@chinamailservice.com>
To: linux-trace-devel@vger.kernel.org
Subject: =?UTF-8?Q?Scheduled_suspension_of_your_AWS_account=E2=80=8B=E2=80=8D?=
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
Message-ID: <010601a25f245a1d-a61ba804-6535-48bb-9c8d-d51394ee9af1-000000@ap-northeast-1.amazonses.com>
Date: Thu, 10 Dec 2026 08:49:07 +0000
Feedback-ID: ::1.ap-northeast-1.Ft7eluOYmSKQUkTcnI8PM+9Xat6Asi8qc1bS/8WgUkQ=:AmazonSES
X-SES-Outgoing: 2026.12.10-23.251.234.3

Hello,

An unpaid balance on your AWS account has placed it in the suspension queue=
. The suspension takes effect on 15 December 2026.

Sign in to your AWS console to settle the balance and remove the account fr=
om suspension.

Kind regards,
Customer Care

https://us-east-2-suspension-notice-c529.s3.us-east-2.amazonaws.com/account=
/suspension.html
=E2=80=8C=E2=80=8D
