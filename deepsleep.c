#include "iopause.h"
#include "deepsleep.h"

extern void deepsleep(unsigned int s)
{
  struct taia now;
  struct taia deadline;
  iopause_fd x;

  taia_now(&now);
  taia_uint(&deadline,s);
  taia_add(&deadline,&now,&deadline);

  for (;;) {
    taia_now(&now);
    if (taia_less(&deadline,&now)) return;
    iopause(&x,0,&deadline,&now);
  }
}

/* Some kernels report a pipe with no writers as POLLHUP only, without
   POLLIN, so treat HUP/ERR/NVAL as readable and let the caller's read
   return the real status (data, end of input, or error). */
#ifdef IOPAUSE_POLL
#define IOPAUSE_EOF (POLLHUP | POLLERR | POLLNVAL)
#else
#define IOPAUSE_EOF 0
#endif

extern int deepsleep_wait(int fd,int fd2)
{
  iopause_fd x[2];
  struct taia deadline;
  struct taia stamp;
  int mask = 0;

  x[0].fd = fd;
  x[0].events = IOPAUSE_READ;
  x[1].fd = fd2;
  x[1].events = IOPAUSE_READ;
  taia_now(&stamp);
  taia_uint(&deadline,3600);
  taia_add(&deadline,&stamp,&deadline);
  iopause(x,2,&deadline,&stamp);

  if (x[0].revents & (IOPAUSE_READ | IOPAUSE_EOF)) mask |= 1;
  if (x[1].revents & (IOPAUSE_READ | IOPAUSE_EOF)) mask |= 2;
  return mask;
}
