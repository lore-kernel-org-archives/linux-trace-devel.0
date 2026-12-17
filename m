Authentication-Results: smtp.subspace.kernel.org; arc=none smtp.remote-ip=170.10.133.124
ARC-Seal: i=1; d=subspace.kernel.org; s=arc20261015; a=rsa-sha256; cv=none;
	t=1797528124;
	b=4OiwcqfwiqAerX1ptcCZFGVP5oi0HsX3+jMqum8ZAUgmZQ6vln/dlal7WdcyvqhK0wNB
	 zQLHZ+EKLJzK3seCqliANL3+IlbWkMTu8BFsC7wdxhVsnl9qUdzpeJpYn5ddchSJClH39
	 HDJm4kWQm1xpEweNUOmqgTRDTL6gGPI95+7LZ78QBh01ckVGRSQQcmknoN1QEzoDziEoz
	 4sqFyyt/HTfLLsGwWfQ9RNOsQfp/Ks/VUGQpE4wOc8c2lFnDRCZzgw61V83AcAX0Cj0IN
	 BcfGa3jAp0iRwbt+HsS/l/e6zwo+xu4PXIqfAqoV1Bmc/FmKbRCz3lBlgCBqVR6enEQ==
ARC-Message-Signature: i=1; d=subspace.kernel.org; s=arc20261015;
	a=rsa-sha256; c=relaxed/relaxed; t=1797528124;
	h=DMARC-Filter:DKIM-Signature:Received:X-MC-Unique:
	 X-Mimecast-MFC-AGG-ID:Received:Received:From:To:Cc:Subject:Date:
	 Message-ID:MIME-Version:Content-Transfer-Encoding:X-Scanned-By;
	bh=s+fNuNh8w5IGse8rtknZdLh1fqAQWIgpXz16sBmiGWU=;
	b=5o59vJn6ekCGZKxr572bp+nGMFaiMaOWI5qVs6s/5OaNf1uknvrMB0+T1o5J9YdG/OSP
	 aznAgZQo+Inh2Tm/w3SgSW6ProKk1Y0SOjfEtJt3rBUvxOzWAz9hlHMzJGXQbNUk1dUbk
	 JyE5DKn5mNvdaJCwBfifbk6w+zIFXlLD/g/wgaKBi8gDudfy94qGaA5JxAt9iC1QHZz2l
	 MMPNC+Id9pn8hZUJd+mkU/dfbdFkWwqqY/C/E5aqsXPSLQYCsMaC9AFpAsHmafN/AuL1H
	 qSx5bXJiYPKkWttNeyrNJwmulWH2Jm14Nqd3JuiC9Vl3d7hecPi+P1hj60nR0CsAjlw==
ARC-Authentication-Results: i=1; smtp.subspace.kernel.org; 
	dmarc=pass header.from=redhat.com;
	spf=pass smtp.mailfrom=redhat.com;
	dkim=pass header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=GBrrnxdQ;
	arc=none smtp.remote-ip=170.10.133.124
Received: from us-smtp-delivery-124.mimecast.com (us-smtp-delivery-124.mimecast.com [170.10.133.124])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature ECDSA (prime256v1) server-digest SHA256)
	(No client certificate requested)
	by smtp.subspace.kernel.org (Postfix) with ESMTPS id E7E75606A33D
	for <linux-trace-devel@vger.kernel.org>; Thu, 17 Dec 2026 17:22:03 +0000 (UTC)
