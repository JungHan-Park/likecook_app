String formatCount(int count) {
  if (count >= 10000) {
    return '${(count / 10000).toStringAsFixed(1)}만';
  } else if (count >= 1000) {
    return '${(count / 1000).toStringAsFixed(1)}천';
  } else {
    return count.toString();
  }
}
