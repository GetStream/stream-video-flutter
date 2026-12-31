package io.getstream.webrtc.flutter;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertSame;
import static org.junit.Assert.assertTrue;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicReference;

import org.junit.After;
import org.junit.Test;

public class RendererDisposerTest {

    private final ExecutorService main = Executors.newSingleThreadExecutor();
    private final ExecutorService background = Executors.newSingleThreadExecutor();

    @After
    public void tearDown() {
        main.shutdownNow();
        background.shutdownNow();
    }

    @Test
    public void mainThreadCanReturnTheBufferTheRendererWaitsFor() throws Exception {
        final CountDownLatch bufferReturned = new CountDownLatch(1);
        final CountDownLatch producerReleased = new CountDownLatch(1);
        final RendererDisposer disposer = new RendererDisposer(background, main);

        main.execute(() -> {
            // Queued behind the dispose call, like the ImageReader's listener.
            main.execute(bufferReturned::countDown);
            disposer.dispose(() -> awaitUnchecked(bufferReturned), producerReleased::countDown);
        });

        assertTrue(producerReleased.await(5, TimeUnit.SECONDS));
    }

    @Test
    public void releasesTheProducerOnTheMainThreadAfterTheRenderer() throws Exception {
        final Thread mainThread = main.submit(Thread::currentThread).get();
        final AtomicReference<Thread> producerThread = new AtomicReference<>();
        final List<String> order = Collections.synchronizedList(new ArrayList<>());
        final CountDownLatch done = new CountDownLatch(1);

        new RendererDisposer(background, main).dispose(
                () -> order.add("renderer"),
                () -> {
                    order.add("producer");
                    producerThread.set(Thread.currentThread());
                    done.countDown();
                });

        assertTrue(done.await(5, TimeUnit.SECONDS));
        assertEquals(Arrays.asList("renderer", "producer"), order);
        assertSame(mainThread, producerThread.get());
    }

    @Test
    public void releasesTheProducerWhenTheRendererFails() {
        final List<String> order = new ArrayList<>();
        final RendererDisposer disposer = new RendererDisposer(Runnable::run, Runnable::run);

        try {
            disposer.dispose(
                    () -> {
                        throw new IllegalStateException("release failed");
                    },
                    () -> order.add("producer"));
        } catch (IllegalStateException expected) {
            // Rethrown to the background executor.
        }

        assertEquals(Collections.singletonList("producer"), order);
    }

    private static void awaitUnchecked(CountDownLatch latch) {
        try {
            latch.await();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}
