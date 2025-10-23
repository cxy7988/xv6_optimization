
_test2:     file format elf32-i386


Disassembly of section .text:

00000000 <loop>:
#include "user.h"
#include "fcntl.h"

void
loop()
{
   0:	f3 0f 1e fb          	endbr32 
   4:	55                   	push   %ebp
   5:	89 e5                	mov    %esp,%ebp
   7:	83 ec 10             	sub    $0x10,%esp
  int i;
  int j=0;
   a:	c7 45 f8 00 00 00 00 	movl   $0x0,-0x8(%ebp)
  for(i=0;i<1000000;i++)
  11:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  18:	eb 08                	jmp    22 <loop+0x22>
    j=j+1;
  1a:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
  for(i=0;i<1000000;i++)
  1e:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
  22:	81 7d fc 3f 42 0f 00 	cmpl   $0xf423f,-0x4(%ebp)
  29:	7e ef                	jle    1a <loop+0x1a>
}
  2b:	90                   	nop
  2c:	90                   	nop
  2d:	c9                   	leave  
  2e:	c3                   	ret    

0000002f <forktest>:

void
forktest(void)
{
  2f:	f3 0f 1e fb          	endbr32 
  33:	55                   	push   %ebp
  34:	89 e5                	mov    %esp,%ebp
  36:	81 ec 38 01 00 00    	sub    $0x138,%esp
  int pid1;
  int ret;
  int fds1[2];

  ret = set_running_threshold(2);
  3c:	83 ec 0c             	sub    $0xc,%esp
  3f:	6a 02                	push   $0x2
  41:	e8 e3 05 00 00       	call   629 <set_running_threshold>
  46:	83 c4 10             	add    $0x10,%esp
  49:	89 45 e8             	mov    %eax,-0x18(%ebp)
  if (ret < 0)
  4c:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
  50:	79 17                	jns    69 <forktest+0x3a>
  {
    printf(1, "cannot set running threshold\n");
  52:	83 ec 08             	sub    $0x8,%esp
  55:	68 e4 0a 00 00       	push   $0xae4
  5a:	6a 01                	push   $0x1
  5c:	e8 bc 06 00 00       	call   71d <printf>
  61:	83 c4 10             	add    $0x10,%esp
    exit();
  64:	e8 10 05 00 00       	call   579 <exit>
  }
  ret = set_waiting_threshold(1000000);
  69:	83 ec 0c             	sub    $0xc,%esp
  6c:	68 40 42 0f 00       	push   $0xf4240
  71:	e8 bb 05 00 00       	call   631 <set_waiting_threshold>
  76:	83 c4 10             	add    $0x10,%esp
  79:	89 45 e8             	mov    %eax,-0x18(%ebp)
    if (ret < 0)
  7c:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
  80:	79 17                	jns    99 <forktest+0x6a>
  {
    printf(1, "cannot set waiting threshold\n");
  82:	83 ec 08             	sub    $0x8,%esp
  85:	68 02 0b 00 00       	push   $0xb02
  8a:	6a 01                	push   $0x1
  8c:	e8 8c 06 00 00       	call   71d <printf>
  91:	83 c4 10             	add    $0x10,%esp
    exit();
  94:	e8 e0 04 00 00       	call   579 <exit>
  }

  ret = pipe(fds1);
  99:	83 ec 0c             	sub    $0xc,%esp
  9c:	8d 45 d8             	lea    -0x28(%ebp),%eax
  9f:	50                   	push   %eax
  a0:	e8 e4 04 00 00       	call   589 <pipe>
  a5:	83 c4 10             	add    $0x10,%esp
  a8:	89 45 e8             	mov    %eax,-0x18(%ebp)
  if ( ret < 0)
  ab:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
  af:	79 17                	jns    c8 <forktest+0x99>
  {
    printf(1, "cannot create a pipe\n");
  b1:	83 ec 08             	sub    $0x8,%esp
  b4:	68 20 0b 00 00       	push   $0xb20
  b9:	6a 01                	push   $0x1
  bb:	e8 5d 06 00 00       	call   71d <printf>
  c0:	83 c4 10             	add    $0x10,%esp
    exit();
  c3:	e8 b1 04 00 00       	call   579 <exit>
  }

  pid1 = fork();
  c8:	e8 a4 04 00 00       	call   571 <fork>
  cd:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  if(pid1 < 0)
  d0:	83 7d e4 00          	cmpl   $0x0,-0x1c(%ebp)
  d4:	0f 88 0a 02 00 00    	js     2e4 <forktest+0x2b5>
    return;
    
  if(pid1 == 0){
  da:	83 7d e4 00          	cmpl   $0x0,-0x1c(%ebp)
  de:	75 5c                	jne    13c <forktest+0x10d>
      int i;
      char buf[256];
      // block here
      close(fds1[1]);
  e0:	8b 45 dc             	mov    -0x24(%ebp),%eax
  e3:	83 ec 0c             	sub    $0xc,%esp
  e6:	50                   	push   %eax
  e7:	e8 b5 04 00 00       	call   5a1 <close>
  ec:	83 c4 10             	add    $0x10,%esp
      read(fds1[0], buf, 1);
  ef:	8b 45 d8             	mov    -0x28(%ebp),%eax
  f2:	83 ec 04             	sub    $0x4,%esp
  f5:	6a 01                	push   $0x1
  f7:	8d 95 d0 fe ff ff    	lea    -0x130(%ebp),%edx
  fd:	52                   	push   %edx
  fe:	50                   	push   %eax
  ff:	e8 8d 04 00 00       	call   591 <read>
 104:	83 c4 10             	add    $0x10,%esp
      printf(1, "\n start process A [%d]\n", getpid());
 107:	e8 ed 04 00 00       	call   5f9 <getpid>
 10c:	83 ec 04             	sub    $0x4,%esp
 10f:	50                   	push   %eax
 110:	68 36 0b 00 00       	push   $0xb36
 115:	6a 01                	push   $0x1
 117:	e8 01 06 00 00       	call   71d <printf>
 11c:	83 c4 10             	add    $0x10,%esp

      for (i=0;i<100;i++)
 11f:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
 126:	eb 09                	jmp    131 <forktest+0x102>
      {
        //printf(1, "Program C[%d] %d\n", getpid(), i);
	    loop();
 128:	e8 d3 fe ff ff       	call   0 <loop>
      for (i=0;i<100;i++)
 12d:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
 131:	83 7d f4 63          	cmpl   $0x63,-0xc(%ebp)
 135:	7e f1                	jle    128 <forktest+0xf9>
 137:	e9 ac 01 00 00       	jmp    2e8 <forktest+0x2b9>
  }
  else
  {
    int pid2;
    int fds2[2];
    ret = pipe(fds2);
 13c:	83 ec 0c             	sub    $0xc,%esp
 13f:	8d 45 d0             	lea    -0x30(%ebp),%eax
 142:	50                   	push   %eax
 143:	e8 41 04 00 00       	call   589 <pipe>
 148:	83 c4 10             	add    $0x10,%esp
 14b:	89 45 e8             	mov    %eax,-0x18(%ebp)

    ret = pipe(fds2);
 14e:	83 ec 0c             	sub    $0xc,%esp
 151:	8d 45 d0             	lea    -0x30(%ebp),%eax
 154:	50                   	push   %eax
 155:	e8 2f 04 00 00       	call   589 <pipe>
 15a:	83 c4 10             	add    $0x10,%esp
 15d:	89 45 e8             	mov    %eax,-0x18(%ebp)
    if (ret < 0)
 160:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
 164:	79 12                	jns    178 <forktest+0x149>
    {
        printf(1, "cannot create the second pipe\n");
 166:	83 ec 08             	sub    $0x8,%esp
 169:	68 50 0b 00 00       	push   $0xb50
 16e:	6a 01                	push   $0x1
 170:	e8 a8 05 00 00       	call   71d <printf>
 175:	83 c4 10             	add    $0x10,%esp
    }

    pid2 = fork();
 178:	e8 f4 03 00 00       	call   571 <fork>
 17d:	89 45 e0             	mov    %eax,-0x20(%ebp)
    if(pid2 < 0)
 180:	83 7d e0 00          	cmpl   $0x0,-0x20(%ebp)
 184:	0f 88 5d 01 00 00    	js     2e7 <forktest+0x2b8>
      return;
    
    if(pid2 == 0){
 18a:	83 7d e0 00          	cmpl   $0x0,-0x20(%ebp)
 18e:	0f 85 81 00 00 00    	jne    215 <forktest+0x1e6>
      int i;
      char buf[256];
      close(fds1[0]);
 194:	8b 45 d8             	mov    -0x28(%ebp),%eax
 197:	83 ec 0c             	sub    $0xc,%esp
 19a:	50                   	push   %eax
 19b:	e8 01 04 00 00       	call   5a1 <close>
 1a0:	83 c4 10             	add    $0x10,%esp
      close(fds2[1]);
 1a3:	8b 45 d4             	mov    -0x2c(%ebp),%eax
 1a6:	83 ec 0c             	sub    $0xc,%esp
 1a9:	50                   	push   %eax
 1aa:	e8 f2 03 00 00       	call   5a1 <close>
 1af:	83 c4 10             	add    $0x10,%esp
      //block here
      read(fds2[0], buf, 1);
 1b2:	8b 45 d0             	mov    -0x30(%ebp),%eax
 1b5:	83 ec 04             	sub    $0x4,%esp
 1b8:	6a 01                	push   $0x1
 1ba:	8d 95 d0 fe ff ff    	lea    -0x130(%ebp),%edx
 1c0:	52                   	push   %edx
 1c1:	50                   	push   %eax
 1c2:	e8 ca 03 00 00       	call   591 <read>
 1c7:	83 c4 10             	add    $0x10,%esp
      write(fds1[1], "Done", 5);
 1ca:	8b 45 dc             	mov    -0x24(%ebp),%eax
 1cd:	83 ec 04             	sub    $0x4,%esp
 1d0:	6a 05                	push   $0x5
 1d2:	68 6f 0b 00 00       	push   $0xb6f
 1d7:	50                   	push   %eax
 1d8:	e8 bc 03 00 00       	call   599 <write>
 1dd:	83 c4 10             	add    $0x10,%esp
      printf(1, "\n start process B [%d]\n", getpid());
 1e0:	e8 14 04 00 00       	call   5f9 <getpid>
 1e5:	83 ec 04             	sub    $0x4,%esp
 1e8:	50                   	push   %eax
 1e9:	68 74 0b 00 00       	push   $0xb74
 1ee:	6a 01                	push   $0x1
 1f0:	e8 28 05 00 00       	call   71d <printf>
 1f5:	83 c4 10             	add    $0x10,%esp

      for (i=0;i<100;i++)
 1f8:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
 1ff:	eb 09                	jmp    20a <forktest+0x1db>
      {
	    //printf(1, "Program B[%d] %d\n", getpid(), i);
        loop();
 201:	e8 fa fd ff ff       	call   0 <loop>
      for (i=0;i<100;i++)
 206:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
 20a:	83 7d f0 63          	cmpl   $0x63,-0x10(%ebp)
 20e:	7e f1                	jle    201 <forktest+0x1d2>
 210:	e9 d3 00 00 00       	jmp    2e8 <forktest+0x2b9>
      }
    }
    else
    {
      int i;
      close(fds1[0]);
 215:	8b 45 d8             	mov    -0x28(%ebp),%eax
 218:	83 ec 0c             	sub    $0xc,%esp
 21b:	50                   	push   %eax
 21c:	e8 80 03 00 00       	call   5a1 <close>
 221:	83 c4 10             	add    $0x10,%esp
      close(fds1[1]);
 224:	8b 45 dc             	mov    -0x24(%ebp),%eax
 227:	83 ec 0c             	sub    $0xc,%esp
 22a:	50                   	push   %eax
 22b:	e8 71 03 00 00       	call   5a1 <close>
 230:	83 c4 10             	add    $0x10,%esp
      close(fds2[0]);
 233:	8b 45 d0             	mov    -0x30(%ebp),%eax
 236:	83 ec 0c             	sub    $0xc,%esp
 239:	50                   	push   %eax
 23a:	e8 62 03 00 00       	call   5a1 <close>
 23f:	83 c4 10             	add    $0x10,%esp
      write(fds2[1],"Done", 5);
 242:	8b 45 d4             	mov    -0x2c(%ebp),%eax
 245:	83 ec 04             	sub    $0x4,%esp
 248:	6a 05                	push   $0x5
 24a:	68 6f 0b 00 00       	push   $0xb6f
 24f:	50                   	push   %eax
 250:	e8 44 03 00 00       	call   599 <write>
 255:	83 c4 10             	add    $0x10,%esp
      printf(1, "\n start process C [%d]\n", getpid());
 258:	e8 9c 03 00 00       	call   5f9 <getpid>
 25d:	83 ec 04             	sub    $0x4,%esp
 260:	50                   	push   %eax
 261:	68 8c 0b 00 00       	push   $0xb8c
 266:	6a 01                	push   $0x1
 268:	e8 b0 04 00 00       	call   71d <printf>
 26d:	83 c4 10             	add    $0x10,%esp


      set_rr_binding(getpid(), 0);
 270:	e8 84 03 00 00       	call   5f9 <getpid>
 275:	83 ec 08             	sub    $0x8,%esp
 278:	6a 00                	push   $0x0
 27a:	50                   	push   %eax
 27b:	e8 b9 03 00 00       	call   639 <set_rr_binding>
 280:	83 c4 10             	add    $0x10,%esp
      for (i=0;i<25;i++)
 283:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
 28a:	eb 09                	jmp    295 <forktest+0x266>
      {
        //printf(1, "Program A[%d] %d\n", getpid(), i);
        loop();
 28c:	e8 6f fd ff ff       	call   0 <loop>
      for (i=0;i<25;i++)
 291:	83 45 ec 01          	addl   $0x1,-0x14(%ebp)
 295:	83 7d ec 18          	cmpl   $0x18,-0x14(%ebp)
 299:	7e f1                	jle    28c <forktest+0x25d>
      }
      set_rr_binding(getpid(), 1);
 29b:	e8 59 03 00 00       	call   5f9 <getpid>
 2a0:	83 ec 08             	sub    $0x8,%esp
 2a3:	6a 01                	push   $0x1
 2a5:	50                   	push   %eax
 2a6:	e8 8e 03 00 00       	call   639 <set_rr_binding>
 2ab:	83 c4 10             	add    $0x10,%esp
      printf(1, "\n C prority changes\n");
 2ae:	83 ec 08             	sub    $0x8,%esp
 2b1:	68 a4 0b 00 00       	push   $0xba4
 2b6:	6a 01                	push   $0x1
 2b8:	e8 60 04 00 00       	call   71d <printf>
 2bd:	83 c4 10             	add    $0x10,%esp

      for (i=0;i<50;i++)
 2c0:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
 2c7:	eb 09                	jmp    2d2 <forktest+0x2a3>
      {
        //printf(1, "Program A[%d] %d\n", getpid(), i);
        loop();
 2c9:	e8 32 fd ff ff       	call   0 <loop>
      for (i=0;i<50;i++)
 2ce:	83 45 ec 01          	addl   $0x1,-0x14(%ebp)
 2d2:	83 7d ec 31          	cmpl   $0x31,-0x14(%ebp)
 2d6:	7e f1                	jle    2c9 <forktest+0x29a>
      }

      wait();
 2d8:	e8 a4 02 00 00       	call   581 <wait>
      wait();
 2dd:	e8 9f 02 00 00       	call   581 <wait>
 2e2:	eb 04                	jmp    2e8 <forktest+0x2b9>
    return;
 2e4:	90                   	nop
 2e5:	eb 01                	jmp    2e8 <forktest+0x2b9>
      return;
 2e7:	90                   	nop
    }
  }
}
 2e8:	c9                   	leave  
 2e9:	c3                   	ret    

000002ea <main>:

int
main(void)
{
 2ea:	f3 0f 1e fb          	endbr32 
 2ee:	55                   	push   %ebp
 2ef:	89 e5                	mov    %esp,%ebp
 2f1:	83 e4 f0             	and    $0xfffffff0,%esp
  forktest();
 2f4:	e8 36 fd ff ff       	call   2f <forktest>
  exit();
 2f9:	e8 7b 02 00 00       	call   579 <exit>

000002fe <stosb>:
               "cc");
}