DMARC-Filter: OpenDMARC Filter v1.4.2 smtp.subspace.kernel.org E7E75606A33D
Authentication-Results: smtp.subspace.kernel.org; dmarc=pass (p=quarantine dis=none) header.from=redhat.com
Authentication-Results: smtp.subspace.kernel.org; spf=pass smtp.mailfrom=redhat.com
Authentication-Results: smtp.subspace.kernel.org;
	dkim=pass (1024-bit key) header.d=redhat.com header.i=@redhat.com header.a=rsa-sha256 header.s=mimecast20190719 header.b=GBrrnxdQ
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=redhat.com;
	s=mimecast20190719; t=1797528122;
	h=from:from:reply-to:subject:subject:date:date:message-id:message-id:
	 to:to:cc:cc:mime-version:mime-version:
	 content-transfer-encoding:content-transfer-encoding;
	bh=s+fNuNh8w5IGse8rtknZdLh1fqAQWIgpXz16sBmiGWU=;
	b=GBrrnxdQO2JCsTo6pSdignTioXw4fo5hDDHgu7JzLj988poZp8kut5JkY3Fif3+OIc4pkr
	V9Qijt56DzuHSlR+N9KcIk3NrLJ+lMEhltlZkfCudYV3DsVo40YIYmurHtzjS8Xy6DSPf5
	ADdLSQFCKNVo/ZtPaEo4AnUE6+Xl0lU=
Received: from mx-prod-mc-06.mail-002.prod.us-west-2.aws.redhat.com
 (ec2-35-165-154-97.us-west-2.compute.amazonaws.com [35.165.154.97]) by
 relay.mimecast.com with ESMTP with STARTTLS (version=TLSv1.3,
 cipher=TLS_AES_256_GCM_SHA384) id us-mta-642-a1WOwLqTO6a-uds5akjipQ-1; Thu,
 17 Dec 2026 17:21:58 +0000
X-MC-Unique: a1WOwLqTO6a-uds5akjipQ-1
X-Mimecast-MFC-AGG-ID: a1WOwLqTO6a-uds5akjipQ_1797528117
Received: from mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com [10.30.177.4])
	(using TLSv1.3 with cipher TLS_AES_256_GCM_SHA384 (256/256 bits)
	 key-exchange X25519 server-signature RSA-PSS (2048 bits) server-digest SHA256)
	(No client certificate requested)
	by mx-prod-mc-06.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTPS id 4EB601800552;
	Thu, 17 Dec 2026 17:21:57 +0000 (UTC)
Received: from jmarchan-thinkpadx1carbongen9.tpbc.csb (headnet03.pony-001.prod.rdu2.dc.redhat.com [10.4.224.30])
	by mx-prod-int-01.mail-002.prod.us-west-2.aws.redhat.com (Postfix) with ESMTP id 33B1130000E7;
	Thu, 17 Dec 2026 17:21:56 +0000 (UTC)
From: Jerome Marchand <jmarchan@redhat.com>
To: linux-trace-devel@vger.kernel.org
Cc: Steven Rostedt <rostedt@goodmis.org>,
	Jerome Marchand <jmarchan@redhat.com>
Subject: [PATCH 00/40] trace-cmd: libtracecmd: Fix misc vulnerablities
Date: Thu, 17 Dec 2026 18:21:14 +0100
Message-ID: <20261217172154.749973-1-jmarchan@redhat.com>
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

An AI assisted tool has found multiple vulnerabilities in trace-cmd
and libtracecmd. Most issues are typical C-style vulnerabities
(out-of-bound access, integer overflow, etc..) or the result of lack
of check.

Most of them are not very serious. The one affecting only trace-cmd
pose probably not real security risk since exploiting them would
typically require the user to willingly use trace-cmd on trace.dat
file of doubtful origin and then the only risk is to crash trace-cmd.

Issues affecting the libraries are more likely to cause a risk since
they could affect any application using them. The exploitation
scenario is a multi-users application (possibly accessible over the
network) where a user can feed it doctored data which could cause DoS
or access to unauthorised data. I don't know of such application, but
better be safe than sorry.

The series also includes some fixes for issues I encountered while
trying to reproduce the vulnerabilities or while reviewing the series
with the help of an AI agent.

