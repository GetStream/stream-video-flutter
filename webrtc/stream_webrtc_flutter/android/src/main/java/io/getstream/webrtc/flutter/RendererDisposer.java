package io.getstream.webrtc.flutter;

import java.util.concurrent.Executor;

/**
 * Releases a video renderer without blocking the main thread.
 *
 * <p>Releasing the EGL renderer waits for its render thread, which may itself be waiting for a free
 * buffer. Flutter's {@code ImageReader} hands buffers back in a message on the main thread, so
 * waiting there deadlocks. Clearing the track first does not help: Dart's calls arrive as
 * asynchronous messages, which overtake that one while a layout pass is pending.
 *
 * <p>The wait runs on {@code background} instead, and the surface producer, which must be released
 * on the main thread, follows once the render thread is done with it.
 */
final class RendererDisposer {
    private final Executor background;
    private final Executor main;

    RendererDisposer(Executor background, Executor main) {
        this.background = background;
        this.main = main;
    }

    void dispose(Runnable releaseRenderer, Runnable releaseProducer) {
        background.execute(() -> {
            try {
                releaseRenderer.run();
            } finally {
                main.execute(releaseProducer);
            }
        });
    }
}
