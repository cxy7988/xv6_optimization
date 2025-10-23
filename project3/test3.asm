
_test3:     file format elf32-i386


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
  36:	81 ec 28 01 00 00    	sub    $0x128,%esp
  int pid1;
  int ret;
  int fds1[2];

  ret = set_running_threshold(10);
  3c:	83 ec 0c             	sub    $0xc,%esp
  3f:	6a 0a                	push   $0xa
  41:	e8 a1 04 00 00       	call   4e7 <set_running_threshold>
  46:	83 c4 10             	add    $0x10,%esp
  49:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if (ret < 0)
  4c:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
  50:	79 17                	jns    69 <forktest+0x3a>
  {
    printf(1, "cannot set running threshold\n");
  52:	83 ec 08             	sub    $0x8,%esp
  55:	68 a2 09 00 00       	push   $0x9a2
  5a:	6a 01                	push   $0x1
  5c:	e8 7a 05 00 00       	call   5db <printf>
  61:	83 c4 10             	add    $0x10,%esp
    exit();
  64:	e8 ce 03 00 00       	call   437 <exit>
  }
  ret = set_waiting_threshold(20);
  69:	83 ec 0c             	sub    $0xc,%esp
  6c:	6a 14                	push   $0x14
  6e:	e8 7c 04 00 00       	call   4ef <set_waiting_threshold>
  73:	83 c4 10             	add    $0x10,%esp
  76:	89 45 ec             	mov    %eax,-0x14(%ebp)
    if (ret < 0)
  79:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
  7d:	79 17                	jns    96 <forktest+0x67>
  {
    printf(1, "cannot set waiting threshold\n");
  7f:	83 ec 08             	sub    $0x8,%esp
  82:	68 c0 09 00 00       	push   $0x9c0
  87:	6a 01                	push   $0x1
  89:	e8 4d 05 00 00       	call   5db <printf>
  8e:	83 c4 10             	add    $0x10,%esp
    exit();
  91:	e8 a1 03 00 00       	call   437 <exit>
  }

  ret = pipe(fds1);
  96:	83 ec 0c             	sub    $0xc,%esp
  99:	8d 45 e0             	lea    -0x20(%ebp),%eax
  9c:	50                   	push   %eax
  9d:	e8 a5 03 00 00       	call   447 <pipe>
  a2:	83 c4 10             	add    $0x10,%esp
  a5:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if ( ret < 0)
  a8:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
  ac:	79 17                	jns    c5 <forktest+0x96>
  {
    printf(1, "cannot create a pipe\n");
  ae:	83 ec 08             	sub    $0x8,%esp
  b1:	68 de 09 00 00       	push   $0x9de
  b6:	6a 01                	push   $0x1
  b8:	e8 1e 05 00 00       	call   5db <printf>
  bd:	83 c4 10             	add    $0x10,%esp
    exit();
  c0:	e8 72 03 00 00       	call   437 <exit>
  }

  pid1 = fork();
  c5:	e8 65 03 00 00       	call   42f <fork>
  ca:	89 45 e8             	mov    %eax,-0x18(%ebp)
  if(pid1 < 0)
  cd:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
  d1:	0f 88 ce 00 00 00    	js     1a5 <forktest+0x176>
    return;
    
  if(pid1 == 0){
  d7:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
  db:	75 59                	jne    136 <forktest+0x107>
      int i;
      char buf[256];
      // block here
      close(fds1[1]);
  dd:	8b 45 e4             	mov    -0x1c(%ebp),%eax
  e0:	83 ec 0c             	sub    $0xc,%esp
  e3:	50                   	push   %eax
  e4:	e8 76 03 00 00       	call   45f <close>
  e9:	83 c4 10             	add    $0x10,%esp
      read(fds1[0], buf, 1);
  ec:	8b 45 e0             	mov    -0x20(%ebp),%eax
  ef:	83 ec 04             	sub    $0x4,%esp
  f2:	6a 01                	push   $0x1
  f4:	8d 95 e0 fe ff ff    	lea    -0x120(%ebp),%edx
  fa:	52                   	push   %edx
  fb:	50                   	push   %eax
  fc:	e8 4e 03 00 00       	call   44f <read>
 101:	83 c4 10             	add    $0x10,%esp
      printf(1, "\n start process A [%d]\n", getpid());
 104:	e8 ae 03 00 00       	call   4b7 <getpid>
 109:	83 ec 04             	sub    $0x4,%esp
 10c:	50                   	push   %eax
 10d:	68 f4 09 00 00       	push   $0x9f4
 112:	6a 01                	push   $0x1
 114:	e8 c2 04 00 00       	call   5db <printf>
 119:	83 c4 10             	add    $0x10,%esp

      for (i=0;i<100;i++)
 11c:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
 123:	eb 09                	jmp    12e <forktest+0xff>
      {
        //printf(1, "Program C[%d] %d\n", getpid(), i);
	    loop();
 125:	e8 d6 fe ff ff       	call   0 <loop>
      for (i=0;i<100;i++)
 12a:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
 12e:	83 7d f4 63          	cmpl   $0x63,-0xc(%ebp)
 132:	7e f1                	jle    125 <forktest+0xf6>
 134:	eb 70                	jmp    1a6 <forktest+0x177>
      }
  }
  else
  {
      int i;
      close(fds1[0]);
 136:	8b 45 e0             	mov    -0x20(%ebp),%eax
 139:	83 ec 0c             	sub    $0xc,%esp
 13c:	50                   	push   %eax
 13d:	e8 1d 03 00 00       	call   45f <close>
 142:	83 c4 10             	add    $0x10,%esp
      write(fds1[1],"Done", 5);
 145:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 148:	83 ec 04             	sub    $0x4,%esp
 14b:	6a 05                	push   $0x5
 14d:	68 0c 0a 00 00       	push   $0xa0c
 152:	50                   	push   %eax
 153:	e8 ff 02 00 00       	call   457 <write>
 158:	83 c4 10             	add    $0x10,%esp
      printf(1, "\n start process B [%d]\n", getpid());
 15b:	e8 57 03 00 00       	call   4b7 <getpid>
 160:	83 ec 04             	sub    $0x4,%esp
 163:	50                   	push   %eax
 164:	68 11 0a 00 00       	push   $0xa11
 169:	6a 01                	push   $0x1
 16b:	e8 6b 04 00 00       	call   5db <printf>
 170:	83 c4 10             	add    $0x10,%esp

      // B process always in queue 0
      set_rr_binding(getpid(), 0);
 173:	e8 3f 03 00 00       	call   4b7 <getpid>
 178:	83 ec 08             	sub    $0x8,%esp
 17b:	6a 00                	push   $0x0
 17d:	50                   	push   %eax
 17e:	e8 74 03 00 00       	call   4f7 <set_rr_binding>
 183:	83 c4 10             	add    $0x10,%esp

      for (i=0;i<100;i++)
 186:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
 18d:	eb 09                	jmp    198 <forktest+0x169>
      {
        //printf(1, "Program A[%d] %d\n", getpid(), i);
        loop();
 18f:	e8 6c fe ff ff       	call   0 <loop>
      for (i=0;i<100;i++)
 194:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
 198:	83 7d f0 63          	cmpl   $0x63,-0x10(%ebp)
 19c:	7e f1                	jle    18f <forktest+0x160>
      }
      wait();
 19e:	e8 9c 02 00 00       	call   43f <wait>
 1a3:	eb 01                	jmp    1a6 <forktest+0x177>
    return;
 1a5:	90                   	nop
  }
}
 1a6:	c9                   	leave  
 1a7:	c3                   	ret    