static inline void
stosb(void *addr, int data, int cnt)
{
 2fe:	55                   	push   %ebp
 2ff:	89 e5                	mov    %esp,%ebp
 301:	57                   	push   %edi
 302:	53                   	push   %ebx
  asm volatile("cld; rep stosb" :
 303:	8b 4d 08             	mov    0x8(%ebp),%ecx
 306:	8b 55 10             	mov    0x10(%ebp),%edx
 309:	8b 45 0c             	mov    0xc(%ebp),%eax
 30c:	89 cb                	mov    %ecx,%ebx
 30e:	89 df                	mov    %ebx,%edi
 310:	89 d1                	mov    %edx,%ecx
 312:	fc                   	cld    
 313:	f3 aa                	rep stos %al,%es:(%edi)
 315:	89 ca                	mov    %ecx,%edx
 317:	89 fb                	mov    %edi,%ebx
 319:	89 5d 08             	mov    %ebx,0x8(%ebp)
 31c:	89 55 10             	mov    %edx,0x10(%ebp)
               "=D" (addr), "=c" (cnt) :
               "0" (addr), "1" (cnt), "a" (data) :
               "memory", "cc");
}
 31f:	90                   	nop
 320:	5b                   	pop    %ebx
 321:	5f                   	pop    %edi
 322:	5d                   	pop    %ebp
 323:	c3                   	ret    

