@load base/frameworks/notice
@load base/frameworks/sumstats

module SOCScan;

export {
    redef enum Notice::Type += { Port_Scan_Detected };
    const scan_threshold = 20.0 &redef;
    const scan_window = 10sec &redef;
}

event zeek_init()
    {
    local r1 = SumStats::Reducer($stream="socscan.attempt",
                                 $apply=set(SumStats::UNIQUE));

    SumStats::create([$name="socscan.detect",
                      $epoch=scan_window,
                      $reducers=set(r1),
                      $threshold_val(key: SumStats::Key, result: SumStats::Result) =
                          { return result["socscan.attempt"]$unique + 0.0; },
                      $threshold=scan_threshold,
                      $threshold_crossed(key: SumStats::Key, result: SumStats::Result) =
                          {
                          NOTICE([$note=Port_Scan_Detected,
                                  $src=key$host,
                                  $msg=fmt("%s a contacte %d ports distincts en %s",
                                           key$host, result["socscan.attempt"]$unique, scan_window),
                                  $identifier=cat(key$host)]);
                          }]);
    }

event connection_attempt(c: connection)
    {
    SumStats::observe("socscan.attempt",
                      SumStats::Key($host=c$id$orig_h),
                      SumStats::Observation($str=cat(c$id$resp_p)));
    }

event connection_rejected(c: connection)
    {
    SumStats::observe("socscan.attempt",
                      SumStats::Key($host=c$id$orig_h),
                      SumStats::Observation($str=cat(c$id$resp_p)));
    }
