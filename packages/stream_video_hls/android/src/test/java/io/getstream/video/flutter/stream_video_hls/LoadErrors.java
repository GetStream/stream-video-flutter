package io.getstream.video.flutter.stream_video_hls;

import androidx.media3.common.C;
import androidx.media3.common.util.UnstableApi;
import androidx.media3.datasource.HttpDataSource;
import androidx.media3.exoplayer.source.LoadEventInfo;
import androidx.media3.exoplayer.source.MediaLoadData;
import androidx.media3.exoplayer.upstream.LoadErrorHandlingPolicy;
import java.io.IOException;
import java.util.Collections;

/**
 * Load errors for the policy tests, of a segment or a playlist load. The policy reads only the
 * exception and the error count, so the load details are left empty, which only Java allows:
 * their types are non-null.
 */
@UnstableApi
final class LoadErrors {

  private LoadErrors() {}

  static LoadErrorHandlingPolicy.LoadErrorInfo loadError(
      IOException exception, int errorCount, int dataType) {
    return new LoadErrorHandlingPolicy.LoadErrorInfo(
        new LoadEventInfo(0, null, null, Collections.emptyMap(), 0, 0, 0),
        new MediaLoadData(dataType),
        exception,
        errorCount);
  }

  static HttpDataSource.InvalidResponseCodeException httpError(int responseCode) {
    return new HttpDataSource.InvalidResponseCodeException(
        responseCode, null, null, Collections.emptyMap(), null, new byte[0]);
  }
}