00000324 <strcpy>:
#include "user.h"
#include "x86.h"

char*
strcpy(char *s, char *t)
{
 324:	f3 0f 1e fb          	endbr32 
 328:	55                   	push   %ebp
 329:	89 e5                	mov    %esp,%ebp
 32b:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
 32e:	8b 45 08             	mov    0x8(%ebp),%eax
 331:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while((*s++ = *t++) != 0)
 334:	90                   	nop
 335:	8b 55 0c             	mov    0xc(%ebp),%edx
 338:	8d 42 01             	lea    0x1(%edx),%eax
 33b:	89 45 0c             	mov    %eax,0xc(%ebp)
 33e:	8b 45 08             	mov    0x8(%ebp),%eax
 341:	8d 48 01             	lea    0x1(%eax),%ecx
 344:	89 4d 08             	mov    %ecx,0x8(%ebp)
 347:	0f b6 12             	movzbl (%edx),%edx
 34a:	88 10                	mov    %dl,(%eax)
 34c:	0f b6 00             	movzbl (%eax),%eax
 34f:	84 c0                	test   %al,%al
 351:	75 e2                	jne    335 <strcpy+0x11>
    ;
  return os;
 353:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 356:	c9                   	leave  
 357:	c3                   	ret    

00000358 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 358:	f3 0f 1e fb          	endbr32 
 35c:	55                   	push   %ebp
 35d:	89 e5                	mov    %esp,%ebp
  while(*p && *p == *q)
 35f:	eb 08                	jmp    369 <strcmp+0x11>
    p++, q++;
 361:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 365:	83 45 0c 01          	addl   $0x1,0xc(%ebp)
  while(*p && *p == *q)
 369:	8b 45 08             	mov    0x8(%ebp),%eax
 36c:	0f b6 00             	movzbl (%eax),%eax
 36f:	84 c0                	test   %al,%al
 371:	74 10                	je     383 <strcmp+0x2b>
 373:	8b 45 08             	mov    0x8(%ebp),%eax
 376:	0f b6 10             	movzbl (%eax),%edx
 379:	8b 45 0c             	mov    0xc(%ebp),%eax
 37c:	0f b6 00             	movzbl (%eax),%eax
 37f:	38 c2                	cmp    %al,%dl
 381:	74 de                	je     361 <strcmp+0x9>
  return (uchar)*p - (uchar)*q;
 383:	8b 45 08             	mov    0x8(%ebp),%eax
 386:	0f b6 00             	movzbl (%eax),%eax
 389:	0f b6 d0             	movzbl %al,%edx
 38c:	8b 45 0c             	mov    0xc(%ebp),%eax
 38f:	0f b6 00             	movzbl (%eax),%eax
 392:	0f b6 c0             	movzbl %al,%eax
 395:	29 c2                	sub    %eax,%edx
 397:	89 d0                	mov    %edx,%eax
}
 399:	5d                   	pop    %ebp
 39a:	c3                   	ret    

0000039b <strlen>:

