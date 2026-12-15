//! Shared helpers for Limine request/response access.

/// Volatile-load the `response` pointer from a Limine request.
///
/// Pass a `*const volatile Request` (or compatible pointer). The returned
/// response pointer is `*const volatile` so subsequent field reads are not
/// assumed immutable by the compiler.
pub fn response(req: anytype) ResponsePtr(@TypeOf(req)) {
    const Ptr = @TypeOf(req);
    const ptr_info = @typeInfo(Ptr);
    if (ptr_info != .pointer) @compileError("expected a pointer to a Limine request");

    const Request = ptr_info.pointer.child;
    const volatile_req: *const volatile Request = @ptrCast(req);
    const loaded = volatile_req.response;
    if (loaded) |ptr| return @ptrCast(ptr);
    return null;
}

fn ResponsePtr(comptime ReqPtr: type) type {
    const Request = @typeInfo(ReqPtr).pointer.child;
    const optional_ptr = @FieldType(Request, "response");
    const raw_ptr = @typeInfo(optional_ptr).optional.child;
    const Response = @typeInfo(raw_ptr).pointer.child;
    return ?*const volatile Response;
}

/// Form a slice from a Limine count + many-pointer pair.
pub fn slice(comptime T: type, pointer: [*]T, count: u64) []T {
    return pointer[0..count];
}
