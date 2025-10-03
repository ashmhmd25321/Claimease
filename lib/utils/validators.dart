class Validators {
  // Email validation
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  // Password validation
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }

    return null;
  }

  // Confirm password validation
  static String? confirmPassword(String? value, String? originalPassword) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != originalPassword) {
      return 'Passwords do not match';
    }

    return null;
  }

  // Name validation
  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }

    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }

    return null;
  }

  // Policy number validation
  static String? policyNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Policy number is required';
    }

    if (value.trim().length < 3) {
      return 'Policy number must be at least 3 characters';
    }

    return null;
  }

  // Description validation
  static String? description(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Description is required';
    }

    if (value.trim().length < 10) {
      return 'Description must be at least 10 characters';
    }

    if (value.trim().length > 1000) {
      return 'Description must be less than 1000 characters';
    }

    return null;
  }

  // Required field validation
  static String? required(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }

    return null;
  }

  // Phone number validation
  static String? phoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Phone is optional
    }

    final phoneRegex = RegExp(r'^\+?[\d\s\-\(\)]+$');
    if (!phoneRegex.hasMatch(value)) {
      return 'Please enter a valid phone number';
    }

    return null;
  }

  // URL validation
  static String? url(String? value) {
    if (value == null || value.isEmpty) {
      return null; // URL is optional
    }

    final urlRegex = RegExp(
        r'^https?:\/\/(www\.)?[-a-zA-Z0-9@:%._\+~#=]{1,256}\.[a-zA-Z0-9()]{1,6}\b([-a-zA-Z0-9()@:%_\+.~#?&//=]*)$');

    if (!urlRegex.hasMatch(value)) {
      return 'Please enter a valid URL';
    }

    return null;
  }

  // Number validation
  static String? number(String? value, {double? min, double? max}) {
    if (value == null || value.isEmpty) {
      return null; // Number is optional
    }

    final number = double.tryParse(value);
    if (number == null) {
      return 'Please enter a valid number';
    }

    if (min != null && number < min) {
      return 'Value must be at least $min';
    }

    if (max != null && number > max) {
      return 'Value must be at most $max';
    }

    return null;
  }

  // Date validation
  static String? date(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Date is optional
    }

    final date = DateTime.tryParse(value);
    if (date == null) {
      return 'Please enter a valid date';
    }

    if (date.isAfter(DateTime.now())) {
      return 'Date cannot be in the future';
    }

    return null;
  }

  // File size validation (for images)
  static String? fileSize(int? bytes, {int maxSizeMB = 5}) {
    if (bytes == null) {
      return null;
    }

    final sizeMB = bytes / (1024 * 1024);
    if (sizeMB > maxSizeMB) {
      return 'File size must be less than ${maxSizeMB}MB';
    }

    return null;
  }

  // Combined validation for multiple fields
  static Map<String, String?> validateFields(Map<String, String?> fields) {
    final Map<String, String?> errors = {};

    fields.forEach((field, value) {
      String? error;

      switch (field.toLowerCase()) {
        case 'email':
          error = email(value);
          break;
        case 'password':
          error = password(value);
          break;
        case 'name':
          error = name(value);
          break;
        case 'policy_number':
        case 'policynumber':
          error = policyNumber(value);
          break;
        case 'description':
          error = description(value);
          break;
        default:
          error = required(value, field);
      }

      if (error != null) {
        errors[field] = error;
      }
    });

    return errors;
  }
}

