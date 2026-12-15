//! Shared helpers for Limine request/response access.

/// Volatile-load the `response` pointer from a Limine request.
///
/// Pass a `*const volatile Request` (or compatible pointer). Only the load of the
/// request's `response` field is volatile — the bootloader writes that pointer before
/// handoff. The returned response is a normal `*const` pointer; response memory is
/// stable afterwards and should not force volatile access on every field read.
pub fn response(request: anytype) ResponsePtr(@TypeOf(request)) {
    const Ptr = @TypeOf(request);
    const ptr_info = @typeInfo(Ptr);
    if (ptr_info != .pointer) @compileError("expected a pointer to a Limine request");

    const Request = ptr_info.pointer.child;
    const volatile_req: *const volatile Request = @ptrCast(request);
    return volatile_req.response;
}

fn ResponsePtr(comptime ReqPtr: type) type {
    const Request = @typeInfo(ReqPtr).pointer.child;
    const optional_ptr = @FieldType(Request, "response");
    const raw_ptr = @typeInfo(optional_ptr).optional.child;
    const Response = @typeInfo(raw_ptr).pointer.child;
    return ?*const Response;
}

/// Form a slice from a Limine count + many-pointer pair.
pub fn slice(comptime T: type, pointer: [*]T, count: u64) []T {
    return pointer[0..count];
}
