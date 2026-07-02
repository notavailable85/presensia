class ApiResponse<T> {
  final String message;
  final T? data;
  final Map<String, dynamic>? errors;

  ApiResponse({
    required this.message,
    this.data,
    this.errors,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json)? fromJsonT,
  ) {
    return ApiResponse(
      message: json['message'] ?? '',
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : null,
      errors: json['errors'] != null ? Map<String, dynamic>.from(json['errors']) : null,
    );
  }

  Map<String, dynamic> toJson(Object? Function(T value)? toJsonT) {
    return {
      'message': message,
      if (data != null && toJsonT != null) 'data': toJsonT(data as T),
      if (errors != null) 'errors': errors,
    };
  }
}
