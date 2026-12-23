Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=216.40.44.13
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798042462;
	b=yNtU7hUvmuRnDKaPuDCuEY/jH4jkgMfoHdise9/1GjmjzfPhV7HGq/tNhSn0dp9k5q2/
	 6gBZlzhh1Fb3cjTBdnZmYYhj0IusoRUdkNhJb35/6xePjPMyLViXmqcXTE5vclHVf7ize
	 f4/g+QMPY816RII+ftmy2ItKa2wNqf2HeN6SEhg+82eTlduCRlVQS3ieqpHkl/U6N0sUr
	 WqGWwPgVtIK5caJ8exafQqKdnhe5FYT8xR1m92AfI9fI3zUFmFYFGSQoamMSbtAHxpb9J
	 bc0CynPeZm87ovi9IDkLYT/HHqrY0DuCUXbiiT032zm3/BG4tfZvSsd33WEqyyAS8kQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798042462;
	h=DMARC-Filter:Received:Received:Date:From:To:Cc:Subject:Message-ID:
	 In-Reply-To:References:X-Mailer:MIME-Version:Content-Type:
	 Content-Transfer-Encoding:X-Rspamd-Server:X-Rspamd-Queue-Id:
	 X-Stat-Signature:X-Spam-Status:X-Session-Marker:X-Session-ID:
	 DKIM-Signature:X-HE-Tag:X-HE-Meta;
	bh=mjU11teXRIywiasVk6BaxYeEvfJUxpw4ZD3hUe9wXFI=;
	b=U6W+YozowZTjRsfu8etahJnaGXMTf7dRLXLrpJPIpgGj+hZIqGg3R8K7BD/kCQHa+usw
	 lt8m0H5S+WH2y3dcxqDAHek/BL7sUIU0GIE6Hj68mogJ12sUbBsKpdXPw0KjnPo7GM5PP
	 IKF/mwV8u5GxD7qMtfQbXFnBBrDjBTLCBCjMr8yGBv/nYSI3LFk6Fs3eB248FE/9U8/yW
	 PezxuVslCTpIgKl0VIZH/mbZ+D06/gJzfbrCsLw/7J4heo/fA5jriWP1IBWequh808g3m
	 GdSDvR9+zVbUvlovbNFTmd7VBHmDTKy6naUXmI4KuijMA1tuZzmdouU14jCeOFtxuPw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=goodmis.org;
	spf=pass smtp.mailfrom=goodmis.org;
	dkim=pass header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=T4T+57es;
	arc=none smtp.remote-ip=216.40.44.13
Received: from relay.hostedemail.com (smtprelay0013.hostedemail.com [216.40.44.13])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id 77F12606A31A
	for <linux-trace-devel@vger.kernel.org>; Wed, 23 Dec 2026 16:14:21 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org 77F12606A31A
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=none dis=none) header.from=goodmis.org
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=goodmis.org
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key, unprotected) header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=T4T+57es
Received: from omf05.hostedemail.com (lb01a-stub [10.200.18.249])
	by unirelay05.hostedemail.com (Postfix) with ESMTP id C15D440708;
	Wed, 23 Dec 2026 16:14:11 +0000 (UTC)
Received: from [HIDDEN] (Authenticated sender: rostedt@goodmis.org) by omf05.hostedemail.com (Postfix) with ESMTPA id 38C0F2001B;
	Wed, 23 Dec 2026 16:14:08 +0000 (UTC)
Date: Wed, 23 Dec 2026 11:14:06 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: Giulio Benetti <giulio.benetti@benettiengineering.com>
Cc: linux-trace-devel@vger.kernel.org
Subject: Re: [PATCH v4] libtraceevent: Fix build failure due to btf on Linux
 < 6.0
