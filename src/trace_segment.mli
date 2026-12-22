open! Core

(** A continuous, lossless, error-free segment of a trace corresponding to a single
    thread. *)
type t

(** [start_time] (default: [Timestamp.zero]) is when frames that we discover by returning
    into them are entered. *)
val create : ?start_time:Timestamp.t -> Ocaml_exception_info.t option -> t

(** Create a new trace segment that continues from the state of an existing segment,
    taking the existing segment's last callstack as the new segment's first callstack. *)
val create_continuing_from : t -> t

val add_event : t -> Event.Ok.Data.t -> Timestamp.t -> unit

(** Whether [event] is Go's scheduler switching to a goroutine that has nothing in common
    with the current callstack. Rather than passing such an event to [add_event], callers
    should [return_to_root] and pass it to an independent trace segment. *)
val is_switch_to_unseen_goroutine : t -> Event.Ok.Data.t -> bool

(** Return from every frame in the current callstack. *)
val return_to_root : t -> Timestamp.t -> unit

val write_trace
  :  t
  -> (module Trace_writer_intf.S_trace with type thread = 'thread)
  -> 'thread
  -> unit