uint
strlen(char *s)
{
 39b:	f3 0f 1e fb          	endbr32 
 39f:	55                   	push   %ebp
 3a0:	89 e5                	mov    %esp,%ebp
 3a2:	83 ec 10             	sub    $0x10,%esp
  int n;

  for(n = 0; s[n]; n++)
 3a5:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
 3ac:	eb 04                	jmp    3b2 <strlen+0x17>
 3ae:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
 3b2:	8b 55 fc             	mov    -0x4(%ebp),%edx
 3b5:	8b 45 08             	mov    0x8(%ebp),%eax
 3b8:	01 d0                	add    %edx,%eax
 3ba:	0f b6 00             	movzbl (%eax),%eax
 3bd:	84 c0                	test   %al,%al
 3bf:	75 ed                	jne    3ae <strlen+0x13>
    ;
  return n;
 3c1:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 3c4:	c9                   	leave  
 3c5:	c3                   	ret    

000003c6 <memset>:

void*
memset(void *dst, int c, uint n)
{
 3c6:	f3 0f 1e fb          	endbr32 
 3ca:	55                   	push   %ebp
 3cb:	89 e5                	mov    %esp,%ebp
  stosb(dst, c, n);
 3cd:	8b 45 10             	mov    0x10(%ebp),%eax
 3d0:	50                   	push   %eax
 3d1:	ff 75 0c             	pushl  0xc(%ebp)
 3d4:	ff 75 08             	pushl  0x8(%ebp)
 3d7:	e8 22 ff ff ff       	call   2fe <stosb>
 3dc:	83 c4 0c             	add    $0xc,%esp
  return dst;
 3df:	8b 45 08             	mov    0x8(%ebp),%eax
}
 3e2:	c9                   	leave  
 3e3:	c3                   	ret    

000003e4 <strchr>:

char*
strchr(const char *s, char c)
{
 3e4:	f3 0f 1e fb          	endbr32 
 3e8:	55                   	push   %ebp
 3e9:	89 e5                	mov    %esp,%ebp
 3eb:	83 ec 04             	sub    $0x4,%esp
 3ee:	8b 45 0c             	mov    0xc(%ebp),%eax
 3f1:	88 45 fc             	mov    %al,-0x4(%ebp)
  for(; *s; s++)
 3f4:	eb 14                	jmp    40a <strchr+0x26>
    if(*s == c)
 3f6:	8b 45 08             	mov    0x8(%ebp),%eax
 3f9:	0f b6 00             	movzbl (%eax),%eax
 3fc:	38 45 fc             	cmp    %al,-0x4(%ebp)
 3ff:	75 05                	jne    406 <strchr+0x22>
      return (char*)s;
 401:	8b 45 08             	mov    0x8(%ebp),%eax
 404:	eb 13                	jmp    419 <strchr+0x35>
  for(; *s; s++)
 406:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 40a:	8b 45 08             	mov    0x8(%ebp),%eax
 40d:	0f b6 00             	movzbl (%eax),%eax
 410:	84 c0                	test   %al,%al
 412:	75 e2                	jne    3f6 <strchr+0x12>
  return 0;
 414:	b8 00 00 00 00       	mov    $0x0,%eax
}
 419:	c9                   	leave  
 41a:	c3                   	ret    

0000041b <gets>:

char*
gets(char *buf, int max)
{
 41b:	f3 0f 1e fb          	endbr32 
 41f:	55                   	push   %ebp
 420:	89 e5                	mov    %esp,%ebp
 422:	83 ec 18             	sub    $0x18,%esp
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 425:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
 42c:	eb 42                	jmp    470 <gets+0x55>
    cc = read(0, &c, 1);
 42e:	83 ec 04             	sub    $0x4,%esp
 431:	6a 01                	push   $0x1
 433:	8d 45 ef             	lea    -0x11(%ebp),%eax
 436:	50                   	push   %eax
 437:	6a 00                	push   $0x0
 439:	e8 53 01 00 00       	call   591 <read>
 43e:	83 c4 10             	add    $0x10,%esp
 441:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(cc < 1)
 444:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 448:	7e 33                	jle    47d <gets+0x62>
      break;
    buf[i++] = c;
 44a:	8b 45 f4             	mov    -0xc(%ebp),%eax
 44d:	8d 50 01             	lea    0x1(%eax),%edx
 450:	89 55 f4             	mov    %edx,-0xc(%ebp)
 453:	89 c2                	mov    %eax,%edx
 455:	8b 45 08             	mov    0x8(%ebp),%eax
 458:	01 c2                	add    %eax,%edx
 45a:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 45e:	88 02                	mov    %al,(%edx)
    if(c == '\n' || c == '\r')
 460:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 464:	3c 0a                	cmp    $0xa,%al
 466:	74 16                	je     47e <gets+0x63>
 468:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 46c:	3c 0d                	cmp    $0xd,%al
 46e:	74 0e                	je     47e <gets+0x63>
  for(i=0; i+1 < max; ){
 470:	8b 45 f4             	mov    -0xc(%ebp),%eax
 473:	83 c0 01             	add    $0x1,%eax
 476:	39 45 0c             	cmp    %eax,0xc(%ebp)
 479:	7f b3                	jg     42e <gets+0x13>
 47b:	eb 01                	jmp    47e <gets+0x63>
      break;
 47d:	90                   	nop
      break;
  }
  buf[i] = '\0';
 47e:	8b 55 f4             	mov    -0xc(%ebp),%edx
 481:	8b 45 08             	mov    0x8(%ebp),%eax
 484:	01 d0                	add    %edx,%eax
 486:	c6 00 00             	movb   $0x0,(%eax)
  return buf;
 489:	8b 45 08             	mov    0x8(%ebp),%eax
}
 48c:	c9                   	leave  
 48d:	c3                   	ret    

0000048e <stat>:

int
stat(char *n, struct stat *st)
{
 48e:	f3 0f 1e fb          	endbr32 
 492:	55                   	push   %ebp
 493:	89 e5                	mov    %esp,%ebp
 495:	83 ec 18             	sub    $0x18,%esp
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 498:	83 ec 08             	sub    $0x8,%esp
 49b:	6a 00                	push   $0x0
 49d:	ff 75 08             	pushl  0x8(%ebp)
 4a0:	e8 14 01 00 00       	call   5b9 <open>
 4a5:	83 c4 10             	add    $0x10,%esp
 4a8:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(fd < 0)
 4ab:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 4af:	79 07                	jns    4b8 <stat+0x2a>
    return -1;
 4b1:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
 4b6:	eb 25                	jmp    4dd <stat+0x4f>
  r = fstat(fd, st);
 4b8:	83 ec 08             	sub    $0x8,%esp
 4bb:	ff 75 0c             	pushl  0xc(%ebp)
 4be:	ff 75 f4             	pushl  -0xc(%ebp)
 4c1:	e8 0b 01 00 00       	call   5d1 <fstat>
 4c6:	83 c4 10             	add    $0x10,%esp
 4c9:	89 45 f0             	mov    %eax,-0x10(%ebp)
  close(fd);
 4cc:	83 ec 0c             	sub    $0xc,%esp
 4cf:	ff 75 f4             	pushl  -0xc(%ebp)
 4d2:	e8 ca 00 00 00       	call   5a1 <close>
 4d7:	83 c4 10             	add    $0x10,%esp
  return r;
 4da:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
 4dd:	c9                   	leave  
 4de:	c3                   	ret    

000004df <atoi>:

int
atoi(const char *s)
{
 4df:	f3 0f 1e fb          	endbr32 
 4e3:	55                   	push   %ebp
 4e4:	89 e5                	mov    %esp,%ebp
 4e6:	83 ec 10             	sub    $0x10,%esp
  int n;

  n = 0;
 4e9:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 4f0:	eb 25                	jmp    517 <atoi+0x38>
    n = n*10 + *s++ - '0';
 4f2:	8b 55 fc             	mov    -0x4(%ebp),%edx
 4f5:	89 d0                	mov    %edx,%eax
 4f7:	c1 e0 02             	shl    $0x2,%eax
 4fa:	01 d0                	add    %edx,%eax
 4fc:	01 c0                	add    %eax,%eax
 4fe:	89 c1                	mov    %eax,%ecx
 500:	8b 45 08             	mov    0x8(%ebp),%eax
 503:	8d 50 01             	lea    0x1(%eax),%edx
 506:	89 55 08             	mov    %edx,0x8(%ebp)
 509:	0f b6 00             	movzbl (%eax),%eax
 50c:	0f be c0             	movsbl %al,%eax
 50f:	01 c8                	add    %ecx,%eax
 511:	83 e8 30             	sub    $0x30,%eax
 514:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 517:	8b 45 08             	mov    0x8(%ebp),%eax
 51a:	0f b6 00             	movzbl (%eax),%eax
 51d:	3c 2f                	cmp    $0x2f,%al
 51f:	7e 0a                	jle    52b <atoi+0x4c>
 521:	8b 45 08             	mov    0x8(%ebp),%eax
 524:	0f b6 00             	movzbl (%eax),%eax
 527:	3c 39                	cmp    $0x39,%al
 529:	7e c7                	jle    4f2 <atoi+0x13>
  return n;
 52b:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 52e:	c9                   	leave  
 52f:	c3                   	ret    

00000530 <memmove>:

void*
memmove(void *vdst, void *vsrc, int n)
{
 530:	f3 0f 1e fb          	endbr32 
 534:	55                   	push   %ebp
 535:	89 e5                	mov    %esp,%ebp
 537:	83 ec 10             	sub    $0x10,%esp
  char *dst, *src;
  
  dst = vdst;
 53a:	8b 45 08             	mov    0x8(%ebp),%eax
 53d:	89 45 fc             	mov    %eax,-0x4(%ebp)
  src = vsrc;
 540:	8b 45 0c             	mov    0xc(%ebp),%eax
 543:	89 45 f8             	mov    %eax,-0x8(%ebp)
  while(n-- > 0)
 546:	eb 17                	jmp    55f <memmove+0x2f>
    *dst++ = *src++;
 548:	8b 55 f8             	mov    -0x8(%ebp),%edx
 54b:	8d 42 01             	lea    0x1(%edx),%eax
 54e:	89 45 f8             	mov    %eax,-0x8(%ebp)
 551:	8b 45 fc             	mov    -0x4(%ebp),%eax
 554:	8d 48 01             	lea    0x1(%eax),%ecx
 557:	89 4d fc             	mov    %ecx,-0x4(%ebp)
 55a:	0f b6 12             	movzbl (%edx),%edx
 55d:	88 10                	mov    %dl,(%eax)
  while(n-- > 0)
 55f:	8b 45 10             	mov    0x10(%ebp),%eax
 562:	8d 50 ff             	lea    -0x1(%eax),%edx
 565:	89 55 10             	mov    %edx,0x10(%ebp)
 568:	85 c0                	test   %eax,%eax
 56a:	7f dc                	jg     548 <memmove+0x18>
  return vdst;
 56c:	8b 45 08             	mov    0x8(%ebp),%eax
}
 56f:	c9                   	leave  
 570:	c3                   	ret    

00000571 <fork>:
  name: \
    movl $SYS_ ## name, %eax; \
    int $T_SYSCALL; \
    ret

SYSCALL(fork)
 571:	b8 01 00 00 00       	mov    $0x1,%eax
 576:	cd 40                	int    $0x40
 578:	c3                   	ret    

00000579 <exit>:
SYSCALL(exit)
 579:	b8 02 00 00 00       	mov    $0x2,%eax
 57e:	cd 40                	int    $0x40
 580:	c3                   	ret    

00000581 <wait>:
SYSCALL(wait)
 581:	b8 03 00 00 00       	mov    $0x3,%eax
 586:	cd 40                	int    $0x40
 588:	c3                   	ret    

00000589 <pipe>:
SYSCALL(pipe)
 589:	b8 04 00 00 00       	mov    $0x4,%eax
 58e:	cd 40                	int    $0x40
 590:	c3                   	ret    

00000591 <read>:
SYSCALL(read)
 591:	b8 05 00 00 00       	mov    $0x5,%eax
 596:	cd 40                	int    $0x40
 598:	c3                   	ret    

00000599 <write>:
SYSCALL(write)
 599:	b8 10 00 00 00       	mov    $0x10,%eax
 59e:	cd 40                	int    $0x40
 5a0:	c3                   	ret    

000005a1 <close>:
SYSCALL(close)
 5a1:	b8 15 00 00 00       	mov    $0x15,%eax
 5a6:	cd 40                	int    $0x40
 5a8:	c3                   	ret    

000005a9 <kill>:
SYSCALL(kill)
 5a9:	b8 06 00 00 00       	mov    $0x6,%eax
 5ae:	cd 40                	int    $0x40
 5b0:	c3                   	ret    

000005b1 <exec>:
SYSCALL(exec)
 5b1:	b8 07 00 00 00       	mov    $0x7,%eax
 5b6:	cd 40                	int    $0x40
 5b8:	c3                   	ret    

000005b9 <open>:
SYSCALL(open)
 5b9:	b8 0f 00 00 00       	mov    $0xf,%eax
 5be:	cd 40                	int    $0x40
 5c0:	c3                   	ret    

000005c1 <mknod>:
SYSCALL(mknod)
 5c1:	b8 11 00 00 00       	mov    $0x11,%eax
 5c6:	cd 40                	int    $0x40
 5c8:	c3                   	ret    

000005c9 <unlink>:
SYSCALL(unlink)
 5c9:	b8 12 00 00 00       	mov    $0x12,%eax
 5ce:	cd 40                	int    $0x40
 5d0:	c3                   	ret    

000005d1 <fstat>:
SYSCALL(fstat)
 5d1:	b8 08 00 00 00       	mov    $0x8,%eax
 5d6:	cd 40                	int    $0x40
 5d8:	c3                   	ret    

000005d9 <link>:
SYSCALL(link)
 5d9:	b8 13 00 00 00       	mov    $0x13,%eax
 5de:	cd 40                	int    $0x40
 5e0:	c3                   	ret    

000005e1 <mkdir>:
SYSCALL(mkdir)
 5e1:	b8 14 00 00 00       	mov    $0x14,%eax
 5e6:	cd 40                	int    $0x40
 5e8:	c3                   	ret    

000005e9 <chdir>:
SYSCALL(chdir)
 5e9:	b8 09 00 00 00       	mov    $0x9,%eax
 5ee:	cd 40                	int    $0x40
 5f0:	c3                   	ret    

000005f1 <dup>:
SYSCALL(dup)
 5f1:	b8 0a 00 00 00       	mov    $0xa,%eax
 5f6:	cd 40                	int    $0x40
 5f8:	c3                   	ret    

000005f9 <getpid>:
SYSCALL(getpid)
 5f9:	b8 0b 00 00 00       	mov    $0xb,%eax
 5fe:	cd 40                	int    $0x40
 600:	c3                   	ret    

00000601 <sbrk>:
SYSCALL(sbrk)
 601:	b8 0c 00 00 00       	mov    $0xc,%eax
 606:	cd 40                	int    $0x40
 608:	c3                   	ret    

00000609 <sleep>:
SYSCALL(sleep)
 609:	b8 0d 00 00 00       	mov    $0xd,%eax
 60e:	cd 40                	int    $0x40
 610:	c3                   	ret    

00000611 <uptime>:
SYSCALL(uptime)
 611:	b8 0e 00 00 00       	mov    $0xe,%eax
 616:	cd 40                	int    $0x40
 618:	c3                   	ret    

00000619 <shutdown>:
SYSCALL(shutdown)
 619:	b8 16 00 00 00       	mov    $0x16,%eax
 61e:	cd 40                	int    $0x40
 620:	c3                   	ret    

00000621 <enable_sched_trace>:
// CPS3250
SYSCALL(enable_sched_trace)
 621:	b8 17 00 00 00       	mov    $0x17,%eax
 626:	cd 40                	int    $0x40
 628:	c3                   	ret    

00000629 <set_running_threshold>:
SYSCALL(set_running_threshold)
 629:	b8 18 00 00 00       	mov    $0x18,%eax
 62e:	cd 40                	int    $0x40
 630:	c3                   	ret    

00000631 <set_waiting_threshold>:
SYSCALL(set_waiting_threshold)
 631:	b8 19 00 00 00       	mov    $0x19,%eax
 636:	cd 40                	int    $0x40
 638:	c3                   	ret    

00000639 <set_rr_binding>:
 639:	b8 1a 00 00 00       	mov    $0x1a,%eax
 63e:	cd 40                	int    $0x40
 640:	c3                   	ret    

00000641 <putc>:
#include "stat.h"
#include "user.h"

static void
putc(int fd, char c)
{
 641:	f3 0f 1e fb          	endbr32 
 645:	55                   	push   %ebp
 646:	89 e5                	mov    %esp,%ebp
 648:	83 ec 18             	sub    $0x18,%esp
 64b:	8b 45 0c             	mov    0xc(%ebp),%eax
 64e:	88 45 f4             	mov    %al,-0xc(%ebp)
  write(fd, &c, 1);
 651:	83 ec 04             	sub    $0x4,%esp
 654:	6a 01                	push   $0x1
 656:	8d 45 f4             	lea    -0xc(%ebp),%eax
 659:	50                   	push   %eax
 65a:	ff 75 08             	pushl  0x8(%ebp)
 65d:	e8 37 ff ff ff       	call   599 <write>
 662:	83 c4 10             	add    $0x10,%esp
}
 665:	90                   	nop
 666:	c9                   	leave  
 667:	c3                   	ret    

00000668 <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 668:	f3 0f 1e fb          	endbr32 
 66c:	55                   	push   %ebp
 66d:	89 e5                	mov    %esp,%ebp
 66f:	83 ec 28             	sub    $0x28,%esp
  static char digits[] = "0123456789ABCDEF";
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
 672:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  if(sgn && xx < 0){
 679:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
 67d:	74 17                	je     696 <printint+0x2e>
 67f:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
 683:	79 11                	jns    696 <printint+0x2e>
    neg = 1;
 685:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
    x = -xx;
 68c:	8b 45 0c             	mov    0xc(%ebp),%eax
 68f:	f7 d8                	neg    %eax
 691:	89 45 ec             	mov    %eax,-0x14(%ebp)
 694:	eb 06                	jmp    69c <printint+0x34>
  } else {
    x = xx;
 696:	8b 45 0c             	mov    0xc(%ebp),%eax
 699:	89 45 ec             	mov    %eax,-0x14(%ebp)
  }

  i = 0;
 69c:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  do{
    buf[i++] = digits[x % base];
 6a3:	8b 4d 10             	mov    0x10(%ebp),%ecx
 6a6:	8b 45 ec             	mov    -0x14(%ebp),%eax
 6a9:	ba 00 00 00 00       	mov    $0x0,%edx
 6ae:	f7 f1                	div    %ecx
 6b0:	89 d1                	mov    %edx,%ecx
 6b2:	8b 45 f4             	mov    -0xc(%ebp),%eax
 6b5:	8d 50 01             	lea    0x1(%eax),%edx
 6b8:	89 55 f4             	mov    %edx,-0xc(%ebp)
 6bb:	0f b6 91 3c 0e 00 00 	movzbl 0xe3c(%ecx),%edx
 6c2:	88 54 05 dc          	mov    %dl,-0x24(%ebp,%eax,1)
  }while((x /= base) != 0);
 6c6:	8b 4d 10             	mov    0x10(%ebp),%ecx
 6c9:	8b 45 ec             	mov    -0x14(%ebp),%eax
 6cc:	ba 00 00 00 00       	mov    $0x0,%edx
 6d1:	f7 f1                	div    %ecx
 6d3:	89 45 ec             	mov    %eax,-0x14(%ebp)
 6d6:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 6da:	75 c7                	jne    6a3 <printint+0x3b>
  if(neg)
 6dc:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 6e0:	74 2d                	je     70f <printint+0xa7>
    buf[i++] = '-';
 6e2:	8b 45 f4             	mov    -0xc(%ebp),%eax
 6e5:	8d 50 01             	lea    0x1(%eax),%edx
 6e8:	89 55 f4             	mov    %edx,-0xc(%ebp)
 6eb:	c6 44 05 dc 2d       	movb   $0x2d,-0x24(%ebp,%eax,1)

  while(--i >= 0)
 6f0:	eb 1d                	jmp    70f <printint+0xa7>
    putc(fd, buf[i]);
 6f2:	8d 55 dc             	lea    -0x24(%ebp),%edx
 6f5:	8b 45 f4             	mov    -0xc(%ebp),%eax
 6f8:	01 d0                	add    %edx,%eax
 6fa:	0f b6 00             	movzbl (%eax),%eax
 6fd:	0f be c0             	movsbl %al,%eax
 700:	83 ec 08             	sub    $0x8,%esp
 703:	50                   	push   %eax
 704:	ff 75 08             	pushl  0x8(%ebp)
 707:	e8 35 ff ff ff       	call   641 <putc>
 70c:	83 c4 10             	add    $0x10,%esp
  while(--i >= 0)
 70f:	83 6d f4 01          	subl   $0x1,-0xc(%ebp)
 713:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 717:	79 d9                	jns    6f2 <printint+0x8a>
}
 719:	90                   	nop
 71a:	90                   	nop
 71b:	c9                   	leave  
 71c:	c3                   	ret    

0000071d <printf>:

// Print to the given fd. Only understands %d, %x, %p, %s.
void
printf(int fd, char *fmt, ...)
{
 71d:	f3 0f 1e fb          	endbr32 
 721:	55                   	push   %ebp
 722:	89 e5                	mov    %esp,%ebp
 724:	83 ec 28             	sub    $0x28,%esp
  char *s;
  int c, i, state;
  uint *ap;

  state = 0;
 727:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  ap = (uint*)(void*)&fmt + 1;
 72e:	8d 45 0c             	lea    0xc(%ebp),%eax
 731:	83 c0 04             	add    $0x4,%eax
 734:	89 45 e8             	mov    %eax,-0x18(%ebp)
  for(i = 0; fmt[i]; i++){
 737:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
 73e:	e9 59 01 00 00       	jmp    89c <printf+0x17f>
    c = fmt[i] & 0xff;
 743:	8b 55 0c             	mov    0xc(%ebp),%edx
 746:	8b 45 f0             	mov    -0x10(%ebp),%eax
 749:	01 d0                	add    %edx,%eax
 74b:	0f b6 00             	movzbl (%eax),%eax
 74e:	0f be c0             	movsbl %al,%eax
 751:	25 ff 00 00 00       	and    $0xff,%eax
 756:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(state == 0){
 759:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 75d:	75 2c                	jne    78b <printf+0x6e>
      if(c == '%'){
 75f:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 763:	75 0c                	jne    771 <printf+0x54>
        state = '%';
 765:	c7 45 ec 25 00 00 00 	movl   $0x25,-0x14(%ebp)
 76c:	e9 27 01 00 00       	jmp    898 <printf+0x17b>
      } else {
        putc(fd, c);
 771:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 774:	0f be c0             	movsbl %al,%eax
 777:	83 ec 08             	sub    $0x8,%esp
 77a:	50                   	push   %eax
 77b:	ff 75 08             	pushl  0x8(%ebp)
 77e:	e8 be fe ff ff       	call   641 <putc>
 783:	83 c4 10             	add    $0x10,%esp
 786:	e9 0d 01 00 00       	jmp    898 <printf+0x17b>
      }
    } else if(state == '%'){
 78b:	83 7d ec 25          	cmpl   $0x25,-0x14(%ebp)
 78f:	0f 85 03 01 00 00    	jne    898 <printf+0x17b>
      if(c == 'd'){
 795:	83 7d e4 64          	cmpl   $0x64,-0x1c(%ebp)
 799:	75 1e                	jne    7b9 <printf+0x9c>
        printint(fd, *ap, 10, 1);
 79b:	8b 45 e8             	mov    -0x18(%ebp),%eax
 79e:	8b 00                	mov    (%eax),%eax
 7a0:	6a 01                	push   $0x1
 7a2:	6a 0a                	push   $0xa
 7a4:	50                   	push   %eax
 7a5:	ff 75 08             	pushl  0x8(%ebp)
 7a8:	e8 bb fe ff ff       	call   668 <printint>
 7ad:	83 c4 10             	add    $0x10,%esp
        ap++;
 7b0:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 7b4:	e9 d8 00 00 00       	jmp    891 <printf+0x174>
      } else if(c == 'x' || c == 'p'){
 7b9:	83 7d e4 78          	cmpl   $0x78,-0x1c(%ebp)
 7bd:	74 06                	je     7c5 <printf+0xa8>
 7bf:	83 7d e4 70          	cmpl   $0x70,-0x1c(%ebp)
 7c3:	75 1e                	jne    7e3 <printf+0xc6>
        printint(fd, *ap, 16, 0);
 7c5:	8b 45 e8             	mov    -0x18(%ebp),%eax
 7c8:	8b 00                	mov    (%eax),%eax
 7ca:	6a 00                	push   $0x0
 7cc:	6a 10                	push   $0x10
 7ce:	50                   	push   %eax
 7cf:	ff 75 08             	pushl  0x8(%ebp)
 7d2:	e8 91 fe ff ff       	call   668 <printint>
 7d7:	83 c4 10             	add    $0x10,%esp
        ap++;
 7da:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 7de:	e9 ae 00 00 00       	jmp    891 <printf+0x174>
      } else if(c == 's'){
 7e3:	83 7d e4 73          	cmpl   $0x73,-0x1c(%ebp)
 7e7:	75 43                	jne    82c <printf+0x10f>
        s = (char*)*ap;
 7e9:	8b 45 e8             	mov    -0x18(%ebp),%eax
 7ec:	8b 00                	mov    (%eax),%eax
 7ee:	89 45 f4             	mov    %eax,-0xc(%ebp)
        ap++;
 7f1:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
        if(s == 0)
 7f5:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 7f9:	75 25                	jne    820 <printf+0x103>
          s = "(null)";
 7fb:	c7 45 f4 b9 0b 00 00 	movl   $0xbb9,-0xc(%ebp)
        while(*s != 0){
 802:	eb 1c                	jmp    820 <printf+0x103>
          putc(fd, *s);
 804:	8b 45 f4             	mov    -0xc(%ebp),%eax
 807:	0f b6 00             	movzbl (%eax),%eax
 80a:	0f be c0             	movsbl %al,%eax
 80d:	83 ec 08             	sub    $0x8,%esp
 810:	50                   	push   %eax
 811:	ff 75 08             	pushl  0x8(%ebp)
 814:	e8 28 fe ff ff       	call   641 <putc>
 819:	83 c4 10             	add    $0x10,%esp
          s++;
 81c:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
        while(*s != 0){
 820:	8b 45 f4             	mov    -0xc(%ebp),%eax
 823:	0f b6 00             	movzbl (%eax),%eax
 826:	84 c0                	test   %al,%al
 828:	75 da                	jne    804 <printf+0xe7>
 82a:	eb 65                	jmp    891 <printf+0x174>
        }
      } else if(c == 'c'){
 82c:	83 7d e4 63          	cmpl   $0x63,-0x1c(%ebp)
 830:	75 1d                	jne    84f <printf+0x132>
        putc(fd, *ap);
 832:	8b 45 e8             	mov    -0x18(%ebp),%eax
 835:	8b 00                	mov    (%eax),%eax
 837:	0f be c0             	movsbl %al,%eax
 83a:	83 ec 08             	sub    $0x8,%esp
 83d:	50                   	push   %eax
 83e:	ff 75 08             	pushl  0x8(%ebp)
 841:	e8 fb fd ff ff       	call   641 <putc>
 846:	83 c4 10             	add    $0x10,%esp
        ap++;
 849:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 84d:	eb 42                	jmp    891 <printf+0x174>
      } else if(c == '%'){
 84f:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 853:	75 17                	jne    86c <printf+0x14f>
        putc(fd, c);
 855:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 858:	0f be c0             	movsbl %al,%eax
 85b:	83 ec 08             	sub    $0x8,%esp
 85e:	50                   	push   %eax
 85f:	ff 75 08             	pushl  0x8(%ebp)
 862:	e8 da fd ff ff       	call   641 <putc>
 867:	83 c4 10             	add    $0x10,%esp
 86a:	eb 25                	jmp    891 <printf+0x174>
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 86c:	83 ec 08             	sub    $0x8,%esp
 86f:	6a 25                	push   $0x25
 871:	ff 75 08             	pushl  0x8(%ebp)
 874:	e8 c8 fd ff ff       	call   641 <putc>
 879:	83 c4 10             	add    $0x10,%esp
        putc(fd, c);
 87c:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 87f:	0f be c0             	movsbl %al,%eax
 882:	83 ec 08             	sub    $0x8,%esp
 885:	50                   	push   %eax
 886:	ff 75 08             	pushl  0x8(%ebp)
 889:	e8 b3 fd ff ff       	call   641 <putc>
 88e:	83 c4 10             	add    $0x10,%esp
      }
      state = 0;
 891:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  for(i = 0; fmt[i]; i++){
 898:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
 89c:	8b 55 0c             	mov    0xc(%ebp),%edx
 89f:	8b 45 f0             	mov    -0x10(%ebp),%eax
 8a2:	01 d0                	add    %edx,%eax
 8a4:	0f b6 00             	movzbl (%eax),%eax
 8a7:	84 c0                	test   %al,%al
 8a9:	0f 85 94 fe ff ff    	jne    743 <printf+0x26>
    }
  }
}
 8af:	90                   	nop
 8b0:	90                   	nop
 8b1:	c9                   	leave  
 8b2:	c3                   	ret    

000008b3 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 8b3:	f3 0f 1e fb          	endbr32 
 8b7:	55                   	push   %ebp
 8b8:	89 e5                	mov    %esp,%ebp
 8ba:	83 ec 10             	sub    $0x10,%esp
  Header *bp, *p;

  bp = (Header*)ap - 1;
 8bd:	8b 45 08             	mov    0x8(%ebp),%eax
 8c0:	83 e8 08             	sub    $0x8,%eax
 8c3:	89 45 f8             	mov    %eax,-0x8(%ebp)
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 8c6:	a1 58 0e 00 00       	mov    0xe58,%eax
 8cb:	89 45 fc             	mov    %eax,-0x4(%ebp)
 8ce:	eb 24                	jmp    8f4 <free+0x41>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 8d0:	8b 45 fc             	mov    -0x4(%ebp),%eax
 8d3:	8b 00                	mov    (%eax),%eax
 8d5:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 8d8:	72 12                	jb     8ec <free+0x39>
 8da:	8b 45 f8             	mov    -0x8(%ebp),%eax
 8dd:	3b 45 fc             	cmp    -0x4(%ebp),%eax
 8e0:	77 24                	ja     906 <free+0x53>
 8e2:	8b 45 fc             	mov    -0x4(%ebp),%eax
 8e5:	8b 00                	mov    (%eax),%eax
 8e7:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 8ea:	72 1a                	jb     906 <free+0x53>
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 8ec:	8b 45 fc             	mov    -0x4(%ebp),%eax
 8ef:	8b 00                	mov    (%eax),%eax
 8f1:	89 45 fc             	mov    %eax,-0x4(%ebp)
 8f4:	8b 45 f8             	mov    -0x8(%ebp),%eax
 8f7:	3b 45 fc             	cmp    -0x4(%ebp),%eax
 8fa:	76 d4                	jbe    8d0 <free+0x1d>
 8fc:	8b 45 fc             	mov    -0x4(%ebp),%eax
 8ff:	8b 00                	mov    (%eax),%eax
 901:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 904:	73 ca                	jae    8d0 <free+0x1d>
      break;
  if(bp + bp->s.size == p->s.ptr){
 906:	8b 45 f8             	mov    -0x8(%ebp),%eax
 909:	8b 40 04             	mov    0x4(%eax),%eax
 90c:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 913:	8b 45 f8             	mov    -0x8(%ebp),%eax
 916:	01 c2                	add    %eax,%edx
 918:	8b 45 fc             	mov    -0x4(%ebp),%eax
 91b:	8b 00                	mov    (%eax),%eax
 91d:	39 c2                	cmp    %eax,%edx
 91f:	75 24                	jne    945 <free+0x92>
    bp->s.size += p->s.ptr->s.size;
 921:	8b 45 f8             	mov    -0x8(%ebp),%eax
 924:	8b 50 04             	mov    0x4(%eax),%edx
 927:	8b 45 fc             	mov    -0x4(%ebp),%eax
 92a:	8b 00                	mov    (%eax),%eax
 92c:	8b 40 04             	mov    0x4(%eax),%eax
 92f:	01 c2                	add    %eax,%edx
 931:	8b 45 f8             	mov    -0x8(%ebp),%eax
 934:	89 50 04             	mov    %edx,0x4(%eax)
    bp->s.ptr = p->s.ptr->s.ptr;
 937:	8b 45 fc             	mov    -0x4(%ebp),%eax
 93a:	8b 00                	mov    (%eax),%eax
 93c:	8b 10                	mov    (%eax),%edx
 93e:	8b 45 f8             	mov    -0x8(%ebp),%eax
 941:	89 10                	mov    %edx,(%eax)
 943:	eb 0a                	jmp    94f <free+0x9c>
  } else
    bp->s.ptr = p->s.ptr;
 945:	8b 45 fc             	mov    -0x4(%ebp),%eax
 948:	8b 10                	mov    (%eax),%edx
 94a:	8b 45 f8             	mov    -0x8(%ebp),%eax
 94d:	89 10                	mov    %edx,(%eax)
  if(p + p->s.size == bp){
 94f:	8b 45 fc             	mov    -0x4(%ebp),%eax
 952:	8b 40 04             	mov    0x4(%eax),%eax
 955:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 95c:	8b 45 fc             	mov    -0x4(%ebp),%eax
 95f:	01 d0                	add    %edx,%eax
 961:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 964:	75 20                	jne    986 <free+0xd3>
    p->s.size += bp->s.size;
 966:	8b 45 fc             	mov    -0x4(%ebp),%eax
 969:	8b 50 04             	mov    0x4(%eax),%edx
 96c:	8b 45 f8             	mov    -0x8(%ebp),%eax
 96f:	8b 40 04             	mov    0x4(%eax),%eax
 972:	01 c2                	add    %eax,%edx
 974:	8b 45 fc             	mov    -0x4(%ebp),%eax
 977:	89 50 04             	mov    %edx,0x4(%eax)
    p->s.ptr = bp->s.ptr;
 97a:	8b 45 f8             	mov    -0x8(%ebp),%eax
 97d:	8b 10                	mov    (%eax),%edx
 97f:	8b 45 fc             	mov    -0x4(%ebp),%eax
 982:	89 10                	mov    %edx,(%eax)
 984:	eb 08                	jmp    98e <free+0xdb>
  } else
    p->s.ptr = bp;
 986:	8b 45 fc             	mov    -0x4(%ebp),%eax
 989:	8b 55 f8             	mov    -0x8(%ebp),%edx
 98c:	89 10                	mov    %edx,(%eax)
  freep = p;
 98e:	8b 45 fc             	mov    -0x4(%ebp),%eax
 991:	a3 58 0e 00 00       	mov    %eax,0xe58
}
 996:	90                   	nop
 997:	c9                   	leave  
 998:	c3                   	ret    

00000999 <morecore>:

static Header*
morecore(uint nu)
{
 999:	f3 0f 1e fb          	endbr32 
 99d:	55                   	push   %ebp
 99e:	89 e5                	mov    %esp,%ebp
 9a0:	83 ec 18             	sub    $0x18,%esp
  char *p;
  Header *hp;

  if(nu < 4096)
 9a3:	81 7d 08 ff 0f 00 00 	cmpl   $0xfff,0x8(%ebp)
 9aa:	77 07                	ja     9b3 <morecore+0x1a>
    nu = 4096;
 9ac:	c7 45 08 00 10 00 00 	movl   $0x1000,0x8(%ebp)
  p = sbrk(nu * sizeof(Header));
 9b3:	8b 45 08             	mov    0x8(%ebp),%eax
 9b6:	c1 e0 03             	shl    $0x3,%eax
 9b9:	83 ec 0c             	sub    $0xc,%esp
 9bc:	50                   	push   %eax
 9bd:	e8 3f fc ff ff       	call   601 <sbrk>
 9c2:	83 c4 10             	add    $0x10,%esp
 9c5:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(p == (char*)-1)
 9c8:	83 7d f4 ff          	cmpl   $0xffffffff,-0xc(%ebp)
 9cc:	75 07                	jne    9d5 <morecore+0x3c>
    return 0;
 9ce:	b8 00 00 00 00       	mov    $0x0,%eax
 9d3:	eb 26                	jmp    9fb <morecore+0x62>
  hp = (Header*)p;
 9d5:	8b 45 f4             	mov    -0xc(%ebp),%eax
 9d8:	89 45 f0             	mov    %eax,-0x10(%ebp)
  hp->s.size = nu;
 9db:	8b 45 f0             	mov    -0x10(%ebp),%eax
 9de:	8b 55 08             	mov    0x8(%ebp),%edx
 9e1:	89 50 04             	mov    %edx,0x4(%eax)
  free((void*)(hp + 1));
 9e4:	8b 45 f0             	mov    -0x10(%ebp),%eax
 9e7:	83 c0 08             	add    $0x8,%eax
 9ea:	83 ec 0c             	sub    $0xc,%esp
 9ed:	50                   	push   %eax
 9ee:	e8 c0 fe ff ff       	call   8b3 <free>
 9f3:	83 c4 10             	add    $0x10,%esp
  return freep;
 9f6:	a1 58 0e 00 00       	mov    0xe58,%eax
}
 9fb:	c9                   	leave  
 9fc:	c3                   	ret    

000009fd <malloc>:

void*
malloc(uint nbytes)
{
 9fd:	f3 0f 1e fb          	endbr32 
 a01:	55                   	push   %ebp
 a02:	89 e5                	mov    %esp,%ebp
 a04:	83 ec 18             	sub    $0x18,%esp
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 a07:	8b 45 08             	mov    0x8(%ebp),%eax
 a0a:	83 c0 07             	add    $0x7,%eax
 a0d:	c1 e8 03             	shr    $0x3,%eax
 a10:	83 c0 01             	add    $0x1,%eax
 a13:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if((prevp = freep) == 0){
 a16:	a1 58 0e 00 00       	mov    0xe58,%eax
 a1b:	89 45 f0             	mov    %eax,-0x10(%ebp)
 a1e:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 a22:	75 23                	jne    a47 <malloc+0x4a>
    base.s.ptr = freep = prevp = &base;
 a24:	c7 45 f0 50 0e 00 00 	movl   $0xe50,-0x10(%ebp)
 a2b:	8b 45 f0             	mov    -0x10(%ebp),%eax
 a2e:	a3 58 0e 00 00       	mov    %eax,0xe58
 a33:	a1 58 0e 00 00       	mov    0xe58,%eax
 a38:	a3 50 0e 00 00       	mov    %eax,0xe50
    base.s.size = 0;
 a3d:	c7 05 54 0e 00 00 00 	movl   $0x0,0xe54
 a44:	00 00 00 
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 a47:	8b 45 f0             	mov    -0x10(%ebp),%eax
 a4a:	8b 00                	mov    (%eax),%eax
 a4c:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 a4f:	8b 45 f4             	mov    -0xc(%ebp),%eax
 a52:	8b 40 04             	mov    0x4(%eax),%eax
 a55:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 a58:	77 4d                	ja     aa7 <malloc+0xaa>
      if(p->s.size == nunits)
 a5a:	8b 45 f4             	mov    -0xc(%ebp),%eax
 a5d:	8b 40 04             	mov    0x4(%eax),%eax
 a60:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 a63:	75 0c                	jne    a71 <malloc+0x74>
        prevp->s.ptr = p->s.ptr;
 a65:	8b 45 f4             	mov    -0xc(%ebp),%eax
 a68:	8b 10                	mov    (%eax),%edx
 a6a:	8b 45 f0             	mov    -0x10(%ebp),%eax
 a6d:	89 10                	mov    %edx,(%eax)
 a6f:	eb 26                	jmp    a97 <malloc+0x9a>
      else {
        p->s.size -= nunits;
 a71:	8b 45 f4             	mov    -0xc(%ebp),%eax
 a74:	8b 40 04             	mov    0x4(%eax),%eax
 a77:	2b 45 ec             	sub    -0x14(%ebp),%eax
 a7a:	89 c2                	mov    %eax,%edx
 a7c:	8b 45 f4             	mov    -0xc(%ebp),%eax
 a7f:	89 50 04             	mov    %edx,0x4(%eax)
        p += p->s.size;
 a82:	8b 45 f4             	mov    -0xc(%ebp),%eax
 a85:	8b 40 04             	mov    0x4(%eax),%eax
 a88:	c1 e0 03             	shl    $0x3,%eax
 a8b:	01 45 f4             	add    %eax,-0xc(%ebp)
        p->s.size = nunits;
 a8e:	8b 45 f4             	mov    -0xc(%ebp),%eax
 a91:	8b 55 ec             	mov    -0x14(%ebp),%edx
 a94:	89 50 04             	mov    %edx,0x4(%eax)
      }
      freep = prevp;
 a97:	8b 45 f0             	mov    -0x10(%ebp),%eax
 a9a:	a3 58 0e 00 00       	mov    %eax,0xe58
      return (void*)(p + 1);
 a9f:	8b 45 f4             	mov    -0xc(%ebp),%eax
 aa2:	83 c0 08             	add    $0x8,%eax
 aa5:	eb 3b                	jmp    ae2 <malloc+0xe5>
    }
    if(p == freep)
 aa7:	a1 58 0e 00 00       	mov    0xe58,%eax
 aac:	39 45 f4             	cmp    %eax,-0xc(%ebp)
 aaf:	75 1e                	jne    acf <malloc+0xd2>
      if((p = morecore(nunits)) == 0)
 ab1:	83 ec 0c             	sub    $0xc,%esp
 ab4:	ff 75 ec             	pushl  -0x14(%ebp)
 ab7:	e8 dd fe ff ff       	call   999 <morecore>
 abc:	83 c4 10             	add    $0x10,%esp
 abf:	89 45 f4             	mov    %eax,-0xc(%ebp)
 ac2:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 ac6:	75 07                	jne    acf <malloc+0xd2>
        return 0;
 ac8:	b8 00 00 00 00       	mov    $0x0,%eax
 acd:	eb 13                	jmp    ae2 <malloc+0xe5>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 acf:	8b 45 f4             	mov    -0xc(%ebp),%eax
 ad2:	89 45 f0             	mov    %eax,-0x10(%ebp)
 ad5:	8b 45 f4             	mov    -0xc(%ebp),%eax
 ad8:	8b 00                	mov    (%eax),%eax
 ada:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 add:	e9 6d ff ff ff       	jmp    a4f <malloc+0x52>
  }
}
 ae2:	c9                   	leave  
 ae3:	c3                   	ret    
