
_test1:     file format elf32-i386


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

  ret = set_running_threshold(1000000);
  3c:	83 ec 0c             	sub    $0xc,%esp
  3f:	68 40 42 0f 00       	push   $0xf4240
  44:	e8 90 05 00 00       	call   5d9 <set_running_threshold>
  49:	83 c4 10             	add    $0x10,%esp
  4c:	89 45 e8             	mov    %eax,-0x18(%ebp)
  if (ret < 0)
  4f:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
  53:	79 17                	jns    6c <forktest+0x3d>
  {
    printf(1, "cannot set running threshold\n");
  55:	83 ec 08             	sub    $0x8,%esp
  58:	68 94 0a 00 00       	push   $0xa94
  5d:	6a 01                	push   $0x1
  5f:	e8 69 06 00 00       	call   6cd <printf>
  64:	83 c4 10             	add    $0x10,%esp
    exit();
  67:	e8 bd 04 00 00       	call   529 <exit>
  }
  ret = set_waiting_threshold(4);
  6c:	83 ec 0c             	sub    $0xc,%esp
  6f:	6a 04                	push   $0x4
  71:	e8 6b 05 00 00       	call   5e1 <set_waiting_threshold>
  76:	83 c4 10             	add    $0x10,%esp
  79:	89 45 e8             	mov    %eax,-0x18(%ebp)
    if (ret < 0)
  7c:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
  80:	79 17                	jns    99 <forktest+0x6a>
  {
    printf(1, "cannot set waiting threshold\n");
  82:	83 ec 08             	sub    $0x8,%esp
  85:	68 b2 0a 00 00       	push   $0xab2
  8a:	6a 01                	push   $0x1
  8c:	e8 3c 06 00 00       	call   6cd <printf>
  91:	83 c4 10             	add    $0x10,%esp
    exit();
  94:	e8 90 04 00 00       	call   529 <exit>
  }

  ret = pipe(fds1);
  99:	83 ec 0c             	sub    $0xc,%esp
  9c:	8d 45 d8             	lea    -0x28(%ebp),%eax
  9f:	50                   	push   %eax
  a0:	e8 94 04 00 00       	call   539 <pipe>
  a5:	83 c4 10             	add    $0x10,%esp
  a8:	89 45 e8             	mov    %eax,-0x18(%ebp)
  if ( ret < 0)
  ab:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
  af:	79 17                	jns    c8 <forktest+0x99>
  {
    printf(1, "cannot create a pipe\n");
  b1:	83 ec 08             	sub    $0x8,%esp
  b4:	68 d0 0a 00 00       	push   $0xad0
  b9:	6a 01                	push   $0x1
  bb:	e8 0d 06 00 00       	call   6cd <printf>
  c0:	83 c4 10             	add    $0x10,%esp
    exit();
  c3:	e8 61 04 00 00       	call   529 <exit>
  }

  pid1 = fork();
  c8:	e8 54 04 00 00       	call   521 <fork>
  cd:	89 45 e4             	mov    %eax,-0x1c(%ebp)
  if(pid1 < 0)
  d0:	83 7d e4 00          	cmpl   $0x0,-0x1c(%ebp)
  d4:	0f 88 ba 01 00 00    	js     294 <forktest+0x265>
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
  e7:	e8 65 04 00 00       	call   551 <close>
  ec:	83 c4 10             	add    $0x10,%esp
      read(fds1[0], buf, 1);
  ef:	8b 45 d8             	mov    -0x28(%ebp),%eax
  f2:	83 ec 04             	sub    $0x4,%esp
  f5:	6a 01                	push   $0x1
  f7:	8d 95 d0 fe ff ff    	lea    -0x130(%ebp),%edx
  fd:	52                   	push   %edx
  fe:	50                   	push   %eax
  ff:	e8 3d 04 00 00       	call   541 <read>
 104:	83 c4 10             	add    $0x10,%esp
      printf(1, "\nstart process A [%d]\n", getpid());
 107:	e8 9d 04 00 00       	call   5a9 <getpid>
 10c:	83 ec 04             	sub    $0x4,%esp
 10f:	50                   	push   %eax
 110:	68 e6 0a 00 00       	push   $0xae6
 115:	6a 01                	push   $0x1
 117:	e8 b1 05 00 00       	call   6cd <printf>
 11c:	83 c4 10             	add    $0x10,%esp

      for (i=0;i<50;i++)
 11f:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
 126:	eb 09                	jmp    131 <forktest+0x102>
      {
        //printf(1, "Program C[%d] %d\n", getpid(), i);
	    loop();
 128:	e8 d3 fe ff ff       	call   0 <loop>
      for (i=0;i<50;i++)
 12d:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
 131:	83 7d f4 31          	cmpl   $0x31,-0xc(%ebp)
 135:	7e f1                	jle    128 <forktest+0xf9>
 137:	e9 5c 01 00 00       	jmp    298 <forktest+0x269>
  }
  else
  {
    int pid2;
    int fds2[2];
    ret = pipe(fds2);
 13c:	83 ec 0c             	sub    $0xc,%esp
 13f:	8d 45 d0             	lea    -0x30(%ebp),%eax
 142:	50                   	push   %eax
 143:	e8 f1 03 00 00       	call   539 <pipe>
 148:	83 c4 10             	add    $0x10,%esp
 14b:	89 45 e8             	mov    %eax,-0x18(%ebp)

    ret = pipe(fds2);
 14e:	83 ec 0c             	sub    $0xc,%esp
 151:	8d 45 d0             	lea    -0x30(%ebp),%eax
 154:	50                   	push   %eax
 155:	e8 df 03 00 00       	call   539 <pipe>
 15a:	83 c4 10             	add    $0x10,%esp
 15d:	89 45 e8             	mov    %eax,-0x18(%ebp)
    if (ret < 0)
 160:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
 164:	79 12                	jns    178 <forktest+0x149>
    {
        printf(1, "cannot create the second pipe\n");
 166:	83 ec 08             	sub    $0x8,%esp
 169:	68 00 0b 00 00       	push   $0xb00
 16e:	6a 01                	push   $0x1
 170:	e8 58 05 00 00       	call   6cd <printf>
 175:	83 c4 10             	add    $0x10,%esp
    }

    pid2 = fork();
 178:	e8 a4 03 00 00       	call   521 <fork>
 17d:	89 45 e0             	mov    %eax,-0x20(%ebp)
    if(pid2 < 0)
 180:	83 7d e0 00          	cmpl   $0x0,-0x20(%ebp)
 184:	0f 88 0d 01 00 00    	js     297 <forktest+0x268>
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
 19b:	e8 b1 03 00 00       	call   551 <close>
 1a0:	83 c4 10             	add    $0x10,%esp
      close(fds2[1]);
 1a3:	8b 45 d4             	mov    -0x2c(%ebp),%eax
 1a6:	83 ec 0c             	sub    $0xc,%esp
 1a9:	50                   	push   %eax
 1aa:	e8 a2 03 00 00       	call   551 <close>
 1af:	83 c4 10             	add    $0x10,%esp
      //block here
      read(fds2[0], buf, 1);
 1b2:	8b 45 d0             	mov    -0x30(%ebp),%eax
 1b5:	83 ec 04             	sub    $0x4,%esp
 1b8:	6a 01                	push   $0x1
 1ba:	8d 95 d0 fe ff ff    	lea    -0x130(%ebp),%edx
 1c0:	52                   	push   %edx
 1c1:	50                   	push   %eax
 1c2:	e8 7a 03 00 00       	call   541 <read>
 1c7:	83 c4 10             	add    $0x10,%esp
      write(fds1[1], "Done", 5);
 1ca:	8b 45 dc             	mov    -0x24(%ebp),%eax
 1cd:	83 ec 04             	sub    $0x4,%esp
 1d0:	6a 05                	push   $0x5
 1d2:	68 1f 0b 00 00       	push   $0xb1f
 1d7:	50                   	push   %eax
 1d8:	e8 6c 03 00 00       	call   549 <write>
 1dd:	83 c4 10             	add    $0x10,%esp
      printf(1, "\nstart process B [%d]\n", getpid());
 1e0:	e8 c4 03 00 00       	call   5a9 <getpid>
 1e5:	83 ec 04             	sub    $0x4,%esp
 1e8:	50                   	push   %eax
 1e9:	68 24 0b 00 00       	push   $0xb24
 1ee:	6a 01                	push   $0x1
 1f0:	e8 d8 04 00 00       	call   6cd <printf>
 1f5:	83 c4 10             	add    $0x10,%esp

      for (i=0;i<50;i++)
 1f8:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
 1ff:	eb 09                	jmp    20a <forktest+0x1db>
      {
	    //printf(1, "Program B[%d] %d\n", getpid(), i);
        loop();
 201:	e8 fa fd ff ff       	call   0 <loop>
      for (i=0;i<50;i++)
 206:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
 20a:	83 7d f0 31          	cmpl   $0x31,-0x10(%ebp)
 20e:	7e f1                	jle    201 <forktest+0x1d2>
 210:	e9 83 00 00 00       	jmp    298 <forktest+0x269>
      }
    }
    else
    {
      int i;
      close(fds1[0]);
 215:	8b 45 d8             	mov    -0x28(%ebp),%eax
 218:	83 ec 0c             	sub    $0xc,%esp
 21b:	50                   	push   %eax
 21c:	e8 30 03 00 00       	call   551 <close>
 221:	83 c4 10             	add    $0x10,%esp
      close(fds1[1]);
 224:	8b 45 dc             	mov    -0x24(%ebp),%eax
 227:	83 ec 0c             	sub    $0xc,%esp
 22a:	50                   	push   %eax
 22b:	e8 21 03 00 00       	call   551 <close>
 230:	83 c4 10             	add    $0x10,%esp
      close(fds2[0]);
 233:	8b 45 d0             	mov    -0x30(%ebp),%eax
 236:	83 ec 0c             	sub    $0xc,%esp
 239:	50                   	push   %eax
 23a:	e8 12 03 00 00       	call   551 <close>
 23f:	83 c4 10             	add    $0x10,%esp
      write(fds2[1],"Done", 5);
 242:	8b 45 d4             	mov    -0x2c(%ebp),%eax
 245:	83 ec 04             	sub    $0x4,%esp
 248:	6a 05                	push   $0x5
 24a:	68 1f 0b 00 00       	push   $0xb1f
 24f:	50                   	push   %eax
 250:	e8 f4 02 00 00       	call   549 <write>
 255:	83 c4 10             	add    $0x10,%esp
      printf(1, "\nstart process C [%d]\n", getpid());
 258:	e8 4c 03 00 00       	call   5a9 <getpid>
 25d:	83 ec 04             	sub    $0x4,%esp
 260:	50                   	push   %eax
 261:	68 3b 0b 00 00       	push   $0xb3b
 266:	6a 01                	push   $0x1
 268:	e8 60 04 00 00       	call   6cd <printf>
 26d:	83 c4 10             	add    $0x10,%esp

      for (i=0;i<50;i++)
 270:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
 277:	eb 09                	jmp    282 <forktest+0x253>
      {
        //printf(1, "Program A[%d] %d\n", getpid(), i);
        loop();
 279:	e8 82 fd ff ff       	call   0 <loop>
      for (i=0;i<50;i++)
 27e:	83 45 ec 01          	addl   $0x1,-0x14(%ebp)
 282:	83 7d ec 31          	cmpl   $0x31,-0x14(%ebp)
 286:	7e f1                	jle    279 <forktest+0x24a>
      }
      wait();
 288:	e8 a4 02 00 00       	call   531 <wait>
      wait();
 28d:	e8 9f 02 00 00       	call   531 <wait>
 292:	eb 04                	jmp    298 <forktest+0x269>
    return;
 294:	90                   	nop
 295:	eb 01                	jmp    298 <forktest+0x269>
      return;
 297:	90                   	nop
    }
  }
}
 298:	c9                   	leave  
 299:	c3                   	ret    

