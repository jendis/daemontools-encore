#ifndef DEEPSLEEP_H
#define DEEPSLEEP_H

extern void deepsleep(unsigned int);

/* Waits until either of the two given file descriptors is ready for
   reading, or until a signal is delivered (poll and select are never
   restarted after a signal handler runs, even one installed with
   SA_RESTART).  Returns a bitmask: 1 if fd is ready (including for
   end of input or error), 2 if fd2 is ready. */
extern int deepsleep_wait(int fd,int fd2);

#endif
