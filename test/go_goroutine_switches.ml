open! Core
open! Async

(* [go_goroutine_switches.perf] is hand-written (modelled on [simple_gogo.perf]) to exercise
   two goroutine switches back-to-back:

   1. Goroutine A (in [main.main]) yields via [runtime.Gosched]. The scheduler starts
      goroutine B ([main.worker]) for the first time, so [gogo] jumps to the entry of a
      function that is nowhere on the current callstack.
   2. Goroutine B blocks receiving on a channel. The scheduler resumes A, so [gogo] jumps
      back into the middle of [runtime.Gosched], just after its call to [runtime.mcall].

   Neither switch should leave the scheduler's frames open underneath the goroutine being
   switched to. *)

let%expect_test "back-to-back goroutine switches (Trace_writer)" =
  let%map () = Perf_script.run ~trace_scope:Userspace "go_goroutine_switches.perf" in
  [%expect
    {|
    3109264/3109264 3363099.849998000:                            1   branches:uH:   tr strt                0 [unknown] (foo.so) =>           47e10a main.main+0x4a (foo.so)
    3109264/3109264 3363099.849998025:                            1   branches:uH:   call              47e110 main.main+0x50 (foo.so) =>           4359a0 runtime.Gosched+0x0 (foo.so)
    3109264/3109264 3363099.849998050:                            1   branches:uH:   call              4359b4 runtime.Gosched+0x14 (foo.so) =>           455260 runtime.mcall+0x0 (foo.so)
    ->     25ns BEGIN runtime.Gosched
    3109264/3109264 3363099.849998075:                            1   branches:uH:   call              4552a0 runtime.mcall+0x40 (foo.so) =>           4366c0 runtime.gosched_m+0x0 (foo.so)
    ->     50ns BEGIN runtime.mcall
    3109264/3109264 3363099.849998100:                            1   branches:uH:   call              4366d4 runtime.gosched_m+0x14 (foo.so) =>           436540 runtime.goschedImpl+0x0 (foo.so)
    ->     75ns BEGIN runtime.gosched_m
    3109264/3109264 3363099.849998125:                            1   branches:uH:   call              436610 runtime.goschedImpl+0xd0 (foo.so) =>           436820 runtime.schedule+0x0 (foo.so)
    ->    100ns BEGIN runtime.goschedImpl
    3109264/3109264 3363099.849998150:                            1   branches:uH:   call              436872 runtime.schedule+0x52 (foo.so) =>           435140 runtime.execute+0x0 (foo.so)
    ->    125ns BEGIN runtime.schedule
    3109264/3109264 3363099.849998175:                            1   branches:uH:   call              435269 runtime.execute+0x129 (foo.so) =>           455240 runtime.gogo.abi0+0x0 (foo.so)
    ->    150ns BEGIN runtime.execute
    3109264/3109264 3363099.849998200:                            1   branches:uH:   jmp               45524c runtime.gogo.abi0+0xc (foo.so) =>           454460 gogo+0x0 (foo.so)
    ->    175ns BEGIN runtime.gogo.abi0
    3109264/3109264 3363099.849998225:                            1   branches:uH:   jmp               45449e gogo+0x3e (foo.so) =>           47e200 main.worker+0x0 (foo.so)
    ->    200ns END   runtime.gogo.abi0
    ->    200ns BEGIN gogo
    ->      0ns BEGIN main.main
    ->    225ns END   gogo
    ->    225ns END   runtime.execute
    ->    225ns END   runtime.schedule
    ->    225ns END   runtime.goschedImpl
    ->    225ns END   runtime.gosched_m
    ->    225ns END   runtime.mcall
    ->    225ns END   runtime.Gosched
    ->    225ns END   main.main
    3109264/3109264 3363099.849998250:                            1   branches:uH:   call              47e21c main.worker+0x1c (foo.so) =>           404840 runtime.chanrecv1+0x0 (foo.so)
    3109264/3109264 3363099.849998275:                            1   branches:uH:   call              404853 runtime.chanrecv1+0x13 (foo.so) =>           404880 runtime.chanrecv+0x0 (foo.so)
    ->    250ns BEGIN runtime.chanrecv1
    3109264/3109264 3363099.849998300:                            1   branches:uH:   call              404de7 runtime.chanrecv+0x567 (foo.so) =>           4307e0 runtime.gopark+0x0 (foo.so)
    ->    275ns BEGIN runtime.chanrecv
    3109264/3109264 3363099.849998325:                            1   branches:uH:   call              4308b1 runtime.gopark+0xd1 (foo.so) =>           455260 runtime.mcall+0x0 (foo.so)
    ->    300ns BEGIN runtime.gopark
    3109264/3109264 3363099.849998350:                            1   branches:uH:   call              4552a0 runtime.mcall+0x40 (foo.so) =>           436e60 runtime.park_m+0x0 (foo.so)
    ->    325ns BEGIN runtime.mcall
    3109264/3109264 3363099.849998375:                            1   branches:uH:   call              436fa8 runtime.park_m+0x148 (foo.so) =>           436820 runtime.schedule+0x0 (foo.so)
    ->    350ns BEGIN runtime.park_m
    3109264/3109264 3363099.849998400:                            1   branches:uH:   call              436872 runtime.schedule+0x52 (foo.so) =>           435140 runtime.execute+0x0 (foo.so)
    ->    375ns BEGIN runtime.schedule
    3109264/3109264 3363099.849998425:                            1   branches:uH:   call              435269 runtime.execute+0x129 (foo.so) =>           455240 runtime.gogo.abi0+0x0 (foo.so)
    ->    400ns BEGIN runtime.execute
    3109264/3109264 3363099.849998450:                            1   branches:uH:   jmp               45524c runtime.gogo.abi0+0xc (foo.so) =>           454460 gogo+0x0 (foo.so)
    ->    425ns BEGIN runtime.gogo.abi0
    3109264/3109264 3363099.849998475:                            1   branches:uH:   jmp               45449e gogo+0x3e (foo.so) =>           4359b9 runtime.Gosched+0x19 (foo.so)
    ->    450ns END   runtime.gogo.abi0
    ->    450ns BEGIN gogo
    ->    225ns BEGIN main.worker [inferred start time]
    ->    475ns END   gogo
    ->    475ns END   runtime.execute
    ->    475ns END   runtime.schedule
    ->    475ns END   runtime.park_m
    ->    475ns END   runtime.mcall
    ->    475ns END   runtime.gopark
    ->    475ns END   runtime.chanrecv
    ->    475ns END   runtime.chanrecv1
    ->    475ns END   main.worker
    3109264/3109264 3363099.849998500:                            1   branches:uH:   return            4359c0 runtime.Gosched+0x20 (foo.so) =>           47e115 main.main+0x55 (foo.so)
    3109264/3109264 3363099.849998525:                            1   branches:uH:   call              47e120 main.main+0x60 (foo.so) =>           47e300 main.done+0x0 (foo.so)
    ->    500ns END   runtime.Gosched
    3109264/3109264 3363099.849998550:                            1   branches:uH:   return            47e310 main.done+0x10 (foo.so) =>           47e125 main.main+0x65 (foo.so)
    ->    525ns BEGIN main.done
    INPUT TRACE STREAM ENDED, any lines printed below this were deferred
    ->    475ns BEGIN main.main [inferred start time]
    ->    475ns BEGIN runtime.Gosched [inferred start time]
    ->    550ns END   main.done
    ->    550ns END   main.main |}]
