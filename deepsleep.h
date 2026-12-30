#ifndef DEEPSLEEP_H
#define DEEPSLEEP_H

extern void deepsleep(unsigned int);

/* Waits until either of the two given file descriptors is ready for
   reading, or until a signal is delivered.  The caller writes to the
   pipe behind fd2 from its signal handlers, so the wait wakes even on
   systems which restart poll or select after a signal handler runs.
   Returns a bitmask: 1 if fd is ready (including for end of input or
   error), 2 if fd2 is ready. */
extern int deepsleep_wait(int fd,int fd2);

#endif
