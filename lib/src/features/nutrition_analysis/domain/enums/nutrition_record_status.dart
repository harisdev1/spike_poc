enum NutritionRecordStatus { pending, processing, completed, failed }

NutritionRecordStatus nutritionStatusFromString(String raw) {
  switch (raw.toLowerCase()) {
    case 'pending':
      return NutritionRecordStatus.pending;
    case 'processing':
      return NutritionRecordStatus.processing;
    case 'completed':
      return NutritionRecordStatus.completed;
    case 'failed':
      return NutritionRecordStatus.failed;
    default:
      return NutritionRecordStatus.pending;
  }
}