;;

let%expect_test "back-to-back goroutine switches (New_trace_writer)" =
  let%map () =
    Perf_script.run
      ~trace_writer:(module Magic_trace_lib.New_trace_writer)
      ~trace_scope:Userspace
      "go_goroutine_switches.perf"
  in
  [%expect
    {|
    3109264/3109264 3363099.849998000:                            1   branches:uH:   tr strt                0 [unknown] (foo.so) =>           47e10a main.main+0x4a (foo.so)
    3109264/3109264 3363099.849998025:                            1   branches:uH:   call              47e110 main.main+0x50 (foo.so) =>           4359a0 runtime.Gosched+0x0 (foo.so)
    3109264/3109264 3363099.849998050:                            1   branches:uH:   call              4359b4 runtime.Gosched+0x14 (foo.so) =>           455260 runtime.mcall+0x0 (foo.so)
    3109264/3109264 3363099.849998075:                            1   branches:uH:   call              4552a0 runtime.mcall+0x40 (foo.so) =>           4366c0 runtime.gosched_m+0x0 (foo.so)
    3109264/3109264 3363099.849998100:                            1   branches:uH:   call              4366d4 runtime.gosched_m+0x14 (foo.so) =>           436540 runtime.goschedImpl+0x0 (foo.so)
    3109264/3109264 3363099.849998125:                            1   branches:uH:   call              436610 runtime.goschedImpl+0xd0 (foo.so) =>           436820 runtime.schedule+0x0 (foo.so)
    3109264/3109264 3363099.849998150:                            1   branches:uH:   call              436872 runtime.schedule+0x52 (foo.so) =>           435140 runtime.execute+0x0 (foo.so)
    3109264/3109264 3363099.849998175:                            1   branches:uH:   call              435269 runtime.execute+0x129 (foo.so) =>           455240 runtime.gogo.abi0+0x0 (foo.so)
    3109264/3109264 3363099.849998200:                            1   branches:uH:   jmp               45524c runtime.gogo.abi0+0xc (foo.so) =>           454460 gogo+0x0 (foo.so)
    3109264/3109264 3363099.849998225:                            1   branches:uH:   jmp               45449e gogo+0x3e (foo.so) =>           47e200 main.worker+0x0 (foo.so)
    3109264/3109264 3363099.849998250:                            1   branches:uH:   call              47e21c main.worker+0x1c (foo.so) =>           404840 runtime.chanrecv1+0x0 (foo.so)
    3109264/3109264 3363099.849998275:                            1   branches:uH:   call              404853 runtime.chanrecv1+0x13 (foo.so) =>           404880 runtime.chanrecv+0x0 (foo.so)
    3109264/3109264 3363099.849998300:                            1   branches:uH:   call              404de7 runtime.chanrecv+0x567 (foo.so) =>           4307e0 runtime.gopark+0x0 (foo.so)
    3109264/3109264 3363099.849998325:                            1   branches:uH:   call              4308b1 runtime.gopark+0xd1 (foo.so) =>           455260 runtime.mcall+0x0 (foo.so)
    3109264/3109264 3363099.849998350:                            1   branches:uH:   call              4552a0 runtime.mcall+0x40 (foo.so) =>           436e60 runtime.park_m+0x0 (foo.so)
    3109264/3109264 3363099.849998375:                            1   branches:uH:   call              436fa8 runtime.park_m+0x148 (foo.so) =>           436820 runtime.schedule+0x0 (foo.so)
    3109264/3109264 3363099.849998400:                            1   branches:uH:   call              436872 runtime.schedule+0x52 (foo.so) =>           435140 runtime.execute+0x0 (foo.so)
    3109264/3109264 3363099.849998425:                            1   branches:uH:   call              435269 runtime.execute+0x129 (foo.so) =>           455240 runtime.gogo.abi0+0x0 (foo.so)
    3109264/3109264 3363099.849998450:                            1   branches:uH:   jmp               45524c runtime.gogo.abi0+0xc (foo.so) =>           454460 gogo+0x0 (foo.so)
    3109264/3109264 3363099.849998475:                            1   branches:uH:   jmp               45449e gogo+0x3e (foo.so) =>           4359b9 runtime.Gosched+0x19 (foo.so)
    3109264/3109264 3363099.849998500:                            1   branches:uH:   return            4359c0 runtime.Gosched+0x20 (foo.so) =>           47e115 main.main+0x55 (foo.so)
    3109264/3109264 3363099.849998525:                            1   branches:uH:   call              47e120 main.main+0x60 (foo.so) =>           47e300 main.done+0x0 (foo.so)
    3109264/3109264 3363099.849998550:                            1   branches:uH:   return            47e310 main.done+0x10 (foo.so) =>           47e125 main.main+0x65 (foo.so)
    INPUT TRACE STREAM ENDED, any lines printed below this were deferred
    ->      0ns BEGIN main.main
    ->     25ns BEGIN runtime.Gosched
    ->     50ns BEGIN runtime.mcall
    ->     75ns BEGIN runtime.gosched_m
    ->    100ns BEGIN runtime.goschedImpl
    ->    125ns BEGIN runtime.schedule
    ->    150ns BEGIN runtime.execute
    ->    175ns BEGIN runtime.gogo.abi0
    ->    200ns END   runtime.gogo.abi0
    ->    200ns BEGIN gogo
    ->    225ns END   gogo
    ->    225ns END   runtime.execute
    ->    225ns END   runtime.schedule
    ->    225ns END   runtime.goschedImpl
    ->    225ns END   runtime.gosched_m
    ->    225ns END   runtime.mcall
    ->    225ns END   runtime.Gosched
    ->    225ns END   main.main
    ->    225ns BEGIN main.worker
    ->    250ns BEGIN runtime.chanrecv1
    ->    275ns BEGIN runtime.chanrecv
    ->    300ns BEGIN runtime.gopark
    ->    325ns BEGIN runtime.mcall
    ->    350ns BEGIN runtime.park_m
    ->    375ns BEGIN runtime.schedule
    ->    400ns BEGIN runtime.execute
    ->    425ns BEGIN runtime.gogo.abi0
    ->    450ns END   runtime.gogo.abi0
    ->    450ns BEGIN gogo
    ->    475ns END   gogo
    ->    475ns END   runtime.execute
    ->    475ns END   runtime.schedule
    ->    475ns END   runtime.park_m
    ->    475ns END   runtime.mcall
    ->    475ns END   runtime.gopark
    ->    475ns END   runtime.chanrecv
    ->    475ns END   runtime.chanrecv1
    ->    475ns END   main.worker
    ->    475ns BEGIN main.main
    ->    475ns BEGIN runtime.Gosched
    ->    500ns END   runtime.Gosched
    ->    525ns BEGIN main.done
    ->    550ns END   main.done
    ->    550ns END   main.main |}]
;;