0000029a <main>:

int
main(void)
{
 29a:	f3 0f 1e fb          	endbr32 
 29e:	55                   	push   %ebp
 29f:	89 e5                	mov    %esp,%ebp
 2a1:	83 e4 f0             	and    $0xfffffff0,%esp
  forktest();
 2a4:	e8 86 fd ff ff       	call   2f <forktest>
  exit();
 2a9:	e8 7b 02 00 00       	call   529 <exit>

000002ae <stosb>:
               "cc");
}

static inline void
stosb(void *addr, int data, int cnt)
{
 2ae:	55                   	push   %ebp
 2af:	89 e5                	mov    %esp,%ebp
 2b1:	57                   	push   %edi
 2b2:	53                   	push   %ebx
  asm volatile("cld; rep stosb" :
 2b3:	8b 4d 08             	mov    0x8(%ebp),%ecx
 2b6:	8b 55 10             	mov    0x10(%ebp),%edx
 2b9:	8b 45 0c             	mov    0xc(%ebp),%eax
 2bc:	89 cb                	mov    %ecx,%ebx
 2be:	89 df                	mov    %ebx,%edi
 2c0:	89 d1                	mov    %edx,%ecx
 2c2:	fc                   	cld    
 2c3:	f3 aa                	rep stos %al,%es:(%edi)
 2c5:	89 ca                	mov    %ecx,%edx
 2c7:	89 fb                	mov    %edi,%ebx
 2c9:	89 5d 08             	mov    %ebx,0x8(%ebp)
 2cc:	89 55 10             	mov    %edx,0x10(%ebp)
               "=D" (addr), "=c" (cnt) :
               "0" (addr), "1" (cnt), "a" (data) :
               "memory", "cc");
}
 2cf:	90                   	nop
 2d0:	5b                   	pop    %ebx
 2d1:	5f                   	pop    %edi
 2d2:	5d                   	pop    %ebp
 2d3:	c3                   	ret    

000002d4 <strcpy>:
#include "user.h"
#include "x86.h"

