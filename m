Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=216.40.44.17
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798051202;
	b=SPJ/YH4g1+lJmWKKiTexIyF8koyA8YCw6EqpFcyeqxmUYirxfQ0pvZ4wUBfsfHneB8b1
	 S/2FTJ4qQCbQfNQet9ySuvrF7pYmhXea/YoMPs3rl/aYelF4bYs3xV1RLe45l3h+LWgWq
	 gx2KF2KXA4ZIGlVJ7eLyUHRkuzukEOf3D79+wnSjP7PwTL3HXPwQEbd0Ld1vg0NR6cRm0
	 H/xvwpyVbf9vDETx8Kc03gK4iowkKB4ncaX/fp1dM+qYpA9aQ45O4OwPOIBuSLgkQseY4
	 OP4ZXPn+LTGkmbCqJWAiImkkUvbt/BUm3p/XhI+hyz3cbUpPl05OKaDam3TVHXmykfQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798051202;
	h=DMARC-Filter:Received:Received:Date:From:To:Cc:Subject:Message-ID:
	 In-Reply-To:References:X-Mailer:MIME-Version:Content-Type:
	 Content-Transfer-Encoding:X-Rspamd-Server:X-Rspamd-Queue-Id:
	 X-Stat-Signature:X-Spam-Status:X-Session-Marker:X-Session-ID:
	 DKIM-Signature:X-HE-Tag:X-HE-Meta;
	bh=Mkz9oLkeCSnF1ExTuJ5H44C/ZXMMGVUrt+3uWdwdpBE=;
	b=SjT/PBqrGmVgUXjif0SbuDeaqFtrsuXcrrWGJXo6jBWiTn5Wg3fh9fMRz8DHrTAwNGJd
	 0/TNy6pxD1x6FwjAHD4HrYV6lvuOtHX4N88V+3utY9h7XoGL1KXg282FL04K/8yS7AXCi
	 2FVjRaaDP+Nridn/wk+sS3++bqTseiNqbi5RhwMXV5WIASwfgp9Tx6ptGKtO8TK9YoscD
	 cBKS0ccVcAcaLqYJSZ24x9eqaKesQIYDuFMcqH8BbozSCFt4k+DXA93QShzpIpZ2ZYxWn
	 XkB1KRRT7erG9uCLHfg1SLEPVbFzfeJe1bZMdMXwhjggjpNoJOnKq233BlLaXkFEuPQ==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=goodmis.org;
	spf=pass smtp.mailfrom=goodmis.org;
	dkim=pass header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=ZOc6YlJ8;
	arc=none smtp.remote-ip=216.40.44.17
Received: from relay.hostedemail.com (smtprelay0017.hostedemail.com [216.40.44.17])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 57841606A68B
	for <linux-trace-devel@vger.kernel.org>; Wed, 23 Dec 2026 18:40:00 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 57841606A68B
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=none dis=none) header.from=goodmis.org
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=goodmis.org
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key, unprotected) header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=ZOc6YlJ8
Received: from omf10.hostedemail.com (lb01a-stub [10.200.18.249])
	by unirelay06.hostedemail.com (Postfix) with ESMTP id 34AB7A86E7;
	Wed, 23 Dec 2026 18:39:58 +0000 (UTC)
Received: from [HIDDEN] (Authenticated sender: rostedt@goodmis.org) by omf10.hostedemail.com (Postfix) with ESMTPA id 5D61332;
	Wed, 23 Dec 2026 18:39:55 +0000 (UTC)
Date: Wed, 23 Dec 2026 13:39:53 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: Jerome Marchand <jmarchan@redhat.com>
Cc: linux-trace-devel@vger.kernel.org
Subject: Re: [PATCH 03/40] libtracecmd: fix off by one mistake in
 read_string()
Message-ID: <20261223133953.169d5c61@gandalf.local.home>
In-Reply-To: <20261217172154.749973-4-jmarchan@redhat.com>
References: <20261217172154.749973-1-jmarchan@redhat.com>
	<20261217172154.749973-4-jmarchan@redhat.com>
