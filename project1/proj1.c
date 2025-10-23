#include "types.h"
#include "stat.h"
#include "user.h"

int
main(int argc, char *argv[])
{
  int i;

  for(i = 1; i < argc; i++)
    printf(1, "%s%s","CPS3250 proj1 printing in user space: ", argv[i], i+1 < argc ? " " : "\n");
  exit();
}