/// The users a ringing call started from [input] rings: the comma-separated
/// ids in it, without blanks, duplicates or the caller's own id.
///
/// The backend never rings the caller, so their own id rings nobody. A call
/// made from it alone would show the caller an outgoing ring that nobody
/// receives, until it timed out; an empty list says there is nobody to ring
/// instead.
List<String> ringMemberIds(String input, {required String currentUserId}) {
  return {
    for (final id in input.split(','))
      if (id.trim() case final trimmed
          when trimmed.isNotEmpty && trimmed != currentUserId)
        trimmed,
  }.toList();
}