Message-ID: <20261223111406.6ae6f6db@gandalf.local.home>
In-Reply-To: <20261109102647.331565-1-giulio.benetti@benettiengineering.com>
References: <20261107162956.3304797b@fedora>
	<20261109102647.331565-1-giulio.benetti@benettiengineering.com>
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
X-Rspamd-Queue-Id: 38C0F2001B
X-Stat-Signature: 4bhdy4c4pz8zzigbt6opc8uc1dktwoz4
X-Session-Marker: 726F737465647440676F6F646D69732E6F7267
X-Session-ID: U2FsdGVkX18K1d1UsRR40SnuG6+jXt5AaBJIFm22GoA=
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=goodmis.org; h=date:from:to:cc:subject:message-id:in-reply-to:references:mime-version:content-type:content-transfer-encoding; s=dkim1; bh=mjU11teXRIywiasVk6BaxYeEvfJUxpw4ZD3hUe9wXFI=; b=T4T+57esjd1iukbJro66T3f65iOSkFdd7riLYRSfrst7TXJE6qUhPe6HLG3+HQUP5avg+yMZs7V6pKwhQFoJJasSAD2SmRLWh9amASMgCjRAe/KGtB6D7MsC8jH4qIDj9Jd7a5PaFdkC5NzIJabLGO6bBEQ2DRY3dXYBjQrsuKY=
X-HE-Tag: 1798042448-110274
X-HE-Meta: U2FsdGVkX18z3qncb4NdlnOCCbGc370N7Y4g7U87Wjsy9bjDKZdBPBw044e/7kCe90t296TbWGw3wjFgHro0sx5g6Obv6Syg/TyQPmUgf5tzxMBgBspfIArgkgJaWkmTHs4FSNVh0XsJO96hnY9SKQM3fROh6gwcR5nfLbH7ZDASfFGD/hkxYbacj/aecTZl6oF/iNbshYdR13a+TynoMzuy4IRRy3RWLWgQvUEnDHhVTkY5Ck5gH9YON61HWfjZUELW4RCvMx3FfM9RPEtCHSOTvheDhKCB1/scUGR6EOgce332MLilSG2ego+atUYBMNha2G96BfMy73XGTa2DkNaIwtn/ESUmeOYNVeZoSDsIE5tPZO5/+SFqWmrRXXrikUcI9S0BE1tJlcyyNqXKc8lV9VP5+4SgYZN45Ihsxx5tzAJrALcdV3uj2dZmS+DGHhUCSx2xV/2qXyx/VMAdmw==

On Mon,  9 Nov 2026 11:26:47 +0100
Giulio Benetti <giulio.benetti@benettiengineering.com> wrote:

Hi Giulio,

Sorry for the late reply, I've been swamped in handling upstream Linux
kernel patches from AI bots.

Anyway, I'll look at this and I have a couple of comments. You don't need to
send another patch from these comments. If I find something in my further
reviews, then you can send a v5.

One, is that new versions of a patch should always start a new thread. That
is, they should not be a reply to the previous version. That just makes it
more difficult for maintainers to find versions of a patch when they are
within a tree of another patch's replies.

> With commit:
> https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git/commit/?id=6089fb325cf737eeb2c4d236c94697112ca860da
> enum BTF_KIND_ENUM64 has been firstly introduced and this is the latest
> BTF_KIND_* enumaration to be added to libtraceevent. So let's check
> in runtime, both in Makefile and meson, if BTF_KIND_ENUM64 does exist
> as well as struct btf_enum64 members name_off, val_lo32, val_hi32 to
> make sure the entire enum64 facility is defined and guard for NO_BTF
> selectively in trace-btf.c.
> If it's not there let's disable btf support.
> 
> Signed-off-by: Steven Rostedt (Google) <rostedt@goodmis.org>

Note, you should never add a "Signed-off-by" from somebody else. I know I
gave you the code, but the Signed-off-by has legal meaning. You can add
other tags from other people (like tested-by or reviewed-by) but
Signed-off-by is similar to a real signature and adding it for someone else
is similar to forgery. Also, you added "(Google)". I quit Google back in
March. So not only is adding this not legal, it is also incorrect.

What you should do instead, is state that you based code off of someone
else and show the link:

  This is based on code by Steven Rostedt.

  Link: https://lore.kernel.org/all/20260208172234.3a181553@robin/

> Co-authored-by: Giulio Benetti <giulio.benetti@benettiengineering.com>

And you are the author, not the co-author.

But thank you for trying to give credit to me. Now you know how to do it
properly next time.

I'll go and review the patch now. If I don't find anything, I'll make the
proper updates to the change log and pull it in.

Thanks,

-- Steve

> Signed-off-by: Giulio Benetti <giulio.benetti@benettiengineering.com>
