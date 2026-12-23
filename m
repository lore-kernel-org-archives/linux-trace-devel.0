Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=216.40.44.11
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798049670;
	b=fEq5Zc4QpBb2gxV5M5WhgYugw/kAFyOrfRm24fKUsVm4d7eVIpkVp2t/nTFWj8HoL0Xz
	 Z5KQTcan/UnXLe7oJj0gBU+GTd24Adq89mbqC4gtHwfzDYeZHIGEVgy9vLTvfdKsZjXSh
	 Wcnjo1GLvKVMa/62U16vCdsZCx708Dxip9gwoX5xFyAo+vNyI1vihQIkJybx61LdGpPhW
	 2kYP7hIBMi4+bawcWq9E0dhGBLiZ7vxQ57T8lVP/m/0ysAC8yxb67vjGPdxZG8c0OxLdM
	 9laj1pn+91URVNa3Cm/g4QOq7hPoDILU+YPBLzZ8vobMj0uTS4AZW++TwobHOSnkQrg==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798049670;
	h=DMARC-Filter:Received:Received:Date:From:To:Cc:Subject:Message-ID:
	 In-Reply-To:References:X-Mailer:MIME-Version:Content-Type:
	 Content-Transfer-Encoding:X-Rspamd-Server:X-Rspamd-Queue-Id:
	 X-Stat-Signature:X-Spam-Status:X-Session-Marker:X-Session-ID:
	 DKIM-Signature:X-HE-Tag:X-HE-Meta;
	bh=a6Gtxq4RA+DTILimaagsMwz1EqtCQCrc6YZNhVvLuoI=;
	b=vUy6NpHSU2TPMIiHitP5eYiG7d5mMlimGbdmnBBkcH4N0xqxdsSE+TJAP/Nb+aXI89bA
	 L+N0wph1iLTVRnEBvA1hwNIQMcpXP32JoTEfZwkUMFBQpx4h+h4Ux5TUCbgabbEZtV6Mh
	 Qr0J2uu5IeKeai4vd5MEAxqxdUKAICK81LHhFS+rI+E7ObHGP5wv0qjY3ZV6Iwif6jITD
	 UrJE6iH4IgJ8n3P2tXH72b31v6V4Ug34Bjoop9KbyRbQ8a88/cj1OpmgNQa5XMgv5RS0t
	 GpchjtKyfYz3b6l3tSTQck+Vn54oKMofjzS4583xe6RNfNwrlJrY8PeVFKDPwTLqXXA==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=goodmis.org;
	spf=pass smtp.mailfrom=goodmis.org;
	dkim=pass header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=PEqw+Jh6;
	arc=none smtp.remote-ip=216.40.44.11
Received: from relay.hostedemail.com (smtprelay0011.hostedemail.com [216.40.44.11])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 1D4C2606A336
	for <linux-trace-devel@vger.kernel.org>; Wed, 23 Dec 2026 18:14:28 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 1D4C2606A336
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=none dis=none) header.from=goodmis.org
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=goodmis.org
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key, unprotected) header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=PEqw+Jh6
Received: from omf14.hostedemail.com (lb01a-stub [10.200.18.249])
	by unirelay07.hostedemail.com (Postfix) with ESMTP id CD02C1605E2;
	Wed, 23 Dec 2026 18:14:27 +0000 (UTC)
Received: from [HIDDEN] (Authenticated sender: rostedt@goodmis.org) by omf14.hostedemail.com (Postfix) with ESMTPA id 0574D30;
	Wed, 23 Dec 2026 18:14:25 +0000 (UTC)