X-Mailer: Claws Mail 3.20.0git84 (GTK+ 2.24.33; x86_64-pc-linux-gnu)
X-Mailing-List: linux-trace-devel@vger.kernel.org
List-Id: <linux-trace-devel.vger.kernel.org>
List-Post: <mailto:linux-trace-devel@vger.kernel.org>
List-Help: <mailto:linux-trace-devel+help@vger.kernel.org>
List-Subscribe: <mailto:linux-trace-devel+subscribe@vger.kernel.org>
List-Unsubscribe: <mailto:linux-trace-devel+unsubscribe@vger.kernel.org>
List-Owner: <mailto:linux-trace-devel+owner@vger.kernel.org>
Precedence: list
MIME-Version: 1.0
Content-Type: text/plain; charset=US-ASCII
Content-Transfer-Encoding: 7bit
X-Rspamd-Server: rspamout05
X-Rspamd-Queue-Id: 5D61332
X-Stat-Signature: y7b7byqnji6id64nn868tsjwujnu4jby
X-Session-Marker: 726F737465647440676F6F646D69732E6F7267
X-Session-ID: U2FsdGVkX1+gqGPae8OTIpsEp+MocFZjHNSesuUl3Vo=
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=goodmis.org; h=date:from:to:cc:subject:message-id:in-reply-to:references:mime-version:content-type:content-transfer-encoding; s=dkim1; bh=Mkz9oLkeCSnF1ExTuJ5H44C/ZXMMGVUrt+3uWdwdpBE=; b=ZOc6YlJ8UccAezEgmy/zFkVo6og2SCaAe++zmRcQw4prmfSR4OuggMGp0XNeSKfC8touQUZatdvEmes3nXJtCRy8fqiqttogeaNShZs8uxXTCnfZDJ4cCn8OEc2VsRRU/deC45N8fyzC2oWWqQVQher3VYImliBAu0MIiQeACB4=
X-HE-Tag: 1798051195-549854
X-HE-Meta: U2FsdGVkX19oaO7hp1+DBwmVMfnLHVGZyhsb6PZ/gRIxfo3wg4BmzVBHejWpcxEhMKiHV1dXSv+vJkzGFqfkkT4yCIt916tFF4g3ZTVk3r7KG95kmmDFGQtnzTcnyjx23K3owehEuVEHjwWlsH4p5nfoBDnbnLAwQLH9Q/JqM9AyU6/6M64da01Db2AWAT0POWQP7v4PwfZa4WzhHH/XqQm7ioqARVudDb0iuIMUi1YKoa1Ec1Rk4BndpNS9p/m81JzGLK5Pw6Ota7W/pBhx4i38egiMo3HCkJoGae1f/8O95LL+Y1okjD+q5+ECpd2Z+TuPp+tcfS6vjL4LllDGd1znh476cbwr

On Thu, 17 Dec 2026 18:21:17 +0100
Jerome Marchand <jmarchan@redhat.com> wrote:

Nit, but this one patch uses lowercase in the subject.

> In read_string(), the final copy of long strings is off by one byte:
> 
> if (str) {
> 	size += i + 1;
> 	str = realloc(str, size);
> 	if (!str)
> 		return NULL;
> 	memcpy(str + (size - i), buf, i + 1);
> } else {
> 
> The new size is 'old_size + i + 1', so 'size - 1' is 'old_size + 1'.
> That leaves one byte uninitialized and cause an out-of-bound write for
> the last byte.
> 
> It should be :
> 
>         memcpy(str + (size - i - 1), buf, i + 1);
> 
> Signed-off-by: Jerome Marchand <jmarchan@redhat.com>
> ---
>  lib/trace-cmd/trace-input.c | 2 +-
>  1 file changed, 1 insertion(+), 1 deletion(-)
> 
> diff --git a/lib/trace-cmd/trace-input.c b/lib/trace-cmd/trace-input.c
> index fd4d7506..2ee44edf 100644
> --- a/lib/trace-cmd/trace-input.c
> +++ b/lib/trace-cmd/trace-input.c
> @@ -447,7 +447,7 @@ static char *read_string(struct tracecmd_input *handle)
>  		str = realloc(str, size);
>  		if (!str)
>  			return NULL;
> -		memcpy(str + (size - i), buf, i + 1);
> +		memcpy(str + (size - i - 1), buf, i + 1);

Since the code above this has:

	memcpy(str + (size - BUFSIZ), buf, BUFSIZ);

This would make more sense (and easier to understand) if this was:

		memcpy(str + (size - (i + 1)), buf, i + 1);

as it matches the earlier memcpy() and the reviewer of this code would only
have to make the mental mathematics gymnastics once.

Thanks,

-- Steve



>  	} else {
>  		size = i + 1;
>  		str = malloc(size);