000001a8 <main>:

int
main(void)
{
 1a8:	f3 0f 1e fb          	endbr32 
 1ac:	55                   	push   %ebp
 1ad:	89 e5                	mov    %esp,%ebp
 1af:	83 e4 f0             	and    $0xfffffff0,%esp
  forktest();
 1b2:	e8 78 fe ff ff       	call   2f <forktest>
  exit();
 1b7:	e8 7b 02 00 00       	call   437 <exit>

000001bc <stosb>:
               "cc");
}

static inline void
stosb(void *addr, int data, int cnt)
{
 1bc:	55                   	push   %ebp
 1bd:	89 e5                	mov    %esp,%ebp
 1bf:	57                   	push   %edi
 1c0:	53                   	push   %ebx
  asm volatile("cld; rep stosb" :
 1c1:	8b 4d 08             	mov    0x8(%ebp),%ecx
 1c4:	8b 55 10             	mov    0x10(%ebp),%edx
 1c7:	8b 45 0c             	mov    0xc(%ebp),%eax
 1ca:	89 cb                	mov    %ecx,%ebx
 1cc:	89 df                	mov    %ebx,%edi
 1ce:	89 d1                	mov    %edx,%ecx
 1d0:	fc                   	cld    
 1d1:	f3 aa                	rep stos %al,%es:(%edi)
 1d3:	89 ca                	mov    %ecx,%edx
 1d5:	89 fb                	mov    %edi,%ebx
 1d7:	89 5d 08             	mov    %ebx,0x8(%ebp)
 1da:	89 55 10             	mov    %edx,0x10(%ebp)
               "=D" (addr), "=c" (cnt) :
               "0" (addr), "1" (cnt), "a" (data) :
               "memory", "cc");
}
 1dd:	90                   	nop
 1de:	5b                   	pop    %ebx
 1df:	5f                   	pop    %edi
 1e0:	5d                   	pop    %ebp
 1e1:	c3                   	ret    

000001e2 <strcpy>:
#include "user.h"
#include "x86.h"

char*
strcpy(char *s, char *t)
{
 1e2:	f3 0f 1e fb          	endbr32 
 1e6:	55                   	push   %ebp
 1e7:	89 e5                	mov    %esp,%ebp
 1e9:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
 1ec:	8b 45 08             	mov    0x8(%ebp),%eax
 1ef:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while((*s++ = *t++) != 0)
 1f2:	90                   	nop
 1f3:	8b 55 0c             	mov    0xc(%ebp),%edx
 1f6:	8d 42 01             	lea    0x1(%edx),%eax
 1f9:	89 45 0c             	mov    %eax,0xc(%ebp)
 1fc:	8b 45 08             	mov    0x8(%ebp),%eax
 1ff:	8d 48 01             	lea    0x1(%eax),%ecx
 202:	89 4d 08             	mov    %ecx,0x8(%ebp)
 205:	0f b6 12             	movzbl (%edx),%edx
 208:	88 10                	mov    %dl,(%eax)
 20a:	0f b6 00             	movzbl (%eax),%eax
 20d:	84 c0                	test   %al,%al
 20f:	75 e2                	jne    1f3 <strcpy+0x11>
    ;
  return os;
 211:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 214:	c9                   	leave  
 215:	c3                   	ret    

00000216 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 216:	f3 0f 1e fb          	endbr32 
 21a:	55                   	push   %ebp
 21b:	89 e5                	mov    %esp,%ebp
  while(*p && *p == *q)
 21d:	eb 08                	jmp    227 <strcmp+0x11>
    p++, q++;
 21f:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 223:	83 45 0c 01          	addl   $0x1,0xc(%ebp)
  while(*p && *p == *q)
 227:	8b 45 08             	mov    0x8(%ebp),%eax
 22a:	0f b6 00             	movzbl (%eax),%eax
 22d:	84 c0                	test   %al,%al
 22f:	74 10                	je     241 <strcmp+0x2b>
 231:	8b 45 08             	mov    0x8(%ebp),%eax
 234:	0f b6 10             	movzbl (%eax),%edx
 237:	8b 45 0c             	mov    0xc(%ebp),%eax
 23a:	0f b6 00             	movzbl (%eax),%eax
 23d:	38 c2                	cmp    %al,%dl
 23f:	74 de                	je     21f <strcmp+0x9>
  return (uchar)*p - (uchar)*q;
 241:	8b 45 08             	mov    0x8(%ebp),%eax
 244:	0f b6 00             	movzbl (%eax),%eax
 247:	0f b6 d0             	movzbl %al,%edx
 24a:	8b 45 0c             	mov    0xc(%ebp),%eax
 24d:	0f b6 00             	movzbl (%eax),%eax
 250:	0f b6 c0             	movzbl %al,%eax
 253:	29 c2                	sub    %eax,%edx
 255:	89 d0                	mov    %edx,%eax
}
 257:	5d                   	pop    %ebp
 258:	c3                   	ret    

00000259 <strlen>:

