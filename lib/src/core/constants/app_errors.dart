class AppErrors {
  const AppErrors._();

  static const imageRequired =
      'Please upload an image or provide an image URL before submitting.';
  static const imageTooLarge =
      'Image exceeds the 10MB limit. Please compress it and try again.';
  static const imagePickFailed = 'Failed to pick image. Please try again.';
  static const unableToSubmit = 'Unable to submit request.';
  static const recordsLoadFailed =
      'We were unable to load your nutrition records.';
}