Date: Wed, 23 Dec 2026 13:14:24 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: Sudip Mukherjee <sudipm.mukherjee@gmail.com>
Cc: linux-trace-devel@vger.kernel.org
Subject: Re: [PATCH] libtraceevent: Fix BTF header size validation
Message-ID: <20261223131424.6620f8a7@gandalf.local.home>
In-Reply-To: <20261126144953.918779-1-sudipm.mukherjee@gmail.com>
References: <20261126144953.918779-1-sudipm.mukherjee@gmail.com>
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
X-Rspamd-Server: rspamout07
X-Rspamd-Queue-Id: 0574D30
X-Stat-Signature: boo8b5nwd1ypk3xex3horysmpb9zdwfn
X-Session-Marker: 726F737465647440676F6F646D69732E6F7267
X-Session-ID: U2FsdGVkX1+x2VtaQtjdKFMwugQKb+jWPIdgmuU+WZk=
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=goodmis.org; h=date:from:to:cc:subject:message-id:in-reply-to:references:mime-version:content-type:content-transfer-encoding; s=dkim1; bh=a6Gtxq4RA+DTILimaagsMwz1EqtCQCrc6YZNhVvLuoI=; b=PEqw+Jh6C7KpzdXauz7WwkRe/Wf240x49y5PMW6wIKp6V/ZVpkx/33rz3H4TD68JDBb8cZR5L3drEV7AviLb0LOsnEI/w+zLm/dJZxdpqRECMImUsHjxJX11seXqSOobYdacPjO0WyS7oW/5kFt46iyDOoD286W6aor7F7vzDYQ=
X-HE-Tag: 1798049665-701111
X-HE-Meta: U2FsdGVkX1+6hl6D9Mkr9oXsUf9fso49ZTOTW/4Y/Xp7oLIfsCdGsbXt9cBhayif3wEEQ1ZxLW2xS9QS9tJjmlF5fP006cDh80mGTGR0diwRtKAqbAFGsXxdZuXS5ThKhHfnrlY6Bv27xCSjSiQsfzljoreErfAZaA1aLIljS12Y/04a9m2u2sKmXDukG7cU5aKVpetZw59OMPv6Tr5174iNst50FcdOqH1P89pLV+GrC3IqzUn85bvqyfIXQG4flbsO8BpTVEtpi8rrH2pLV7URbZqP976ek+n4Y1CnPUchbW3GmFfZ+3/MTrRF9G3ht4ZyJyLVeLp7AduSWXo3O/vyNidC0x+zKOUAOEQjFGKbQM5FG4goHjhEka+81QMqx5rnzB/WSEeAlQULWA/PTyFAhIHSas0PorHoXcACGEk=

On Thu, 26 Nov 2026 14:49:53 +0000
Sudip Mukherjee <sudipm.mukherjee@gmail.com> wrote:

> The btf_init() function was rejecting valid BTF data from kernels
> prior to v7.1 because it compared the header's hdr_len field against
> sizeof(*btf->hdr) instead of the minimum valid BTF header size.
> 
> The BTF header format originally consisted of 24 bytes. Starting with
> kernel v7.1, two new fields were added to support the layout section:
> 
>     __u32   layout_off;
>     __u32   layout_len;
> 
> This extended the header to 32 bytes.  As a result,
> sizeof(struct btf_header) is now 32 bytes.
> 
> However, kernels prior to v7.1 still emit BTF data with hdr_len = 24,
> since they do not include the layout section. The validation in
> btf_init():
> 
>     if (btf->hdr->hdr_len < sizeof(*btf->hdr))
> 
> therefore fails with "Header (24) smaller than expected header 32"
> and rejects perfectly valid BTF data from these older kernels.
> 
> Fix this by validating hdr_len against the minimum valid BTF header
> size (24 bytes) instead of sizeof(*btf->hdr). This allows libtraceevent
> to correctly parse BTF data from both pre-v7.1 kernels (hdr_len=24)
> and v7.1+ kernels (hdr_len=32), while still rejecting truly malformed
> headers.
> 

Thanks for sending this. But Frank Heimes sent a more robust version of
this fix the day before you.

  https://lore.kernel.org/all/20261125064151.2219-1-frank.heimes@canonical.com/

I'm going to be applying Franks.

-- Steve


> Signed-off-by: Sudip Mukherjee <sudipm.mukherjee@gmail.com>
> ---
>  src/trace-btf.c | 11 ++++++++---
>  1 file changed, 8 insertions(+), 3 deletions(-)
> 
> diff --git a/src/trace-btf.c b/src/trace-btf.c
> index 2d66e01..43b08d5 100644
> --- a/src/trace-btf.c
> +++ b/src/trace-btf.c
> @@ -257,9 +257,14 @@ static struct tep_btf *btf_init(void *raw_data, size_t data_size)
>  		goto fail;
>  	}
>  
> -	if (btf->hdr->hdr_len < sizeof(*btf->hdr)) {
> -		tep_warning("Header (%d) smaller than expected header %zd",
> -			    btf->hdr->hdr_len, sizeof(*btf->hdr));
> +	/*
> +	 * The minimum valid BTF header is 24 bytes. Kernels prior to v7.1
> +	 * emit hdr_len=24, while v7.1+ kernels added layout_off/layout_len
> +	 * fields making it 32 bytes. Accept any header >= 24 bytes.
> +	 */
> +	if (btf->hdr->hdr_len < 24) {
> +		tep_warning("Header (%d) smaller than minimum expected 24 bytes",
> +			    btf->hdr->hdr_len);
>  		goto fail;
>  	}
>  