char*
strcpy(char *s, char *t)
{
 2d4:	f3 0f 1e fb          	endbr32 
 2d8:	55                   	push   %ebp
 2d9:	89 e5                	mov    %esp,%ebp
 2db:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
 2de:	8b 45 08             	mov    0x8(%ebp),%eax
 2e1:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while((*s++ = *t++) != 0)
 2e4:	90                   	nop
 2e5:	8b 55 0c             	mov    0xc(%ebp),%edx
 2e8:	8d 42 01             	lea    0x1(%edx),%eax
 2eb:	89 45 0c             	mov    %eax,0xc(%ebp)
 2ee:	8b 45 08             	mov    0x8(%ebp),%eax
 2f1:	8d 48 01             	lea    0x1(%eax),%ecx
 2f4:	89 4d 08             	mov    %ecx,0x8(%ebp)
 2f7:	0f b6 12             	movzbl (%edx),%edx
 2fa:	88 10                	mov    %dl,(%eax)
 2fc:	0f b6 00             	movzbl (%eax),%eax
 2ff:	84 c0                	test   %al,%al
 301:	75 e2                	jne    2e5 <strcpy+0x11>
    ;
  return os;
 303:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 306:	c9                   	leave  
 307:	c3                   	ret    

00000308 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 308:	f3 0f 1e fb          	endbr32 
 30c:	55                   	push   %ebp
 30d:	89 e5                	mov    %esp,%ebp
  while(*p && *p == *q)
 30f:	eb 08                	jmp    319 <strcmp+0x11>
    p++, q++;
 311:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 315:	83 45 0c 01          	addl   $0x1,0xc(%ebp)
  while(*p && *p == *q)
 319:	8b 45 08             	mov    0x8(%ebp),%eax
 31c:	0f b6 00             	movzbl (%eax),%eax
 31f:	84 c0                	test   %al,%al
 321:	74 10                	je     333 <strcmp+0x2b>
 323:	8b 45 08             	mov    0x8(%ebp),%eax
 326:	0f b6 10             	movzbl (%eax),%edx
 329:	8b 45 0c             	mov    0xc(%ebp),%eax
 32c:	0f b6 00             	movzbl (%eax),%eax
 32f:	38 c2                	cmp    %al,%dl
 331:	74 de                	je     311 <strcmp+0x9>
  return (uchar)*p - (uchar)*q;
 333:	8b 45 08             	mov    0x8(%ebp),%eax
 336:	0f b6 00             	movzbl (%eax),%eax
 339:	0f b6 d0             	movzbl %al,%edx
 33c:	8b 45 0c             	mov    0xc(%ebp),%eax
 33f:	0f b6 00             	movzbl (%eax),%eax
 342:	0f b6 c0             	movzbl %al,%eax
 345:	29 c2                	sub    %eax,%edx
 347:	89 d0                	mov    %edx,%eax
}
 349:	5d                   	pop    %ebp
 34a:	c3                   	ret    

0000034b <strlen>:

