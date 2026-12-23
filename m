Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=216.40.44.15
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1798043445;
	b=u5lDq465k8pNQPB0jTR5y7MASa/gODbkTykcjpbVOzOn9k/nZtEN2hBkTSjW3AIIIq0J
	 iNSYPm0CG1M+8naXXGNQEk7ENtPR6Y2u3/OVwI2G97mfkOSUolgSf2H6tDju3PsNPzi7w
	 AFd3yEc/8+wRzf9NquTdLrzi21nPAO4RtjxHgNoD5Vclqce/hGCyvaB+G40+hL29g/+60
	 eid+ACzq/K6DSye8ghd8YY2BLv4minrYe0Zu9yKUrQpa68jsAyGPRwXHvLv+nLeq76ul8
	 ccbHovY/7APZY2omwdXFsKI0zAoz27wbsqaGWfqJfuuocBIsPbyuymisHi+/QuX6J3Q==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1798043445;
	h=DMARC-Filter:Received:Received:Date:From:To:Cc:Subject:Message-ID:
	 In-Reply-To:References:X-Mailer:MIME-Version:Content-Type:
	 Content-Transfer-Encoding:X-Rspamd-Server:X-Rspamd-Queue-Id:
	 X-Stat-Signature:X-Spam-Status:X-Session-Marker:X-Session-ID:
	 DKIM-Signature:X-HE-Tag:X-HE-Meta;
	bh=+mTc+iR+66AYMGPkgh2iVuq5YNQNnx18Kc6xY/E5cS8=;
	b=KsX4JBiB5hd+1o3ozMyqb5533/3nYIILHQOBoMkyHSZ7XktDBXf/SM9slI2jo7JKK6ul
	 A1B9UCO4JQl2O2x5XDWhZ0liAOCYS+Sy01vLhmdY5UUJonrwtPv1gkPvGS0seB8OvTflO
	 MYuVkgnxttViZhlP9lhb4fMNflFshBVbKvfCLQ6Dz1zp+mk1m0wC0J+JohbGVh4x1y4aW
	 9UqmV/ztqvn80q36RWO0F0WOM2sCHmkXdZbOYthzy9Qbq/PJA0ADyr/1a8xs7ONQnII+s
	 MeWKKircnJWOCIpa4rksiVj+jOMgW1k0BmOuCoLWPXlL+91I7P1I13Z/0tQpEa5Wu0g==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=goodmis.org;
	spf=pass smtp.mailfrom=goodmis.org;
	dkim=pass header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=H4dojQzB;
	arc=none smtp.remote-ip=216.40.44.15
Received: from relay.hostedemail.com (smtprelay0015.hostedemail.com [216.40.44.15])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id C44EC606A31A
	for <linux-trace-devel@vger.kernel.org>; Wed, 23 Dec 2026 16:30:44 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org C44EC606A31A
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=none dis=none) header.from=goodmis.org
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=goodmis.org
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key, unprotected) header.d=goodmis.org header.i=@goodmis.org header.a=rsa-sha256 header.s=dkim1 header.b=H4dojQzB
Received: from omf03.hostedemail.com (lb01a-stub [10.200.18.249])
	by unirelay04.hostedemail.com (Postfix) with ESMTP id CC9CE1A0817;
	Wed, 23 Dec 2026 16:30:35 +0000 (UTC)
Received: from [HIDDEN] (Authenticated sender: rostedt@goodmis.org) by omf03.hostedemail.com (Postfix) with ESMTPA id B24E16000F;
	Wed, 23 Dec 2026 16:30:31 +0000 (UTC)
Date: Wed, 23 Dec 2026 11:30:26 -0500
From: Steven Rostedt <rostedt@goodmis.org>
To: Giulio Benetti <giulio.benetti@benettiengineering.com>
Cc: linux-trace-devel@vger.kernel.org
Subject: Re: [PATCH v4] libtraceevent: Fix build failure due to btf on Linux
 < 6.0
Message-ID: <20261223113026.7671b625@gandalf.local.home>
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
X-Rspamd-Server: rspamout06
X-Rspamd-Queue-Id: B24E16000F
X-Stat-Signature: htnxxt6hmrk3e5comhft7h5sm4nnap7f
X-Session-Marker: 726F737465647440676F6F646D69732E6F7267
X-Session-ID: U2FsdGVkX1/JsxH5BI0d8zcBguM5nyUb7TeUqcESpFM=
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=goodmis.org; h=date:from:to:cc:subject:message-id:in-reply-to:references:mime-version:content-type:content-transfer-encoding; s=dkim1; bh=+mTc+iR+66AYMGPkgh2iVuq5YNQNnx18Kc6xY/E5cS8=; b=H4dojQzBNzHJ/6jz9LvxFj3foQmkZilPRX2p3b0cHbqCPIYpyTQoEaJrfyr7Yw6Of9AvQKa8JHPOVGBnnQnaO+iJVDHg2mK6IU4zHQL1OKPG2W9FV6f7xEvNdQrtRqjy3ISNwVoaf6xb024X4vM+zsVKJhB4ZnAmfClsgEhDR8E=
X-HE-Tag: 1798043431-860416
X-HE-Meta: U2FsdGVkX183p/3UDiPDHBJUMvT5eV98x13dOjWATOhLWCRNQIHM+TR0BMfLc+oX55FJ4obQQ3QrsH4gXnWukg6AGwRGU8TvdXnQfeLjfOV4Gx9+eycy5K5oApUKi+IwqxPecgn2TBCPyjsNx77Mu+dYOe48v8VvWPhKFBymhINv33QBs9SNDgaLyyRpEIv26+2mRNiZBNmpFFqp6Qv6pPu9uZpUd7rN47VIWOQgZ8FJ7Bnp0Glrm5pmc0JRhttqHIBzxDpFHOpr4v7seQlW2xjbBqFzuD+39+bxLshsHwMz5JGCtizN6E6F0gZ00YM+0qHVE5N25aO46Bxx+Xh211yz0rzCjpTnyXrSeu4ug7OwP2yQUnLg29N4+ieu4D+KUB5xjWYqERZBf9ttaafk7y9jmm+PHWziCBoVS9SGUtawJiPgFK+4IfvLVmEPMSmbJXIIixj2zqHfJe4+9dnIlg==