Jerome Marchand (40):
  libtracecmd: Check that the kallsyms and printk sections size do not
    wrap around
  libtracecmd: Use an unsigned int to get the number of CPUs in
    trace_guest_load()
  libtracecmd: fix off by one mistake in read_string()
  trace-cmd listen: Make sure the option buffer is null terminated
  libtracecmd: Prevents out-of-bound access of filter->last_printed
  libtracecmd: Make sure map isn't NULL in tracecmd_get_cpu_map
  libtracecmd: Fix the memset size in tracecmd_map_vcpus
  libtracecmd: Limit funcgraph depth to prevent DoS
  trace-cmd: libtracecmd: Use size_t for size variables and arguments
  libtracecmd: Remove the unused size variable in
    tracecmd_write_cpu_data()
  trace-cmd record: Use const pointer in add_arg()
  libtracecmd compress: Don't ignore compress_block error
  libtracecmd: Check that the size of the CPUSTAT and PROCMAPS option is
    not zero
  libtracecmd: Prevent a data leak in ptp_clock_client()
  libtracecmd: Add size checks to handle_options
  libtracecmd: Print a proper error message when receiving a message
    fails
  trace-cmd record: Prevent a null pointer dereference in
    tracecmd_msg_handle()
  libtracecmd: Prevent buffer overflow in ntoh_ptp_results()
  libtracemd: Don't free a non-base address in get_trace_req_args()
  libtracecmd: Prevent signedness overflow in compression layer
  libtracecmd: Use unsigned int for the size arg of
    init_metadata_strings()
  libtracecmd: Prevent and out-of-bound access in read_copy_data()
  trace-cmd: libtracecmd: Define a formal limit for the number of CPUs
  trace-cmd profile: Prevent out-of-bound access in match_task
  trace-cmd record: Prevent out-of-bound read in
    disable_func_stack_trace_instance
  libtracecmd: tracecmd_create_event_hook
  libtracecmd: Rejects chunk size that are not multiple of page size
  libtracecmd: Prevent misalign write access in make_trace_req_protos()
  libtracecmd: Prevent misaligned read memory access in the message code
  trace-cmd dump: Fix time shift option size check
  libtracecmd: Don't set errno to a negative value
  trace-cmd agent: Prevent null pointer dereference in agent_handle()
  libtracecmd: Check that nr_args isn't zero in get_trace_req_args()
  trace-cmd: libtracemd: Use off_t for do_lseek()
  trace-cmd record: Fix cpu mask -1
  libtracecmd: Check that cmd_size <= MSG_MAX_DATA_LEN
  libtracecmd: Check that the provide page size value is sane
  trace-cmd dump: Prevent out-of-bound write in
    dump_option_int()/_xlong()
  libtracecmd: Don't ignore failures in msg_recv_trace_req_proxy()
  trace-cmd record: Fix use-after-free of instance->msg_handle

 .../include/private/trace-cmd-private.h       |  56 +++++-
 lib/trace-cmd/trace-compress-zlib.c           |  21 ++-
 lib/trace-cmd/trace-compress-zstd.c           |   5 +-
 lib/trace-cmd/trace-compress.c                |  21 ++-
 lib/trace-cmd/trace-filter.c                  |   5 +-
 lib/trace-cmd/trace-ftrace.c                  |  13 ++
 lib/trace-cmd/trace-input.c                   | 163 +++++++++++++-----
 lib/trace-cmd/trace-maps.c                    |   4 +-
 lib/trace-cmd/trace-msg.c                     |  58 ++++---
 lib/trace-cmd/trace-output.c                  |   4 +-
 lib/trace-cmd/trace-recorder.c                |   2 +-
 lib/trace-cmd/trace-timesync-ptp.c            |   8 +-
 tracecmd/include/trace-local.h                |   2 +
 tracecmd/trace-agent.c                        |   3 +-
 tracecmd/trace-dump.c                         | 110 +++++++-----
 tracecmd/trace-listen.c                       |   1 +
 tracecmd/trace-profile.c                      |   6 +-
 tracecmd/trace-read.c                         |   4 +-
 tracecmd/trace-record.c                       |  35 ++--
 19 files changed, 368 insertions(+), 153 deletions(-)

-- 
2.56.1