uint
strlen(char *s)
{
 34b:	f3 0f 1e fb          	endbr32 
 34f:	55                   	push   %ebp
 350:	89 e5                	mov    %esp,%ebp
 352:	83 ec 10             	sub    $0x10,%esp
  int n;

  for(n = 0; s[n]; n++)
 355:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
 35c:	eb 04                	jmp    362 <strlen+0x17>
 35e:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
 362:	8b 55 fc             	mov    -0x4(%ebp),%edx
 365:	8b 45 08             	mov    0x8(%ebp),%eax
 368:	01 d0                	add    %edx,%eax
 36a:	0f b6 00             	movzbl (%eax),%eax
 36d:	84 c0                	test   %al,%al
 36f:	75 ed                	jne    35e <strlen+0x13>
    ;
  return n;
 371:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 374:	c9                   	leave  
 375:	c3                   	ret    

00000376 <memset>:

void*
memset(void *dst, int c, uint n)
{
 376:	f3 0f 1e fb          	endbr32 
 37a:	55                   	push   %ebp
 37b:	89 e5                	mov    %esp,%ebp
  stosb(dst, c, n);
 37d:	8b 45 10             	mov    0x10(%ebp),%eax
 380:	50                   	push   %eax
 381:	ff 75 0c             	pushl  0xc(%ebp)
 384:	ff 75 08             	pushl  0x8(%ebp)
 387:	e8 22 ff ff ff       	call   2ae <stosb>
 38c:	83 c4 0c             	add    $0xc,%esp
  return dst;
 38f:	8b 45 08             	mov    0x8(%ebp),%eax
}
 392:	c9                   	leave  
 393:	c3                   	ret    

00000394 <strchr>:

char*
strchr(const char *s, char c)
{
 394:	f3 0f 1e fb          	endbr32 
 398:	55                   	push   %ebp
 399:	89 e5                	mov    %esp,%ebp
 39b:	83 ec 04             	sub    $0x4,%esp
 39e:	8b 45 0c             	mov    0xc(%ebp),%eax
 3a1:	88 45 fc             	mov    %al,-0x4(%ebp)
  for(; *s; s++)
 3a4:	eb 14                	jmp    3ba <strchr+0x26>
    if(*s == c)
 3a6:	8b 45 08             	mov    0x8(%ebp),%eax
 3a9:	0f b6 00             	movzbl (%eax),%eax
 3ac:	38 45 fc             	cmp    %al,-0x4(%ebp)
 3af:	75 05                	jne    3b6 <strchr+0x22>
      return (char*)s;
 3b1:	8b 45 08             	mov    0x8(%ebp),%eax
 3b4:	eb 13                	jmp    3c9 <strchr+0x35>
  for(; *s; s++)
 3b6:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 3ba:	8b 45 08             	mov    0x8(%ebp),%eax
 3bd:	0f b6 00             	movzbl (%eax),%eax
 3c0:	84 c0                	test   %al,%al
 3c2:	75 e2                	jne    3a6 <strchr+0x12>
  return 0;
 3c4:	b8 00 00 00 00       	mov    $0x0,%eax
}
 3c9:	c9                   	leave  
 3ca:	c3                   	ret    

000003cb <gets>:

char*
gets(char *buf, int max)
{
 3cb:	f3 0f 1e fb          	endbr32 
 3cf:	55                   	push   %ebp
 3d0:	89 e5                	mov    %esp,%ebp
 3d2:	83 ec 18             	sub    $0x18,%esp
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 3d5:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
 3dc:	eb 42                	jmp    420 <gets+0x55>
    cc = read(0, &c, 1);
 3de:	83 ec 04             	sub    $0x4,%esp
 3e1:	6a 01                	push   $0x1
 3e3:	8d 45 ef             	lea    -0x11(%ebp),%eax
 3e6:	50                   	push   %eax
 3e7:	6a 00                	push   $0x0
 3e9:	e8 53 01 00 00       	call   541 <read>
 3ee:	83 c4 10             	add    $0x10,%esp
 3f1:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(cc < 1)
 3f4:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 3f8:	7e 33                	jle    42d <gets+0x62>
      break;
    buf[i++] = c;
 3fa:	8b 45 f4             	mov    -0xc(%ebp),%eax
 3fd:	8d 50 01             	lea    0x1(%eax),%edx
 400:	89 55 f4             	mov    %edx,-0xc(%ebp)
 403:	89 c2                	mov    %eax,%edx
 405:	8b 45 08             	mov    0x8(%ebp),%eax
 408:	01 c2                	add    %eax,%edx
 40a:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 40e:	88 02                	mov    %al,(%edx)
    if(c == '\n' || c == '\r')
 410:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 414:	3c 0a                	cmp    $0xa,%al
 416:	74 16                	je     42e <gets+0x63>
 418:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 41c:	3c 0d                	cmp    $0xd,%al
 41e:	74 0e                	je     42e <gets+0x63>
  for(i=0; i+1 < max; ){
 420:	8b 45 f4             	mov    -0xc(%ebp),%eax
 423:	83 c0 01             	add    $0x1,%eax
 426:	39 45 0c             	cmp    %eax,0xc(%ebp)
 429:	7f b3                	jg     3de <gets+0x13>
 42b:	eb 01                	jmp    42e <gets+0x63>
      break;
 42d:	90                   	nop
      break;
  }
  buf[i] = '\0';
 42e:	8b 55 f4             	mov    -0xc(%ebp),%edx
 431:	8b 45 08             	mov    0x8(%ebp),%eax
 434:	01 d0                	add    %edx,%eax
 436:	c6 00 00             	movb   $0x0,(%eax)
  return buf;
 439:	8b 45 08             	mov    0x8(%ebp),%eax
}
 43c:	c9                   	leave  
 43d:	c3                   	ret    

0000043e <stat>:

int
stat(char *n, struct stat *st)
{
 43e:	f3 0f 1e fb          	endbr32 
 442:	55                   	push   %ebp
 443:	89 e5                	mov    %esp,%ebp
 445:	83 ec 18             	sub    $0x18,%esp
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 448:	83 ec 08             	sub    $0x8,%esp
 44b:	6a 00                	push   $0x0
 44d:	ff 75 08             	pushl  0x8(%ebp)
 450:	e8 14 01 00 00       	call   569 <open>
 455:	83 c4 10             	add    $0x10,%esp
 458:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(fd < 0)
 45b:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 45f:	79 07                	jns    468 <stat+0x2a>
    return -1;
 461:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
 466:	eb 25                	jmp    48d <stat+0x4f>
  r = fstat(fd, st);
 468:	83 ec 08             	sub    $0x8,%esp
 46b:	ff 75 0c             	pushl  0xc(%ebp)
 46e:	ff 75 f4             	pushl  -0xc(%ebp)
 471:	e8 0b 01 00 00       	call   581 <fstat>
 476:	83 c4 10             	add    $0x10,%esp
 479:	89 45 f0             	mov    %eax,-0x10(%ebp)
  close(fd);
 47c:	83 ec 0c             	sub    $0xc,%esp
 47f:	ff 75 f4             	pushl  -0xc(%ebp)
 482:	e8 ca 00 00 00       	call   551 <close>
 487:	83 c4 10             	add    $0x10,%esp
  return r;
 48a:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
 48d:	c9                   	leave  
 48e:	c3                   	ret    

0000048f <atoi>:

int
atoi(const char *s)
{
 48f:	f3 0f 1e fb          	endbr32 
 493:	55                   	push   %ebp
 494:	89 e5                	mov    %esp,%ebp
 496:	83 ec 10             	sub    $0x10,%esp
  int n;

  n = 0;
 499:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 4a0:	eb 25                	jmp    4c7 <atoi+0x38>
    n = n*10 + *s++ - '0';
 4a2:	8b 55 fc             	mov    -0x4(%ebp),%edx
 4a5:	89 d0                	mov    %edx,%eax
 4a7:	c1 e0 02             	shl    $0x2,%eax
 4aa:	01 d0                	add    %edx,%eax
 4ac:	01 c0                	add    %eax,%eax
 4ae:	89 c1                	mov    %eax,%ecx
 4b0:	8b 45 08             	mov    0x8(%ebp),%eax
 4b3:	8d 50 01             	lea    0x1(%eax),%edx
 4b6:	89 55 08             	mov    %edx,0x8(%ebp)
 4b9:	0f b6 00             	movzbl (%eax),%eax
 4bc:	0f be c0             	movsbl %al,%eax
 4bf:	01 c8                	add    %ecx,%eax
 4c1:	83 e8 30             	sub    $0x30,%eax
 4c4:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 4c7:	8b 45 08             	mov    0x8(%ebp),%eax
 4ca:	0f b6 00             	movzbl (%eax),%eax
 4cd:	3c 2f                	cmp    $0x2f,%al
 4cf:	7e 0a                	jle    4db <atoi+0x4c>
 4d1:	8b 45 08             	mov    0x8(%ebp),%eax
 4d4:	0f b6 00             	movzbl (%eax),%eax
 4d7:	3c 39                	cmp    $0x39,%al
 4d9:	7e c7                	jle    4a2 <atoi+0x13>
  return n;
 4db:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 4de:	c9                   	leave  
 4df:	c3                   	ret    

000004e0 <memmove>:

void*
memmove(void *vdst, void *vsrc, int n)
{
 4e0:	f3 0f 1e fb          	endbr32 
 4e4:	55                   	push   %ebp
 4e5:	89 e5                	mov    %esp,%ebp
 4e7:	83 ec 10             	sub    $0x10,%esp
  char *dst, *src;
  
  dst = vdst;
 4ea:	8b 45 08             	mov    0x8(%ebp),%eax
 4ed:	89 45 fc             	mov    %eax,-0x4(%ebp)
  src = vsrc;
 4f0:	8b 45 0c             	mov    0xc(%ebp),%eax
 4f3:	89 45 f8             	mov    %eax,-0x8(%ebp)
  while(n-- > 0)
 4f6:	eb 17                	jmp    50f <memmove+0x2f>
    *dst++ = *src++;
 4f8:	8b 55 f8             	mov    -0x8(%ebp),%edx
 4fb:	8d 42 01             	lea    0x1(%edx),%eax
 4fe:	89 45 f8             	mov    %eax,-0x8(%ebp)
 501:	8b 45 fc             	mov    -0x4(%ebp),%eax
 504:	8d 48 01             	lea    0x1(%eax),%ecx
 507:	89 4d fc             	mov    %ecx,-0x4(%ebp)
 50a:	0f b6 12             	movzbl (%edx),%edx
 50d:	88 10                	mov    %dl,(%eax)
  while(n-- > 0)
 50f:	8b 45 10             	mov    0x10(%ebp),%eax
 512:	8d 50 ff             	lea    -0x1(%eax),%edx
 515:	89 55 10             	mov    %edx,0x10(%ebp)
 518:	85 c0                	test   %eax,%eax
 51a:	7f dc                	jg     4f8 <memmove+0x18>
  return vdst;
 51c:	8b 45 08             	mov    0x8(%ebp),%eax
}
 51f:	c9                   	leave  
 520:	c3                   	ret    

00000521 <fork>:
  name: \
    movl $SYS_ ## name, %eax; \
    int $T_SYSCALL; \
    ret

SYSCALL(fork)
 521:	b8 01 00 00 00       	mov    $0x1,%eax
 526:	cd 40                	int    $0x40
 528:	c3                   	ret    

00000529 <exit>:
SYSCALL(exit)
 529:	b8 02 00 00 00       	mov    $0x2,%eax
 52e:	cd 40                	int    $0x40
 530:	c3                   	ret    

00000531 <wait>:
SYSCALL(wait)
 531:	b8 03 00 00 00       	mov    $0x3,%eax
 536:	cd 40                	int    $0x40
 538:	c3                   	ret    

00000539 <pipe>:
SYSCALL(pipe)
 539:	b8 04 00 00 00       	mov    $0x4,%eax
 53e:	cd 40                	int    $0x40
 540:	c3                   	ret    

00000541 <read>:
SYSCALL(read)
 541:	b8 05 00 00 00       	mov    $0x5,%eax
 546:	cd 40                	int    $0x40
 548:	c3                   	ret    

00000549 <write>:
SYSCALL(write)
 549:	b8 10 00 00 00       	mov    $0x10,%eax
 54e:	cd 40                	int    $0x40
 550:	c3                   	ret    

00000551 <close>:
SYSCALL(close)
 551:	b8 15 00 00 00       	mov    $0x15,%eax
 556:	cd 40                	int    $0x40
 558:	c3                   	ret    

00000559 <kill>:
SYSCALL(kill)
 559:	b8 06 00 00 00       	mov    $0x6,%eax
 55e:	cd 40                	int    $0x40
 560:	c3                   	ret    

00000561 <exec>:
SYSCALL(exec)
 561:	b8 07 00 00 00       	mov    $0x7,%eax
 566:	cd 40                	int    $0x40
 568:	c3                   	ret    

00000569 <open>:
SYSCALL(open)
 569:	b8 0f 00 00 00       	mov    $0xf,%eax
 56e:	cd 40                	int    $0x40
 570:	c3                   	ret    

00000571 <mknod>:
SYSCALL(mknod)
 571:	b8 11 00 00 00       	mov    $0x11,%eax
 576:	cd 40                	int    $0x40
 578:	c3                   	ret    

00000579 <unlink>:
SYSCALL(unlink)
 579:	b8 12 00 00 00       	mov    $0x12,%eax
 57e:	cd 40                	int    $0x40
 580:	c3                   	ret    

00000581 <fstat>:
SYSCALL(fstat)
 581:	b8 08 00 00 00       	mov    $0x8,%eax
 586:	cd 40                	int    $0x40
 588:	c3                   	ret    

00000589 <link>:
SYSCALL(link)
 589:	b8 13 00 00 00       	mov    $0x13,%eax
 58e:	cd 40                	int    $0x40
 590:	c3                   	ret    

00000591 <mkdir>:
SYSCALL(mkdir)
 591:	b8 14 00 00 00       	mov    $0x14,%eax
 596:	cd 40                	int    $0x40
 598:	c3                   	ret    

00000599 <chdir>:
SYSCALL(chdir)
 599:	b8 09 00 00 00       	mov    $0x9,%eax
 59e:	cd 40                	int    $0x40
 5a0:	c3                   	ret    

000005a1 <dup>:
SYSCALL(dup)
 5a1:	b8 0a 00 00 00       	mov    $0xa,%eax
 5a6:	cd 40                	int    $0x40
 5a8:	c3                   	ret    

000005a9 <getpid>:
SYSCALL(getpid)
 5a9:	b8 0b 00 00 00       	mov    $0xb,%eax
 5ae:	cd 40                	int    $0x40
 5b0:	c3                   	ret    

000005b1 <sbrk>:
SYSCALL(sbrk)
 5b1:	b8 0c 00 00 00       	mov    $0xc,%eax
 5b6:	cd 40                	int    $0x40
 5b8:	c3                   	ret    

000005b9 <sleep>:
SYSCALL(sleep)
 5b9:	b8 0d 00 00 00       	mov    $0xd,%eax
 5be:	cd 40                	int    $0x40
 5c0:	c3                   	ret    

000005c1 <uptime>:
SYSCALL(uptime)
 5c1:	b8 0e 00 00 00       	mov    $0xe,%eax
 5c6:	cd 40                	int    $0x40
 5c8:	c3                   	ret    

000005c9 <shutdown>:
SYSCALL(shutdown)
 5c9:	b8 16 00 00 00       	mov    $0x16,%eax
 5ce:	cd 40                	int    $0x40
 5d0:	c3                   	ret    

000005d1 <enable_sched_trace>:
// CPS3250
SYSCALL(enable_sched_trace)
 5d1:	b8 17 00 00 00       	mov    $0x17,%eax
 5d6:	cd 40                	int    $0x40
 5d8:	c3                   	ret    

000005d9 <set_running_threshold>:
SYSCALL(set_running_threshold)
 5d9:	b8 18 00 00 00       	mov    $0x18,%eax
 5de:	cd 40                	int    $0x40
 5e0:	c3                   	ret    

000005e1 <set_waiting_threshold>:
SYSCALL(set_waiting_threshold)
 5e1:	b8 19 00 00 00       	mov    $0x19,%eax
 5e6:	cd 40                	int    $0x40
 5e8:	c3                   	ret    

000005e9 <set_rr_binding>:
 5e9:	b8 1a 00 00 00       	mov    $0x1a,%eax
 5ee:	cd 40                	int    $0x40
 5f0:	c3                   	ret    

000005f1 <putc>:
#include "stat.h"
#include "user.h"

static void
putc(int fd, char c)
{
 5f1:	f3 0f 1e fb          	endbr32 
 5f5:	55                   	push   %ebp
 5f6:	89 e5                	mov    %esp,%ebp
 5f8:	83 ec 18             	sub    $0x18,%esp
 5fb:	8b 45 0c             	mov    0xc(%ebp),%eax
 5fe:	88 45 f4             	mov    %al,-0xc(%ebp)
  write(fd, &c, 1);
 601:	83 ec 04             	sub    $0x4,%esp
 604:	6a 01                	push   $0x1
 606:	8d 45 f4             	lea    -0xc(%ebp),%eax
 609:	50                   	push   %eax
 60a:	ff 75 08             	pushl  0x8(%ebp)
 60d:	e8 37 ff ff ff       	call   549 <write>
 612:	83 c4 10             	add    $0x10,%esp
}
 615:	90                   	nop
 616:	c9                   	leave  
 617:	c3                   	ret    

00000618 <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 618:	f3 0f 1e fb          	endbr32 
 61c:	55                   	push   %ebp
 61d:	89 e5                	mov    %esp,%ebp
 61f:	83 ec 28             	sub    $0x28,%esp
  static char digits[] = "0123456789ABCDEF";
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
 622:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  if(sgn && xx < 0){
 629:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
 62d:	74 17                	je     646 <printint+0x2e>
 62f:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
 633:	79 11                	jns    646 <printint+0x2e>
    neg = 1;
 635:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
    x = -xx;
 63c:	8b 45 0c             	mov    0xc(%ebp),%eax
 63f:	f7 d8                	neg    %eax
 641:	89 45 ec             	mov    %eax,-0x14(%ebp)
 644:	eb 06                	jmp    64c <printint+0x34>
  } else {
    x = xx;
 646:	8b 45 0c             	mov    0xc(%ebp),%eax
 649:	89 45 ec             	mov    %eax,-0x14(%ebp)
  }

  i = 0;
 64c:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  do{
    buf[i++] = digits[x % base];
 653:	8b 4d 10             	mov    0x10(%ebp),%ecx
 656:	8b 45 ec             	mov    -0x14(%ebp),%eax
 659:	ba 00 00 00 00       	mov    $0x0,%edx
 65e:	f7 f1                	div    %ecx
 660:	89 d1                	mov    %edx,%ecx
 662:	8b 45 f4             	mov    -0xc(%ebp),%eax
 665:	8d 50 01             	lea    0x1(%eax),%edx
 668:	89 55 f4             	mov    %edx,-0xc(%ebp)
 66b:	0f b6 91 d8 0d 00 00 	movzbl 0xdd8(%ecx),%edx
 672:	88 54 05 dc          	mov    %dl,-0x24(%ebp,%eax,1)
  }while((x /= base) != 0);
 676:	8b 4d 10             	mov    0x10(%ebp),%ecx
 679:	8b 45 ec             	mov    -0x14(%ebp),%eax
 67c:	ba 00 00 00 00       	mov    $0x0,%edx
 681:	f7 f1                	div    %ecx
 683:	89 45 ec             	mov    %eax,-0x14(%ebp)
 686:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 68a:	75 c7                	jne    653 <printint+0x3b>
  if(neg)
 68c:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 690:	74 2d                	je     6bf <printint+0xa7>
    buf[i++] = '-';
 692:	8b 45 f4             	mov    -0xc(%ebp),%eax
 695:	8d 50 01             	lea    0x1(%eax),%edx
 698:	89 55 f4             	mov    %edx,-0xc(%ebp)
 69b:	c6 44 05 dc 2d       	movb   $0x2d,-0x24(%ebp,%eax,1)

  while(--i >= 0)
 6a0:	eb 1d                	jmp    6bf <printint+0xa7>
    putc(fd, buf[i]);
 6a2:	8d 55 dc             	lea    -0x24(%ebp),%edx
 6a5:	8b 45 f4             	mov    -0xc(%ebp),%eax
 6a8:	01 d0                	add    %edx,%eax
 6aa:	0f b6 00             	movzbl (%eax),%eax
 6ad:	0f be c0             	movsbl %al,%eax
 6b0:	83 ec 08             	sub    $0x8,%esp
 6b3:	50                   	push   %eax
 6b4:	ff 75 08             	pushl  0x8(%ebp)
 6b7:	e8 35 ff ff ff       	call   5f1 <putc>
 6bc:	83 c4 10             	add    $0x10,%esp
  while(--i >= 0)
 6bf:	83 6d f4 01          	subl   $0x1,-0xc(%ebp)
 6c3:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 6c7:	79 d9                	jns    6a2 <printint+0x8a>
}
 6c9:	90                   	nop
 6ca:	90                   	nop
 6cb:	c9                   	leave  
 6cc:	c3                   	ret    

000006cd <printf>:

// Print to the given fd. Only understands %d, %x, %p, %s.
void
printf(int fd, char *fmt, ...)
{
 6cd:	f3 0f 1e fb          	endbr32 
 6d1:	55                   	push   %ebp
 6d2:	89 e5                	mov    %esp,%ebp
 6d4:	83 ec 28             	sub    $0x28,%esp
  char *s;
  int c, i, state;
  uint *ap;

  state = 0;
 6d7:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  ap = (uint*)(void*)&fmt + 1;
 6de:	8d 45 0c             	lea    0xc(%ebp),%eax
 6e1:	83 c0 04             	add    $0x4,%eax
 6e4:	89 45 e8             	mov    %eax,-0x18(%ebp)
  for(i = 0; fmt[i]; i++){
 6e7:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
 6ee:	e9 59 01 00 00       	jmp    84c <printf+0x17f>
    c = fmt[i] & 0xff;
 6f3:	8b 55 0c             	mov    0xc(%ebp),%edx
 6f6:	8b 45 f0             	mov    -0x10(%ebp),%eax
 6f9:	01 d0                	add    %edx,%eax
 6fb:	0f b6 00             	movzbl (%eax),%eax
 6fe:	0f be c0             	movsbl %al,%eax
 701:	25 ff 00 00 00       	and    $0xff,%eax
 706:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(state == 0){
 709:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 70d:	75 2c                	jne    73b <printf+0x6e>
      if(c == '%'){
 70f:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 713:	75 0c                	jne    721 <printf+0x54>
        state = '%';
 715:	c7 45 ec 25 00 00 00 	movl   $0x25,-0x14(%ebp)
 71c:	e9 27 01 00 00       	jmp    848 <printf+0x17b>
      } else {
        putc(fd, c);
 721:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 724:	0f be c0             	movsbl %al,%eax
 727:	83 ec 08             	sub    $0x8,%esp
 72a:	50                   	push   %eax
 72b:	ff 75 08             	pushl  0x8(%ebp)
 72e:	e8 be fe ff ff       	call   5f1 <putc>
 733:	83 c4 10             	add    $0x10,%esp
 736:	e9 0d 01 00 00       	jmp    848 <printf+0x17b>
      }
    } else if(state == '%'){
 73b:	83 7d ec 25          	cmpl   $0x25,-0x14(%ebp)
 73f:	0f 85 03 01 00 00    	jne    848 <printf+0x17b>
      if(c == 'd'){
 745:	83 7d e4 64          	cmpl   $0x64,-0x1c(%ebp)
 749:	75 1e                	jne    769 <printf+0x9c>
        printint(fd, *ap, 10, 1);
 74b:	8b 45 e8             	mov    -0x18(%ebp),%eax
 74e:	8b 00                	mov    (%eax),%eax
 750:	6a 01                	push   $0x1
 752:	6a 0a                	push   $0xa
 754:	50                   	push   %eax
 755:	ff 75 08             	pushl  0x8(%ebp)
 758:	e8 bb fe ff ff       	call   618 <printint>
 75d:	83 c4 10             	add    $0x10,%esp
        ap++;
 760:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 764:	e9 d8 00 00 00       	jmp    841 <printf+0x174>
      } else if(c == 'x' || c == 'p'){
 769:	83 7d e4 78          	cmpl   $0x78,-0x1c(%ebp)
 76d:	74 06                	je     775 <printf+0xa8>
 76f:	83 7d e4 70          	cmpl   $0x70,-0x1c(%ebp)
 773:	75 1e                	jne    793 <printf+0xc6>
        printint(fd, *ap, 16, 0);
 775:	8b 45 e8             	mov    -0x18(%ebp),%eax
 778:	8b 00                	mov    (%eax),%eax
 77a:	6a 00                	push   $0x0
 77c:	6a 10                	push   $0x10
 77e:	50                   	push   %eax
 77f:	ff 75 08             	pushl  0x8(%ebp)
 782:	e8 91 fe ff ff       	call   618 <printint>
 787:	83 c4 10             	add    $0x10,%esp
        ap++;
 78a:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 78e:	e9 ae 00 00 00       	jmp    841 <printf+0x174>
      } else if(c == 's'){
 793:	83 7d e4 73          	cmpl   $0x73,-0x1c(%ebp)
 797:	75 43                	jne    7dc <printf+0x10f>
        s = (char*)*ap;
 799:	8b 45 e8             	mov    -0x18(%ebp),%eax
 79c:	8b 00                	mov    (%eax),%eax
 79e:	89 45 f4             	mov    %eax,-0xc(%ebp)
        ap++;
 7a1:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
        if(s == 0)
 7a5:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 7a9:	75 25                	jne    7d0 <printf+0x103>
          s = "(null)";
 7ab:	c7 45 f4 52 0b 00 00 	movl   $0xb52,-0xc(%ebp)
        while(*s != 0){
 7b2:	eb 1c                	jmp    7d0 <printf+0x103>
          putc(fd, *s);
 7b4:	8b 45 f4             	mov    -0xc(%ebp),%eax
 7b7:	0f b6 00             	movzbl (%eax),%eax
 7ba:	0f be c0             	movsbl %al,%eax
 7bd:	83 ec 08             	sub    $0x8,%esp
 7c0:	50                   	push   %eax
 7c1:	ff 75 08             	pushl  0x8(%ebp)
 7c4:	e8 28 fe ff ff       	call   5f1 <putc>
 7c9:	83 c4 10             	add    $0x10,%esp
          s++;
 7cc:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
        while(*s != 0){
 7d0:	8b 45 f4             	mov    -0xc(%ebp),%eax
 7d3:	0f b6 00             	movzbl (%eax),%eax
 7d6:	84 c0                	test   %al,%al
 7d8:	75 da                	jne    7b4 <printf+0xe7>
 7da:	eb 65                	jmp    841 <printf+0x174>
        }
      } else if(c == 'c'){
 7dc:	83 7d e4 63          	cmpl   $0x63,-0x1c(%ebp)
 7e0:	75 1d                	jne    7ff <printf+0x132>
        putc(fd, *ap);
 7e2:	8b 45 e8             	mov    -0x18(%ebp),%eax
 7e5:	8b 00                	mov    (%eax),%eax
 7e7:	0f be c0             	movsbl %al,%eax
 7ea:	83 ec 08             	sub    $0x8,%esp
 7ed:	50                   	push   %eax
 7ee:	ff 75 08             	pushl  0x8(%ebp)
 7f1:	e8 fb fd ff ff       	call   5f1 <putc>
 7f6:	83 c4 10             	add    $0x10,%esp
        ap++;
 7f9:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 7fd:	eb 42                	jmp    841 <printf+0x174>
      } else if(c == '%'){
 7ff:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 803:	75 17                	jne    81c <printf+0x14f>
        putc(fd, c);
 805:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 808:	0f be c0             	movsbl %al,%eax
 80b:	83 ec 08             	sub    $0x8,%esp
 80e:	50                   	push   %eax
 80f:	ff 75 08             	pushl  0x8(%ebp)
 812:	e8 da fd ff ff       	call   5f1 <putc>
 817:	83 c4 10             	add    $0x10,%esp
 81a:	eb 25                	jmp    841 <printf+0x174>
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 81c:	83 ec 08             	sub    $0x8,%esp
 81f:	6a 25                	push   $0x25
 821:	ff 75 08             	pushl  0x8(%ebp)
 824:	e8 c8 fd ff ff       	call   5f1 <putc>
 829:	83 c4 10             	add    $0x10,%esp
        putc(fd, c);
 82c:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 82f:	0f be c0             	movsbl %al,%eax
 832:	83 ec 08             	sub    $0x8,%esp
 835:	50                   	push   %eax
 836:	ff 75 08             	pushl  0x8(%ebp)
 839:	e8 b3 fd ff ff       	call   5f1 <putc>
 83e:	83 c4 10             	add    $0x10,%esp
      }
      state = 0;
 841:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  for(i = 0; fmt[i]; i++){
 848:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
 84c:	8b 55 0c             	mov    0xc(%ebp),%edx
 84f:	8b 45 f0             	mov    -0x10(%ebp),%eax
 852:	01 d0                	add    %edx,%eax
 854:	0f b6 00             	movzbl (%eax),%eax
 857:	84 c0                	test   %al,%al
 859:	0f 85 94 fe ff ff    	jne    6f3 <printf+0x26>
    }
  }
}
 85f:	90                   	nop
 860:	90                   	nop
 861:	c9                   	leave  
 862:	c3                   	ret    

00000863 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 863:	f3 0f 1e fb          	endbr32 
 867:	55                   	push   %ebp
 868:	89 e5                	mov    %esp,%ebp
 86a:	83 ec 10             	sub    $0x10,%esp
  Header *bp, *p;

  bp = (Header*)ap - 1;
 86d:	8b 45 08             	mov    0x8(%ebp),%eax
 870:	83 e8 08             	sub    $0x8,%eax
 873:	89 45 f8             	mov    %eax,-0x8(%ebp)
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 876:	a1 f4 0d 00 00       	mov    0xdf4,%eax
 87b:	89 45 fc             	mov    %eax,-0x4(%ebp)
 87e:	eb 24                	jmp    8a4 <free+0x41>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 880:	8b 45 fc             	mov    -0x4(%ebp),%eax
 883:	8b 00                	mov    (%eax),%eax
 885:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 888:	72 12                	jb     89c <free+0x39>
 88a:	8b 45 f8             	mov    -0x8(%ebp),%eax
 88d:	3b 45 fc             	cmp    -0x4(%ebp),%eax
 890:	77 24                	ja     8b6 <free+0x53>
 892:	8b 45 fc             	mov    -0x4(%ebp),%eax
 895:	8b 00                	mov    (%eax),%eax
 897:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 89a:	72 1a                	jb     8b6 <free+0x53>
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 89c:	8b 45 fc             	mov    -0x4(%ebp),%eax
 89f:	8b 00                	mov    (%eax),%eax
 8a1:	89 45 fc             	mov    %eax,-0x4(%ebp)
 8a4:	8b 45 f8             	mov    -0x8(%ebp),%eax
 8a7:	3b 45 fc             	cmp    -0x4(%ebp),%eax
 8aa:	76 d4                	jbe    880 <free+0x1d>
 8ac:	8b 45 fc             	mov    -0x4(%ebp),%eax
 8af:	8b 00                	mov    (%eax),%eax
 8b1:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 8b4:	73 ca                	jae    880 <free+0x1d>
      break;
  if(bp + bp->s.size == p->s.ptr){
 8b6:	8b 45 f8             	mov    -0x8(%ebp),%eax
 8b9:	8b 40 04             	mov    0x4(%eax),%eax
 8bc:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 8c3:	8b 45 f8             	mov    -0x8(%ebp),%eax
 8c6:	01 c2                	add    %eax,%edx
 8c8:	8b 45 fc             	mov    -0x4(%ebp),%eax
 8cb:	8b 00                	mov    (%eax),%eax
 8cd:	39 c2                	cmp    %eax,%edx
 8cf:	75 24                	jne    8f5 <free+0x92>
    bp->s.size += p->s.ptr->s.size;
 8d1:	8b 45 f8             	mov    -0x8(%ebp),%eax
 8d4:	8b 50 04             	mov    0x4(%eax),%edx
 8d7:	8b 45 fc             	mov    -0x4(%ebp),%eax
 8da:	8b 00                	mov    (%eax),%eax
 8dc:	8b 40 04             	mov    0x4(%eax),%eax
 8df:	01 c2                	add    %eax,%edx
 8e1:	8b 45 f8             	mov    -0x8(%ebp),%eax
 8e4:	89 50 04             	mov    %edx,0x4(%eax)
    bp->s.ptr = p->s.ptr->s.ptr;
 8e7:	8b 45 fc             	mov    -0x4(%ebp),%eax
 8ea:	8b 00                	mov    (%eax),%eax
 8ec:	8b 10                	mov    (%eax),%edx
 8ee:	8b 45 f8             	mov    -0x8(%ebp),%eax
 8f1:	89 10                	mov    %edx,(%eax)
 8f3:	eb 0a                	jmp    8ff <free+0x9c>
  } else
    bp->s.ptr = p->s.ptr;
 8f5:	8b 45 fc             	mov    -0x4(%ebp),%eax
 8f8:	8b 10                	mov    (%eax),%edx
 8fa:	8b 45 f8             	mov    -0x8(%ebp),%eax
 8fd:	89 10                	mov    %edx,(%eax)
  if(p + p->s.size == bp){
 8ff:	8b 45 fc             	mov    -0x4(%ebp),%eax
 902:	8b 40 04             	mov    0x4(%eax),%eax
 905:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 90c:	8b 45 fc             	mov    -0x4(%ebp),%eax
 90f:	01 d0                	add    %edx,%eax
 911:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 914:	75 20                	jne    936 <free+0xd3>
    p->s.size += bp->s.size;
 916:	8b 45 fc             	mov    -0x4(%ebp),%eax
 919:	8b 50 04             	mov    0x4(%eax),%edx
 91c:	8b 45 f8             	mov    -0x8(%ebp),%eax
 91f:	8b 40 04             	mov    0x4(%eax),%eax
 922:	01 c2                	add    %eax,%edx
 924:	8b 45 fc             	mov    -0x4(%ebp),%eax
 927:	89 50 04             	mov    %edx,0x4(%eax)
    p->s.ptr = bp->s.ptr;
 92a:	8b 45 f8             	mov    -0x8(%ebp),%eax
 92d:	8b 10                	mov    (%eax),%edx
 92f:	8b 45 fc             	mov    -0x4(%ebp),%eax
 932:	89 10                	mov    %edx,(%eax)
 934:	eb 08                	jmp    93e <free+0xdb>
  } else
    p->s.ptr = bp;
 936:	8b 45 fc             	mov    -0x4(%ebp),%eax
 939:	8b 55 f8             	mov    -0x8(%ebp),%edx
 93c:	89 10                	mov    %edx,(%eax)
  freep = p;
 93e:	8b 45 fc             	mov    -0x4(%ebp),%eax
 941:	a3 f4 0d 00 00       	mov    %eax,0xdf4
}
 946:	90                   	nop
 947:	c9                   	leave  
 948:	c3                   	ret    

00000949 <morecore>:

static Header*
morecore(uint nu)
{
 949:	f3 0f 1e fb          	endbr32 
 94d:	55                   	push   %ebp
 94e:	89 e5                	mov    %esp,%ebp
 950:	83 ec 18             	sub    $0x18,%esp
  char *p;
  Header *hp;

  if(nu < 4096)
 953:	81 7d 08 ff 0f 00 00 	cmpl   $0xfff,0x8(%ebp)
 95a:	77 07                	ja     963 <morecore+0x1a>
    nu = 4096;
 95c:	c7 45 08 00 10 00 00 	movl   $0x1000,0x8(%ebp)
  p = sbrk(nu * sizeof(Header));
 963:	8b 45 08             	mov    0x8(%ebp),%eax
 966:	c1 e0 03             	shl    $0x3,%eax
 969:	83 ec 0c             	sub    $0xc,%esp
 96c:	50                   	push   %eax
 96d:	e8 3f fc ff ff       	call   5b1 <sbrk>
 972:	83 c4 10             	add    $0x10,%esp
 975:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(p == (char*)-1)
 978:	83 7d f4 ff          	cmpl   $0xffffffff,-0xc(%ebp)
 97c:	75 07                	jne    985 <morecore+0x3c>
    return 0;
 97e:	b8 00 00 00 00       	mov    $0x0,%eax
 983:	eb 26                	jmp    9ab <morecore+0x62>
  hp = (Header*)p;
 985:	8b 45 f4             	mov    -0xc(%ebp),%eax
 988:	89 45 f0             	mov    %eax,-0x10(%ebp)
  hp->s.size = nu;
 98b:	8b 45 f0             	mov    -0x10(%ebp),%eax
 98e:	8b 55 08             	mov    0x8(%ebp),%edx
 991:	89 50 04             	mov    %edx,0x4(%eax)
  free((void*)(hp + 1));
 994:	8b 45 f0             	mov    -0x10(%ebp),%eax
 997:	83 c0 08             	add    $0x8,%eax
 99a:	83 ec 0c             	sub    $0xc,%esp
 99d:	50                   	push   %eax
 99e:	e8 c0 fe ff ff       	call   863 <free>
 9a3:	83 c4 10             	add    $0x10,%esp
  return freep;
 9a6:	a1 f4 0d 00 00       	mov    0xdf4,%eax
}
 9ab:	c9                   	leave  
 9ac:	c3                   	ret    

000009ad <malloc>:

void*
malloc(uint nbytes)
{
 9ad:	f3 0f 1e fb          	endbr32 
 9b1:	55                   	push   %ebp
 9b2:	89 e5                	mov    %esp,%ebp
 9b4:	83 ec 18             	sub    $0x18,%esp
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 9b7:	8b 45 08             	mov    0x8(%ebp),%eax
 9ba:	83 c0 07             	add    $0x7,%eax
 9bd:	c1 e8 03             	shr    $0x3,%eax
 9c0:	83 c0 01             	add    $0x1,%eax
 9c3:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if((prevp = freep) == 0){
 9c6:	a1 f4 0d 00 00       	mov    0xdf4,%eax
 9cb:	89 45 f0             	mov    %eax,-0x10(%ebp)
 9ce:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 9d2:	75 23                	jne    9f7 <malloc+0x4a>
    base.s.ptr = freep = prevp = &base;
 9d4:	c7 45 f0 ec 0d 00 00 	movl   $0xdec,-0x10(%ebp)
 9db:	8b 45 f0             	mov    -0x10(%ebp),%eax
 9de:	a3 f4 0d 00 00       	mov    %eax,0xdf4
 9e3:	a1 f4 0d 00 00       	mov    0xdf4,%eax
 9e8:	a3 ec 0d 00 00       	mov    %eax,0xdec
    base.s.size = 0;
 9ed:	c7 05 f0 0d 00 00 00 	movl   $0x0,0xdf0
 9f4:	00 00 00 
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 9f7:	8b 45 f0             	mov    -0x10(%ebp),%eax
 9fa:	8b 00                	mov    (%eax),%eax
 9fc:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 9ff:	8b 45 f4             	mov    -0xc(%ebp),%eax
 a02:	8b 40 04             	mov    0x4(%eax),%eax
 a05:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 a08:	77 4d                	ja     a57 <malloc+0xaa>
      if(p->s.size == nunits)
 a0a:	8b 45 f4             	mov    -0xc(%ebp),%eax
 a0d:	8b 40 04             	mov    0x4(%eax),%eax
 a10:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 a13:	75 0c                	jne    a21 <malloc+0x74>
        prevp->s.ptr = p->s.ptr;
 a15:	8b 45 f4             	mov    -0xc(%ebp),%eax
 a18:	8b 10                	mov    (%eax),%edx
 a1a:	8b 45 f0             	mov    -0x10(%ebp),%eax
 a1d:	89 10                	mov    %edx,(%eax)
 a1f:	eb 26                	jmp    a47 <malloc+0x9a>
      else {
        p->s.size -= nunits;
 a21:	8b 45 f4             	mov    -0xc(%ebp),%eax
 a24:	8b 40 04             	mov    0x4(%eax),%eax
 a27:	2b 45 ec             	sub    -0x14(%ebp),%eax
 a2a:	89 c2                	mov    %eax,%edx
 a2c:	8b 45 f4             	mov    -0xc(%ebp),%eax
 a2f:	89 50 04             	mov    %edx,0x4(%eax)
        p += p->s.size;
 a32:	8b 45 f4             	mov    -0xc(%ebp),%eax
 a35:	8b 40 04             	mov    0x4(%eax),%eax
 a38:	c1 e0 03             	shl    $0x3,%eax
 a3b:	01 45 f4             	add    %eax,-0xc(%ebp)
        p->s.size = nunits;
 a3e:	8b 45 f4             	mov    -0xc(%ebp),%eax
 a41:	8b 55 ec             	mov    -0x14(%ebp),%edx
 a44:	89 50 04             	mov    %edx,0x4(%eax)
      }
      freep = prevp;
 a47:	8b 45 f0             	mov    -0x10(%ebp),%eax
 a4a:	a3 f4 0d 00 00       	mov    %eax,0xdf4
      return (void*)(p + 1);
 a4f:	8b 45 f4             	mov    -0xc(%ebp),%eax
 a52:	83 c0 08             	add    $0x8,%eax
 a55:	eb 3b                	jmp    a92 <malloc+0xe5>
    }
    if(p == freep)
 a57:	a1 f4 0d 00 00       	mov    0xdf4,%eax
 a5c:	39 45 f4             	cmp    %eax,-0xc(%ebp)
 a5f:	75 1e                	jne    a7f <malloc+0xd2>
      if((p = morecore(nunits)) == 0)
 a61:	83 ec 0c             	sub    $0xc,%esp
 a64:	ff 75 ec             	pushl  -0x14(%ebp)
 a67:	e8 dd fe ff ff       	call   949 <morecore>
 a6c:	83 c4 10             	add    $0x10,%esp
 a6f:	89 45 f4             	mov    %eax,-0xc(%ebp)
 a72:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 a76:	75 07                	jne    a7f <malloc+0xd2>
        return 0;
 a78:	b8 00 00 00 00       	mov    $0x0,%eax
 a7d:	eb 13                	jmp    a92 <malloc+0xe5>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 a7f:	8b 45 f4             	mov    -0xc(%ebp),%eax
 a82:	89 45 f0             	mov    %eax,-0x10(%ebp)
 a85:	8b 45 f4             	mov    -0xc(%ebp),%eax
 a88:	8b 00                	mov    (%eax),%eax
 a8a:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 a8d:	e9 6d ff ff ff       	jmp    9ff <malloc+0x52>
  }
}
 a92:	c9                   	leave  
 a93:	c3                   	ret    