On Mon,  9 Nov 2026 11:26:47 +0100
Giulio Benetti <giulio.benetti@benettiengineering.com> wrote:

OK, I do have more comments and it will require a v5.

> With commit:
> https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git/commit/?id=6089fb325cf737eeb2c4d236c94697112ca860da

For commits, the format is SHA# ("commit title"). Not the link. For the
above, I would say:

    The enum BTF_KIND_ENUM64 was first introduced by the Linux kernel commit
    6089fb325cf7 ("bpf: Add btf enum64 support").


> enum BTF_KIND_ENUM64 has been firstly introduced and this is the latest
> BTF_KIND_* enumaration to be added to libtraceevent. So let's check
> in runtime, both in Makefile and meson, if BTF_KIND_ENUM64 does exist

Doing this via the Makefile and meson isn't runtime. That's build time.
Runtime means when the application using libtraceveent detects it.

> as well as struct btf_enum64 members name_off, val_lo32, val_hi32 to
> make sure the entire enum64 facility is defined and guard for NO_BTF
> selectively in trace-btf.c.
> If it's not there let's disable btf support.
> 
> Signed-off-by: Steven Rostedt (Google) <rostedt@goodmis.org>
> Co-authored-by: Giulio Benetti <giulio.benetti@benettiengineering.com>
> Signed-off-by: Giulio Benetti <giulio.benetti@benettiengineering.com>
> ---
> V1->V2:
> * fixed meson check and all bft C source
> V2->V3:
> * check struct parameters other than only BTF_KIND_ENUM64
> V3->V4:
> * add "libtraceevent:" prefix to subject
> * move #include <linux/btf.h> into the #else branch of #ifdef NO_BTF
> * drop leftover debug code (tee /tmp/t.c and early return -1 in btf_type_size())
> ---
>  Makefile        | 30 +++++++++++++++++++++++-------
>  src/meson.build | 14 ++++++++++++++
>  src/trace-btf.c |  8 ++++++--
>  3 files changed, 43 insertions(+), 9 deletions(-)
> 
> diff --git a/Makefile b/Makefile
> index 8a7a1dd..b7d9b25 100644
> --- a/Makefile
> +++ b/Makefile
> @@ -27,6 +27,13 @@ $(call allow-override,PKG_CONFIG,pkg-config)
>  $(call allow-override,LD_SO_CONF_PATH,/etc/ld.so.conf.d/)
>  $(call allow-override,LDCONFIG,ldconfig)
>  
> +# Set compile option CFLAGS
> +ifdef EXTRA_CFLAGS
> +  CFLAGS ?= $(EXTRA_CFLAGS)
> +else
> +  CFLAGS ?= -g -Wall
> +endif
> +
>  EXT = -std=gnu99
>  INSTALL = install
>  
> @@ -37,6 +44,22 @@ INSTALL = install
>  DESTDIR ?=
>  DESTDIR_SQ = '$(subst ','\'',$(DESTDIR))'
>  
> +test-build = $(if $(shell sh -c 'echo "$(1)" | \
> +	$(CC) -o /dev/null -x c - > /dev/null 2>&1 && echo y'), $2)
> +
> +define BTF_LATEST_SOURCE
> +#include <linux/btf.h>
> +int main(void) { struct btf_enum64 e = {}; \
> +		 return e.name_off + e.val_lo32 + e.val_hi32 + \
> +			BTF_KIND_ENUM64; }
> +endef
> +
> +BTF_OK := $(call test-build,$(BTF_LATEST_SOURCE),y)
> +
> +ifneq ($(strip $(BTF_OK)), y)
> +CFLAGS += -DNO_BTF
> +endif

Now BTF shouldn't fail if ENUM64 isn't defined. It should only fail if BTF
is not found.

We should have a different macro for when ENUM64 not defined.

 NO_BTF_ENUM64

and have the source files have #ifdef around code that uses that, to make
it still build with BTF but just not support ENUM64.

-- Steve

> +
>  LP64 := $(shell echo __LP64__ | ${CC} ${CFLAGS} -E -x c - | tail -n 1)
>  ifeq ($(LP64), 1)
>    libdir_relative_temp = lib64
> @@ -123,13 +146,6 @@ INCLUDES = -I. -I $(srctree)/include -I $(EP_HEADERS_DIR) $(CONFIG_INCLUDES)
>  
>  export LIBTRACEEVENT_STATIC LIBTRACEEVENT_SHARED EP_HEADERS_DIR
>  
> -# Set compile option CFLAGS
> -ifdef EXTRA_CFLAGS
> -  CFLAGS := $(EXTRA_CFLAGS)
> -else
> -  CFLAGS := -g -Wall
> -endif
> -
>  LIBS ?= -ldl
>  export LIBS
>  
