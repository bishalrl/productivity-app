/// Returns true when [now] is at least [interval] after [lastAllowed].
bool shouldAllowThrottledAction({
  required DateTime? lastAllowed,
  required DateTime now,
  required Duration interval,
}) {
  if (lastAllowed == null) return true;
  return now.difference(lastAllowed) >= interval;
}