uint
strlen(char *s)
{
 259:	f3 0f 1e fb          	endbr32 
 25d:	55                   	push   %ebp
 25e:	89 e5                	mov    %esp,%ebp
 260:	83 ec 10             	sub    $0x10,%esp
  int n;

  for(n = 0; s[n]; n++)
 263:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
 26a:	eb 04                	jmp    270 <strlen+0x17>
 26c:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
 270:	8b 55 fc             	mov    -0x4(%ebp),%edx
 273:	8b 45 08             	mov    0x8(%ebp),%eax
 276:	01 d0                	add    %edx,%eax
 278:	0f b6 00             	movzbl (%eax),%eax
 27b:	84 c0                	test   %al,%al
 27d:	75 ed                	jne    26c <strlen+0x13>
    ;
  return n;
 27f:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 282:	c9                   	leave  
 283:	c3                   	ret    

00000284 <memset>:

void*
memset(void *dst, int c, uint n)
{
 284:	f3 0f 1e fb          	endbr32 
 288:	55                   	push   %ebp
 289:	89 e5                	mov    %esp,%ebp
  stosb(dst, c, n);
 28b:	8b 45 10             	mov    0x10(%ebp),%eax
 28e:	50                   	push   %eax
 28f:	ff 75 0c             	pushl  0xc(%ebp)
 292:	ff 75 08             	pushl  0x8(%ebp)
 295:	e8 22 ff ff ff       	call   1bc <stosb>
 29a:	83 c4 0c             	add    $0xc,%esp
  return dst;
 29d:	8b 45 08             	mov    0x8(%ebp),%eax
}
 2a0:	c9                   	leave  
 2a1:	c3                   	ret    

000002a2 <strchr>:

char*
strchr(const char *s, char c)
{
 2a2:	f3 0f 1e fb          	endbr32 
 2a6:	55                   	push   %ebp
 2a7:	89 e5                	mov    %esp,%ebp
 2a9:	83 ec 04             	sub    $0x4,%esp
 2ac:	8b 45 0c             	mov    0xc(%ebp),%eax
 2af:	88 45 fc             	mov    %al,-0x4(%ebp)
  for(; *s; s++)
 2b2:	eb 14                	jmp    2c8 <strchr+0x26>
    if(*s == c)
 2b4:	8b 45 08             	mov    0x8(%ebp),%eax
 2b7:	0f b6 00             	movzbl (%eax),%eax
 2ba:	38 45 fc             	cmp    %al,-0x4(%ebp)
 2bd:	75 05                	jne    2c4 <strchr+0x22>
      return (char*)s;
 2bf:	8b 45 08             	mov    0x8(%ebp),%eax
 2c2:	eb 13                	jmp    2d7 <strchr+0x35>
  for(; *s; s++)
 2c4:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 2c8:	8b 45 08             	mov    0x8(%ebp),%eax
 2cb:	0f b6 00             	movzbl (%eax),%eax
 2ce:	84 c0                	test   %al,%al
 2d0:	75 e2                	jne    2b4 <strchr+0x12>
  return 0;
 2d2:	b8 00 00 00 00       	mov    $0x0,%eax
}
 2d7:	c9                   	leave  
 2d8:	c3                   	ret    

000002d9 <gets>:

char*
gets(char *buf, int max)
{
 2d9:	f3 0f 1e fb          	endbr32 
 2dd:	55                   	push   %ebp
 2de:	89 e5                	mov    %esp,%ebp
 2e0:	83 ec 18             	sub    $0x18,%esp
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 2e3:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
 2ea:	eb 42                	jmp    32e <gets+0x55>
    cc = read(0, &c, 1);
 2ec:	83 ec 04             	sub    $0x4,%esp
 2ef:	6a 01                	push   $0x1
 2f1:	8d 45 ef             	lea    -0x11(%ebp),%eax
 2f4:	50                   	push   %eax
 2f5:	6a 00                	push   $0x0
 2f7:	e8 53 01 00 00       	call   44f <read>
 2fc:	83 c4 10             	add    $0x10,%esp
 2ff:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(cc < 1)
 302:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 306:	7e 33                	jle    33b <gets+0x62>
      break;
    buf[i++] = c;
 308:	8b 45 f4             	mov    -0xc(%ebp),%eax
 30b:	8d 50 01             	lea    0x1(%eax),%edx
 30e:	89 55 f4             	mov    %edx,-0xc(%ebp)
 311:	89 c2                	mov    %eax,%edx
 313:	8b 45 08             	mov    0x8(%ebp),%eax
 316:	01 c2                	add    %eax,%edx
 318:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 31c:	88 02                	mov    %al,(%edx)
    if(c == '\n' || c == '\r')
 31e:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 322:	3c 0a                	cmp    $0xa,%al
 324:	74 16                	je     33c <gets+0x63>
 326:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 32a:	3c 0d                	cmp    $0xd,%al
 32c:	74 0e                	je     33c <gets+0x63>
  for(i=0; i+1 < max; ){
 32e:	8b 45 f4             	mov    -0xc(%ebp),%eax
 331:	83 c0 01             	add    $0x1,%eax
 334:	39 45 0c             	cmp    %eax,0xc(%ebp)
 337:	7f b3                	jg     2ec <gets+0x13>
 339:	eb 01                	jmp    33c <gets+0x63>
      break;
 33b:	90                   	nop
      break;
  }
  buf[i] = '\0';
 33c:	8b 55 f4             	mov    -0xc(%ebp),%edx
 33f:	8b 45 08             	mov    0x8(%ebp),%eax
 342:	01 d0                	add    %edx,%eax
 344:	c6 00 00             	movb   $0x0,(%eax)
  return buf;
 347:	8b 45 08             	mov    0x8(%ebp),%eax
}
 34a:	c9                   	leave  
 34b:	c3                   	ret    

0000034c <stat>:

int
stat(char *n, struct stat *st)
{
 34c:	f3 0f 1e fb          	endbr32 
 350:	55                   	push   %ebp
 351:	89 e5                	mov    %esp,%ebp
 353:	83 ec 18             	sub    $0x18,%esp
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 356:	83 ec 08             	sub    $0x8,%esp
 359:	6a 00                	push   $0x0
 35b:	ff 75 08             	pushl  0x8(%ebp)
 35e:	e8 14 01 00 00       	call   477 <open>
 363:	83 c4 10             	add    $0x10,%esp
 366:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(fd < 0)
 369:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 36d:	79 07                	jns    376 <stat+0x2a>
    return -1;
 36f:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
 374:	eb 25                	jmp    39b <stat+0x4f>
  r = fstat(fd, st);
 376:	83 ec 08             	sub    $0x8,%esp
 379:	ff 75 0c             	pushl  0xc(%ebp)
 37c:	ff 75 f4             	pushl  -0xc(%ebp)
 37f:	e8 0b 01 00 00       	call   48f <fstat>
 384:	83 c4 10             	add    $0x10,%esp
 387:	89 45 f0             	mov    %eax,-0x10(%ebp)
  close(fd);
 38a:	83 ec 0c             	sub    $0xc,%esp
 38d:	ff 75 f4             	pushl  -0xc(%ebp)
 390:	e8 ca 00 00 00       	call   45f <close>
 395:	83 c4 10             	add    $0x10,%esp
  return r;
 398:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
 39b:	c9                   	leave  
 39c:	c3                   	ret    

0000039d <atoi>:

int
atoi(const char *s)
{
 39d:	f3 0f 1e fb          	endbr32 
 3a1:	55                   	push   %ebp
 3a2:	89 e5                	mov    %esp,%ebp
 3a4:	83 ec 10             	sub    $0x10,%esp
  int n;

  n = 0;
 3a7:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 3ae:	eb 25                	jmp    3d5 <atoi+0x38>
    n = n*10 + *s++ - '0';
 3b0:	8b 55 fc             	mov    -0x4(%ebp),%edx
 3b3:	89 d0                	mov    %edx,%eax
 3b5:	c1 e0 02             	shl    $0x2,%eax
 3b8:	01 d0                	add    %edx,%eax
 3ba:	01 c0                	add    %eax,%eax
 3bc:	89 c1                	mov    %eax,%ecx
 3be:	8b 45 08             	mov    0x8(%ebp),%eax
 3c1:	8d 50 01             	lea    0x1(%eax),%edx
 3c4:	89 55 08             	mov    %edx,0x8(%ebp)
 3c7:	0f b6 00             	movzbl (%eax),%eax
 3ca:	0f be c0             	movsbl %al,%eax
 3cd:	01 c8                	add    %ecx,%eax
 3cf:	83 e8 30             	sub    $0x30,%eax
 3d2:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 3d5:	8b 45 08             	mov    0x8(%ebp),%eax
 3d8:	0f b6 00             	movzbl (%eax),%eax
 3db:	3c 2f                	cmp    $0x2f,%al
 3dd:	7e 0a                	jle    3e9 <atoi+0x4c>
 3df:	8b 45 08             	mov    0x8(%ebp),%eax
 3e2:	0f b6 00             	movzbl (%eax),%eax
 3e5:	3c 39                	cmp    $0x39,%al
 3e7:	7e c7                	jle    3b0 <atoi+0x13>
  return n;
 3e9:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 3ec:	c9                   	leave  
 3ed:	c3                   	ret    

000003ee <memmove>:

void*
memmove(void *vdst, void *vsrc, int n)
{
 3ee:	f3 0f 1e fb          	endbr32 
 3f2:	55                   	push   %ebp
 3f3:	89 e5                	mov    %esp,%ebp
 3f5:	83 ec 10             	sub    $0x10,%esp
  char *dst, *src;
  
  dst = vdst;
 3f8:	8b 45 08             	mov    0x8(%ebp),%eax
 3fb:	89 45 fc             	mov    %eax,-0x4(%ebp)
  src = vsrc;
 3fe:	8b 45 0c             	mov    0xc(%ebp),%eax
 401:	89 45 f8             	mov    %eax,-0x8(%ebp)
  while(n-- > 0)
 404:	eb 17                	jmp    41d <memmove+0x2f>
    *dst++ = *src++;
 406:	8b 55 f8             	mov    -0x8(%ebp),%edx
 409:	8d 42 01             	lea    0x1(%edx),%eax
 40c:	89 45 f8             	mov    %eax,-0x8(%ebp)
 40f:	8b 45 fc             	mov    -0x4(%ebp),%eax
 412:	8d 48 01             	lea    0x1(%eax),%ecx
 415:	89 4d fc             	mov    %ecx,-0x4(%ebp)
 418:	0f b6 12             	movzbl (%edx),%edx
 41b:	88 10                	mov    %dl,(%eax)
  while(n-- > 0)
 41d:	8b 45 10             	mov    0x10(%ebp),%eax
 420:	8d 50 ff             	lea    -0x1(%eax),%edx
 423:	89 55 10             	mov    %edx,0x10(%ebp)
 426:	85 c0                	test   %eax,%eax
 428:	7f dc                	jg     406 <memmove+0x18>
  return vdst;
 42a:	8b 45 08             	mov    0x8(%ebp),%eax
}
 42d:	c9                   	leave  
 42e:	c3                   	ret    

0000042f <fork>:
  name: \
    movl $SYS_ ## name, %eax; \
    int $T_SYSCALL; \
    ret

SYSCALL(fork)
 42f:	b8 01 00 00 00       	mov    $0x1,%eax
 434:	cd 40                	int    $0x40
 436:	c3                   	ret    

00000437 <exit>:
SYSCALL(exit)
 437:	b8 02 00 00 00       	mov    $0x2,%eax
 43c:	cd 40                	int    $0x40
 43e:	c3                   	ret    

0000043f <wait>:
SYSCALL(wait)
 43f:	b8 03 00 00 00       	mov    $0x3,%eax
 444:	cd 40                	int    $0x40
 446:	c3                   	ret    

00000447 <pipe>:
SYSCALL(pipe)
 447:	b8 04 00 00 00       	mov    $0x4,%eax
 44c:	cd 40                	int    $0x40
 44e:	c3                   	ret    

0000044f <read>:
SYSCALL(read)
 44f:	b8 05 00 00 00       	mov    $0x5,%eax
 454:	cd 40                	int    $0x40
 456:	c3                   	ret    

00000457 <write>:
SYSCALL(write)
 457:	b8 10 00 00 00       	mov    $0x10,%eax
 45c:	cd 40                	int    $0x40
 45e:	c3                   	ret    

0000045f <close>:
SYSCALL(close)
 45f:	b8 15 00 00 00       	mov    $0x15,%eax
 464:	cd 40                	int    $0x40
 466:	c3                   	ret    

00000467 <kill>:
SYSCALL(kill)
 467:	b8 06 00 00 00       	mov    $0x6,%eax
 46c:	cd 40                	int    $0x40
 46e:	c3                   	ret    

0000046f <exec>:
SYSCALL(exec)
 46f:	b8 07 00 00 00       	mov    $0x7,%eax
 474:	cd 40                	int    $0x40
 476:	c3                   	ret    

00000477 <open>:
SYSCALL(open)
 477:	b8 0f 00 00 00       	mov    $0xf,%eax
 47c:	cd 40                	int    $0x40
 47e:	c3                   	ret    

0000047f <mknod>:
SYSCALL(mknod)
 47f:	b8 11 00 00 00       	mov    $0x11,%eax
 484:	cd 40                	int    $0x40
 486:	c3                   	ret    

00000487 <unlink>:
SYSCALL(unlink)
 487:	b8 12 00 00 00       	mov    $0x12,%eax
 48c:	cd 40                	int    $0x40
 48e:	c3                   	ret    

0000048f <fstat>:
SYSCALL(fstat)
 48f:	b8 08 00 00 00       	mov    $0x8,%eax
 494:	cd 40                	int    $0x40
 496:	c3                   	ret    

00000497 <link>:
SYSCALL(link)
 497:	b8 13 00 00 00       	mov    $0x13,%eax
 49c:	cd 40                	int    $0x40
 49e:	c3                   	ret    

0000049f <mkdir>:
SYSCALL(mkdir)
 49f:	b8 14 00 00 00       	mov    $0x14,%eax
 4a4:	cd 40                	int    $0x40
 4a6:	c3                   	ret    

000004a7 <chdir>:
SYSCALL(chdir)
 4a7:	b8 09 00 00 00       	mov    $0x9,%eax
 4ac:	cd 40                	int    $0x40
 4ae:	c3                   	ret    

000004af <dup>:
SYSCALL(dup)
 4af:	b8 0a 00 00 00       	mov    $0xa,%eax
 4b4:	cd 40                	int    $0x40
 4b6:	c3                   	ret    

000004b7 <getpid>:
SYSCALL(getpid)
 4b7:	b8 0b 00 00 00       	mov    $0xb,%eax
 4bc:	cd 40                	int    $0x40
 4be:	c3                   	ret    

000004bf <sbrk>:
SYSCALL(sbrk)
 4bf:	b8 0c 00 00 00       	mov    $0xc,%eax
 4c4:	cd 40                	int    $0x40
 4c6:	c3                   	ret    

000004c7 <sleep>:
SYSCALL(sleep)
 4c7:	b8 0d 00 00 00       	mov    $0xd,%eax
 4cc:	cd 40                	int    $0x40
 4ce:	c3                   	ret    

000004cf <uptime>:
SYSCALL(uptime)
 4cf:	b8 0e 00 00 00       	mov    $0xe,%eax
 4d4:	cd 40                	int    $0x40
 4d6:	c3                   	ret    

000004d7 <shutdown>:
SYSCALL(shutdown)
 4d7:	b8 16 00 00 00       	mov    $0x16,%eax
 4dc:	cd 40                	int    $0x40
 4de:	c3                   	ret    

000004df <enable_sched_trace>:
// CPS3250
SYSCALL(enable_sched_trace)
 4df:	b8 17 00 00 00       	mov    $0x17,%eax
 4e4:	cd 40                	int    $0x40
 4e6:	c3                   	ret    

000004e7 <set_running_threshold>:
SYSCALL(set_running_threshold)
 4e7:	b8 18 00 00 00       	mov    $0x18,%eax
 4ec:	cd 40                	int    $0x40
 4ee:	c3                   	ret    

000004ef <set_waiting_threshold>:
SYSCALL(set_waiting_threshold)
 4ef:	b8 19 00 00 00       	mov    $0x19,%eax
 4f4:	cd 40                	int    $0x40
 4f6:	c3                   	ret    

000004f7 <set_rr_binding>:
 4f7:	b8 1a 00 00 00       	mov    $0x1a,%eax
 4fc:	cd 40                	int    $0x40
 4fe:	c3                   	ret    

000004ff <putc>:
#include "stat.h"
#include "user.h"

static void
putc(int fd, char c)
{
 4ff:	f3 0f 1e fb          	endbr32 
 503:	55                   	push   %ebp
 504:	89 e5                	mov    %esp,%ebp
 506:	83 ec 18             	sub    $0x18,%esp
 509:	8b 45 0c             	mov    0xc(%ebp),%eax
 50c:	88 45 f4             	mov    %al,-0xc(%ebp)
  write(fd, &c, 1);
 50f:	83 ec 04             	sub    $0x4,%esp
 512:	6a 01                	push   $0x1
 514:	8d 45 f4             	lea    -0xc(%ebp),%eax
 517:	50                   	push   %eax
 518:	ff 75 08             	pushl  0x8(%ebp)
 51b:	e8 37 ff ff ff       	call   457 <write>
 520:	83 c4 10             	add    $0x10,%esp
}
 523:	90                   	nop
 524:	c9                   	leave  
 525:	c3                   	ret    

00000526 <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 526:	f3 0f 1e fb          	endbr32 
 52a:	55                   	push   %ebp
 52b:	89 e5                	mov    %esp,%ebp
 52d:	83 ec 28             	sub    $0x28,%esp
  static char digits[] = "0123456789ABCDEF";
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
 530:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  if(sgn && xx < 0){
 537:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
 53b:	74 17                	je     554 <printint+0x2e>
 53d:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
 541:	79 11                	jns    554 <printint+0x2e>
    neg = 1;
 543:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
    x = -xx;
 54a:	8b 45 0c             	mov    0xc(%ebp),%eax
 54d:	f7 d8                	neg    %eax
 54f:	89 45 ec             	mov    %eax,-0x14(%ebp)
 552:	eb 06                	jmp    55a <printint+0x34>
  } else {
    x = xx;
 554:	8b 45 0c             	mov    0xc(%ebp),%eax
 557:	89 45 ec             	mov    %eax,-0x14(%ebp)
  }

  i = 0;
 55a:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  do{
    buf[i++] = digits[x % base];
 561:	8b 4d 10             	mov    0x10(%ebp),%ecx
 564:	8b 45 ec             	mov    -0x14(%ebp),%eax
 567:	ba 00 00 00 00       	mov    $0x0,%edx
 56c:	f7 f1                	div    %ecx
 56e:	89 d1                	mov    %edx,%ecx
 570:	8b 45 f4             	mov    -0xc(%ebp),%eax
 573:	8d 50 01             	lea    0x1(%eax),%edx
 576:	89 55 f4             	mov    %edx,-0xc(%ebp)
 579:	0f b6 91 ac 0c 00 00 	movzbl 0xcac(%ecx),%edx
 580:	88 54 05 dc          	mov    %dl,-0x24(%ebp,%eax,1)
  }while((x /= base) != 0);
 584:	8b 4d 10             	mov    0x10(%ebp),%ecx
 587:	8b 45 ec             	mov    -0x14(%ebp),%eax
 58a:	ba 00 00 00 00       	mov    $0x0,%edx
 58f:	f7 f1                	div    %ecx
 591:	89 45 ec             	mov    %eax,-0x14(%ebp)
 594:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 598:	75 c7                	jne    561 <printint+0x3b>
  if(neg)
 59a:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 59e:	74 2d                	je     5cd <printint+0xa7>
    buf[i++] = '-';
 5a0:	8b 45 f4             	mov    -0xc(%ebp),%eax
 5a3:	8d 50 01             	lea    0x1(%eax),%edx
 5a6:	89 55 f4             	mov    %edx,-0xc(%ebp)
 5a9:	c6 44 05 dc 2d       	movb   $0x2d,-0x24(%ebp,%eax,1)

  while(--i >= 0)
 5ae:	eb 1d                	jmp    5cd <printint+0xa7>
    putc(fd, buf[i]);
 5b0:	8d 55 dc             	lea    -0x24(%ebp),%edx
 5b3:	8b 45 f4             	mov    -0xc(%ebp),%eax
 5b6:	01 d0                	add    %edx,%eax
 5b8:	0f b6 00             	movzbl (%eax),%eax
 5bb:	0f be c0             	movsbl %al,%eax
 5be:	83 ec 08             	sub    $0x8,%esp
 5c1:	50                   	push   %eax
 5c2:	ff 75 08             	pushl  0x8(%ebp)
 5c5:	e8 35 ff ff ff       	call   4ff <putc>
 5ca:	83 c4 10             	add    $0x10,%esp
  while(--i >= 0)
 5cd:	83 6d f4 01          	subl   $0x1,-0xc(%ebp)
 5d1:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 5d5:	79 d9                	jns    5b0 <printint+0x8a>
}
 5d7:	90                   	nop
 5d8:	90                   	nop
 5d9:	c9                   	leave  
 5da:	c3                   	ret    

000005db <printf>:

// Print to the given fd. Only understands %d, %x, %p, %s.
void
printf(int fd, char *fmt, ...)
{
 5db:	f3 0f 1e fb          	endbr32 
 5df:	55                   	push   %ebp
 5e0:	89 e5                	mov    %esp,%ebp
 5e2:	83 ec 28             	sub    $0x28,%esp
  char *s;
  int c, i, state;
  uint *ap;

  state = 0;
 5e5:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  ap = (uint*)(void*)&fmt + 1;
 5ec:	8d 45 0c             	lea    0xc(%ebp),%eax
 5ef:	83 c0 04             	add    $0x4,%eax
 5f2:	89 45 e8             	mov    %eax,-0x18(%ebp)
  for(i = 0; fmt[i]; i++){
 5f5:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
 5fc:	e9 59 01 00 00       	jmp    75a <printf+0x17f>
    c = fmt[i] & 0xff;
 601:	8b 55 0c             	mov    0xc(%ebp),%edx
 604:	8b 45 f0             	mov    -0x10(%ebp),%eax
 607:	01 d0                	add    %edx,%eax
 609:	0f b6 00             	movzbl (%eax),%eax
 60c:	0f be c0             	movsbl %al,%eax
 60f:	25 ff 00 00 00       	and    $0xff,%eax
 614:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(state == 0){
 617:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 61b:	75 2c                	jne    649 <printf+0x6e>
      if(c == '%'){
 61d:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 621:	75 0c                	jne    62f <printf+0x54>
        state = '%';
 623:	c7 45 ec 25 00 00 00 	movl   $0x25,-0x14(%ebp)
 62a:	e9 27 01 00 00       	jmp    756 <printf+0x17b>
      } else {
        putc(fd, c);
 62f:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 632:	0f be c0             	movsbl %al,%eax
 635:	83 ec 08             	sub    $0x8,%esp
 638:	50                   	push   %eax
 639:	ff 75 08             	pushl  0x8(%ebp)
 63c:	e8 be fe ff ff       	call   4ff <putc>
 641:	83 c4 10             	add    $0x10,%esp
 644:	e9 0d 01 00 00       	jmp    756 <printf+0x17b>
      }
    } else if(state == '%'){
 649:	83 7d ec 25          	cmpl   $0x25,-0x14(%ebp)
 64d:	0f 85 03 01 00 00    	jne    756 <printf+0x17b>
      if(c == 'd'){
 653:	83 7d e4 64          	cmpl   $0x64,-0x1c(%ebp)
 657:	75 1e                	jne    677 <printf+0x9c>
        printint(fd, *ap, 10, 1);
 659:	8b 45 e8             	mov    -0x18(%ebp),%eax
 65c:	8b 00                	mov    (%eax),%eax
 65e:	6a 01                	push   $0x1
 660:	6a 0a                	push   $0xa
 662:	50                   	push   %eax
 663:	ff 75 08             	pushl  0x8(%ebp)
 666:	e8 bb fe ff ff       	call   526 <printint>
 66b:	83 c4 10             	add    $0x10,%esp
        ap++;
 66e:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 672:	e9 d8 00 00 00       	jmp    74f <printf+0x174>
      } else if(c == 'x' || c == 'p'){
 677:	83 7d e4 78          	cmpl   $0x78,-0x1c(%ebp)
 67b:	74 06                	je     683 <printf+0xa8>
 67d:	83 7d e4 70          	cmpl   $0x70,-0x1c(%ebp)
 681:	75 1e                	jne    6a1 <printf+0xc6>
        printint(fd, *ap, 16, 0);
 683:	8b 45 e8             	mov    -0x18(%ebp),%eax
 686:	8b 00                	mov    (%eax),%eax
 688:	6a 00                	push   $0x0
 68a:	6a 10                	push   $0x10
 68c:	50                   	push   %eax
 68d:	ff 75 08             	pushl  0x8(%ebp)
 690:	e8 91 fe ff ff       	call   526 <printint>
 695:	83 c4 10             	add    $0x10,%esp
        ap++;
 698:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 69c:	e9 ae 00 00 00       	jmp    74f <printf+0x174>
      } else if(c == 's'){
 6a1:	83 7d e4 73          	cmpl   $0x73,-0x1c(%ebp)
 6a5:	75 43                	jne    6ea <printf+0x10f>
        s = (char*)*ap;
 6a7:	8b 45 e8             	mov    -0x18(%ebp),%eax
 6aa:	8b 00                	mov    (%eax),%eax
 6ac:	89 45 f4             	mov    %eax,-0xc(%ebp)
        ap++;
 6af:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
        if(s == 0)
 6b3:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 6b7:	75 25                	jne    6de <printf+0x103>
          s = "(null)";
 6b9:	c7 45 f4 29 0a 00 00 	movl   $0xa29,-0xc(%ebp)
        while(*s != 0){
 6c0:	eb 1c                	jmp    6de <printf+0x103>
          putc(fd, *s);
 6c2:	8b 45 f4             	mov    -0xc(%ebp),%eax
 6c5:	0f b6 00             	movzbl (%eax),%eax
 6c8:	0f be c0             	movsbl %al,%eax
 6cb:	83 ec 08             	sub    $0x8,%esp
 6ce:	50                   	push   %eax
 6cf:	ff 75 08             	pushl  0x8(%ebp)
 6d2:	e8 28 fe ff ff       	call   4ff <putc>
 6d7:	83 c4 10             	add    $0x10,%esp
          s++;
 6da:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
        while(*s != 0){
 6de:	8b 45 f4             	mov    -0xc(%ebp),%eax
 6e1:	0f b6 00             	movzbl (%eax),%eax
 6e4:	84 c0                	test   %al,%al
 6e6:	75 da                	jne    6c2 <printf+0xe7>
 6e8:	eb 65                	jmp    74f <printf+0x174>
        }
      } else if(c == 'c'){
 6ea:	83 7d e4 63          	cmpl   $0x63,-0x1c(%ebp)
 6ee:	75 1d                	jne    70d <printf+0x132>
        putc(fd, *ap);
 6f0:	8b 45 e8             	mov    -0x18(%ebp),%eax
 6f3:	8b 00                	mov    (%eax),%eax
 6f5:	0f be c0             	movsbl %al,%eax
 6f8:	83 ec 08             	sub    $0x8,%esp
 6fb:	50                   	push   %eax
 6fc:	ff 75 08             	pushl  0x8(%ebp)
 6ff:	e8 fb fd ff ff       	call   4ff <putc>
 704:	83 c4 10             	add    $0x10,%esp
        ap++;
 707:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 70b:	eb 42                	jmp    74f <printf+0x174>
      } else if(c == '%'){
 70d:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 711:	75 17                	jne    72a <printf+0x14f>
        putc(fd, c);
 713:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 716:	0f be c0             	movsbl %al,%eax
 719:	83 ec 08             	sub    $0x8,%esp
 71c:	50                   	push   %eax
 71d:	ff 75 08             	pushl  0x8(%ebp)
 720:	e8 da fd ff ff       	call   4ff <putc>
 725:	83 c4 10             	add    $0x10,%esp
 728:	eb 25                	jmp    74f <printf+0x174>
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 72a:	83 ec 08             	sub    $0x8,%esp
 72d:	6a 25                	push   $0x25
 72f:	ff 75 08             	pushl  0x8(%ebp)
 732:	e8 c8 fd ff ff       	call   4ff <putc>
 737:	83 c4 10             	add    $0x10,%esp
        putc(fd, c);
 73a:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 73d:	0f be c0             	movsbl %al,%eax
 740:	83 ec 08             	sub    $0x8,%esp
 743:	50                   	push   %eax
 744:	ff 75 08             	pushl  0x8(%ebp)
 747:	e8 b3 fd ff ff       	call   4ff <putc>
 74c:	83 c4 10             	add    $0x10,%esp
      }
      state = 0;
 74f:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  for(i = 0; fmt[i]; i++){
 756:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
 75a:	8b 55 0c             	mov    0xc(%ebp),%edx
 75d:	8b 45 f0             	mov    -0x10(%ebp),%eax
 760:	01 d0                	add    %edx,%eax
 762:	0f b6 00             	movzbl (%eax),%eax
 765:	84 c0                	test   %al,%al
 767:	0f 85 94 fe ff ff    	jne    601 <printf+0x26>
    }
  }
}
 76d:	90                   	nop
 76e:	90                   	nop
 76f:	c9                   	leave  
 770:	c3                   	ret    

00000771 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 771:	f3 0f 1e fb          	endbr32 
 775:	55                   	push   %ebp
 776:	89 e5                	mov    %esp,%ebp
 778:	83 ec 10             	sub    $0x10,%esp
  Header *bp, *p;

  bp = (Header*)ap - 1;
 77b:	8b 45 08             	mov    0x8(%ebp),%eax
 77e:	83 e8 08             	sub    $0x8,%eax
 781:	89 45 f8             	mov    %eax,-0x8(%ebp)
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 784:	a1 c8 0c 00 00       	mov    0xcc8,%eax
 789:	89 45 fc             	mov    %eax,-0x4(%ebp)
 78c:	eb 24                	jmp    7b2 <free+0x41>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 78e:	8b 45 fc             	mov    -0x4(%ebp),%eax
 791:	8b 00                	mov    (%eax),%eax
 793:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 796:	72 12                	jb     7aa <free+0x39>
 798:	8b 45 f8             	mov    -0x8(%ebp),%eax
 79b:	3b 45 fc             	cmp    -0x4(%ebp),%eax
 79e:	77 24                	ja     7c4 <free+0x53>
 7a0:	8b 45 fc             	mov    -0x4(%ebp),%eax
 7a3:	8b 00                	mov    (%eax),%eax
 7a5:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 7a8:	72 1a                	jb     7c4 <free+0x53>
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 7aa:	8b 45 fc             	mov    -0x4(%ebp),%eax
 7ad:	8b 00                	mov    (%eax),%eax
 7af:	89 45 fc             	mov    %eax,-0x4(%ebp)
 7b2:	8b 45 f8             	mov    -0x8(%ebp),%eax
 7b5:	3b 45 fc             	cmp    -0x4(%ebp),%eax
 7b8:	76 d4                	jbe    78e <free+0x1d>
 7ba:	8b 45 fc             	mov    -0x4(%ebp),%eax
 7bd:	8b 00                	mov    (%eax),%eax
 7bf:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 7c2:	73 ca                	jae    78e <free+0x1d>
      break;
  if(bp + bp->s.size == p->s.ptr){
 7c4:	8b 45 f8             	mov    -0x8(%ebp),%eax
 7c7:	8b 40 04             	mov    0x4(%eax),%eax
 7ca:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 7d1:	8b 45 f8             	mov    -0x8(%ebp),%eax
 7d4:	01 c2                	add    %eax,%edx
 7d6:	8b 45 fc             	mov    -0x4(%ebp),%eax
 7d9:	8b 00                	mov    (%eax),%eax
 7db:	39 c2                	cmp    %eax,%edx
 7dd:	75 24                	jne    803 <free+0x92>
    bp->s.size += p->s.ptr->s.size;
 7df:	8b 45 f8             	mov    -0x8(%ebp),%eax
 7e2:	8b 50 04             	mov    0x4(%eax),%edx
 7e5:	8b 45 fc             	mov    -0x4(%ebp),%eax
 7e8:	8b 00                	mov    (%eax),%eax
 7ea:	8b 40 04             	mov    0x4(%eax),%eax
 7ed:	01 c2                	add    %eax,%edx
 7ef:	8b 45 f8             	mov    -0x8(%ebp),%eax
 7f2:	89 50 04             	mov    %edx,0x4(%eax)
    bp->s.ptr = p->s.ptr->s.ptr;
 7f5:	8b 45 fc             	mov    -0x4(%ebp),%eax
 7f8:	8b 00                	mov    (%eax),%eax
 7fa:	8b 10                	mov    (%eax),%edx
 7fc:	8b 45 f8             	mov    -0x8(%ebp),%eax
 7ff:	89 10                	mov    %edx,(%eax)
 801:	eb 0a                	jmp    80d <free+0x9c>
  } else
    bp->s.ptr = p->s.ptr;
 803:	8b 45 fc             	mov    -0x4(%ebp),%eax
 806:	8b 10                	mov    (%eax),%edx
 808:	8b 45 f8             	mov    -0x8(%ebp),%eax
 80b:	89 10                	mov    %edx,(%eax)
  if(p + p->s.size == bp){
 80d:	8b 45 fc             	mov    -0x4(%ebp),%eax
 810:	8b 40 04             	mov    0x4(%eax),%eax
 813:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 81a:	8b 45 fc             	mov    -0x4(%ebp),%eax
 81d:	01 d0                	add    %edx,%eax
 81f:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 822:	75 20                	jne    844 <free+0xd3>
    p->s.size += bp->s.size;
 824:	8b 45 fc             	mov    -0x4(%ebp),%eax
 827:	8b 50 04             	mov    0x4(%eax),%edx
 82a:	8b 45 f8             	mov    -0x8(%ebp),%eax
 82d:	8b 40 04             	mov    0x4(%eax),%eax
 830:	01 c2                	add    %eax,%edx
 832:	8b 45 fc             	mov    -0x4(%ebp),%eax
 835:	89 50 04             	mov    %edx,0x4(%eax)
    p->s.ptr = bp->s.ptr;
 838:	8b 45 f8             	mov    -0x8(%ebp),%eax
 83b:	8b 10                	mov    (%eax),%edx
 83d:	8b 45 fc             	mov    -0x4(%ebp),%eax
 840:	89 10                	mov    %edx,(%eax)
 842:	eb 08                	jmp    84c <free+0xdb>
  } else
    p->s.ptr = bp;
 844:	8b 45 fc             	mov    -0x4(%ebp),%eax
 847:	8b 55 f8             	mov    -0x8(%ebp),%edx
 84a:	89 10                	mov    %edx,(%eax)
  freep = p;
 84c:	8b 45 fc             	mov    -0x4(%ebp),%eax
 84f:	a3 c8 0c 00 00       	mov    %eax,0xcc8
}
 854:	90                   	nop
 855:	c9                   	leave  
 856:	c3                   	ret    

00000857 <morecore>:

static Header*
morecore(uint nu)
{
 857:	f3 0f 1e fb          	endbr32 
 85b:	55                   	push   %ebp
 85c:	89 e5                	mov    %esp,%ebp
 85e:	83 ec 18             	sub    $0x18,%esp
  char *p;
  Header *hp;

  if(nu < 4096)
 861:	81 7d 08 ff 0f 00 00 	cmpl   $0xfff,0x8(%ebp)
 868:	77 07                	ja     871 <morecore+0x1a>
    nu = 4096;
 86a:	c7 45 08 00 10 00 00 	movl   $0x1000,0x8(%ebp)
  p = sbrk(nu * sizeof(Header));
 871:	8b 45 08             	mov    0x8(%ebp),%eax
 874:	c1 e0 03             	shl    $0x3,%eax
 877:	83 ec 0c             	sub    $0xc,%esp
 87a:	50                   	push   %eax
 87b:	e8 3f fc ff ff       	call   4bf <sbrk>
 880:	83 c4 10             	add    $0x10,%esp
 883:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(p == (char*)-1)
 886:	83 7d f4 ff          	cmpl   $0xffffffff,-0xc(%ebp)
 88a:	75 07                	jne    893 <morecore+0x3c>
    return 0;
 88c:	b8 00 00 00 00       	mov    $0x0,%eax
 891:	eb 26                	jmp    8b9 <morecore+0x62>
  hp = (Header*)p;
 893:	8b 45 f4             	mov    -0xc(%ebp),%eax
 896:	89 45 f0             	mov    %eax,-0x10(%ebp)
  hp->s.size = nu;
 899:	8b 45 f0             	mov    -0x10(%ebp),%eax
 89c:	8b 55 08             	mov    0x8(%ebp),%edx
 89f:	89 50 04             	mov    %edx,0x4(%eax)
  free((void*)(hp + 1));
 8a2:	8b 45 f0             	mov    -0x10(%ebp),%eax
 8a5:	83 c0 08             	add    $0x8,%eax
 8a8:	83 ec 0c             	sub    $0xc,%esp
 8ab:	50                   	push   %eax
 8ac:	e8 c0 fe ff ff       	call   771 <free>
 8b1:	83 c4 10             	add    $0x10,%esp
  return freep;
 8b4:	a1 c8 0c 00 00       	mov    0xcc8,%eax
}
 8b9:	c9                   	leave  
 8ba:	c3                   	ret    

000008bb <malloc>:

void*
malloc(uint nbytes)
{
 8bb:	f3 0f 1e fb          	endbr32 
 8bf:	55                   	push   %ebp
 8c0:	89 e5                	mov    %esp,%ebp
 8c2:	83 ec 18             	sub    $0x18,%esp
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 8c5:	8b 45 08             	mov    0x8(%ebp),%eax
 8c8:	83 c0 07             	add    $0x7,%eax
 8cb:	c1 e8 03             	shr    $0x3,%eax
 8ce:	83 c0 01             	add    $0x1,%eax
 8d1:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if((prevp = freep) == 0){
 8d4:	a1 c8 0c 00 00       	mov    0xcc8,%eax
 8d9:	89 45 f0             	mov    %eax,-0x10(%ebp)
 8dc:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 8e0:	75 23                	jne    905 <malloc+0x4a>
    base.s.ptr = freep = prevp = &base;
 8e2:	c7 45 f0 c0 0c 00 00 	movl   $0xcc0,-0x10(%ebp)
 8e9:	8b 45 f0             	mov    -0x10(%ebp),%eax
 8ec:	a3 c8 0c 00 00       	mov    %eax,0xcc8
 8f1:	a1 c8 0c 00 00       	mov    0xcc8,%eax
 8f6:	a3 c0 0c 00 00       	mov    %eax,0xcc0
    base.s.size = 0;
 8fb:	c7 05 c4 0c 00 00 00 	movl   $0x0,0xcc4
 902:	00 00 00 
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 905:	8b 45 f0             	mov    -0x10(%ebp),%eax
 908:	8b 00                	mov    (%eax),%eax
 90a:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 90d:	8b 45 f4             	mov    -0xc(%ebp),%eax
 910:	8b 40 04             	mov    0x4(%eax),%eax
 913:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 916:	77 4d                	ja     965 <malloc+0xaa>
      if(p->s.size == nunits)
 918:	8b 45 f4             	mov    -0xc(%ebp),%eax
 91b:	8b 40 04             	mov    0x4(%eax),%eax
 91e:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 921:	75 0c                	jne    92f <malloc+0x74>
        prevp->s.ptr = p->s.ptr;
 923:	8b 45 f4             	mov    -0xc(%ebp),%eax
 926:	8b 10                	mov    (%eax),%edx
 928:	8b 45 f0             	mov    -0x10(%ebp),%eax
 92b:	89 10                	mov    %edx,(%eax)
 92d:	eb 26                	jmp    955 <malloc+0x9a>
      else {
        p->s.size -= nunits;
 92f:	8b 45 f4             	mov    -0xc(%ebp),%eax
 932:	8b 40 04             	mov    0x4(%eax),%eax
 935:	2b 45 ec             	sub    -0x14(%ebp),%eax
 938:	89 c2                	mov    %eax,%edx
 93a:	8b 45 f4             	mov    -0xc(%ebp),%eax
 93d:	89 50 04             	mov    %edx,0x4(%eax)
        p += p->s.size;
 940:	8b 45 f4             	mov    -0xc(%ebp),%eax
 943:	8b 40 04             	mov    0x4(%eax),%eax
 946:	c1 e0 03             	shl    $0x3,%eax
 949:	01 45 f4             	add    %eax,-0xc(%ebp)
        p->s.size = nunits;
 94c:	8b 45 f4             	mov    -0xc(%ebp),%eax
 94f:	8b 55 ec             	mov    -0x14(%ebp),%edx
 952:	89 50 04             	mov    %edx,0x4(%eax)
      }
      freep = prevp;
 955:	8b 45 f0             	mov    -0x10(%ebp),%eax
 958:	a3 c8 0c 00 00       	mov    %eax,0xcc8
      return (void*)(p + 1);
 95d:	8b 45 f4             	mov    -0xc(%ebp),%eax
 960:	83 c0 08             	add    $0x8,%eax
 963:	eb 3b                	jmp    9a0 <malloc+0xe5>
    }
    if(p == freep)
 965:	a1 c8 0c 00 00       	mov    0xcc8,%eax
 96a:	39 45 f4             	cmp    %eax,-0xc(%ebp)
 96d:	75 1e                	jne    98d <malloc+0xd2>
      if((p = morecore(nunits)) == 0)
 96f:	83 ec 0c             	sub    $0xc,%esp
 972:	ff 75 ec             	pushl  -0x14(%ebp)
 975:	e8 dd fe ff ff       	call   857 <morecore>
 97a:	83 c4 10             	add    $0x10,%esp
 97d:	89 45 f4             	mov    %eax,-0xc(%ebp)
 980:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 984:	75 07                	jne    98d <malloc+0xd2>
        return 0;
 986:	b8 00 00 00 00       	mov    $0x0,%eax
 98b:	eb 13                	jmp    9a0 <malloc+0xe5>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 98d:	8b 45 f4             	mov    -0xc(%ebp),%eax
 990:	89 45 f0             	mov    %eax,-0x10(%ebp)
 993:	8b 45 f4             	mov    -0xc(%ebp),%eax
 996:	8b 00                	mov    (%eax),%eax
 998:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 99b:	e9 6d ff ff ff       	jmp    90d <malloc+0x52>
  }
}
 9a0:	c9                   	leave  
 9a1:	c3                   	ret    
