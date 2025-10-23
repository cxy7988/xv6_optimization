
_shutdown:     file format elf32-i386


Disassembly of section .text:

00000000 <main>:
#include "stat.h"
#include "user.h"

int 
main(int argc, char * argv[])
{
   0:	f3 0f 1e fb          	endbr32 
   4:	8d 4c 24 04          	lea    0x4(%esp),%ecx
   8:	83 e4 f0             	and    $0xfffffff0,%esp
   b:	ff 71 fc             	pushl  -0x4(%ecx)
   e:	55                   	push   %ebp
   f:	89 e5                	mov    %esp,%ebp
  11:	51                   	push   %ecx
  12:	83 ec 04             	sub    $0x4,%esp
    printf(1, "\nBYEBYE XV6~\n\n");
  15:	83 ec 08             	sub    $0x8,%esp
  18:	68 17 08 00 00       	push   $0x817
  1d:	6a 01                	push   $0x1
  1f:	e8 2c 04 00 00       	call   450 <printf>
  24:	83 c4 10             	add    $0x10,%esp
    shutdown();
  27:	e8 20 03 00 00       	call   34c <shutdown>

    exit(); //return 0;
  2c:	e8 7b 02 00 00       	call   2ac <exit>

00000031 <stosb>:
               "cc");
}

static inline void
stosb(void *addr, int data, int cnt)
{
  31:	55                   	push   %ebp
  32:	89 e5                	mov    %esp,%ebp
  34:	57                   	push   %edi
  35:	53                   	push   %ebx
  asm volatile("cld; rep stosb" :
  36:	8b 4d 08             	mov    0x8(%ebp),%ecx
  39:	8b 55 10             	mov    0x10(%ebp),%edx
  3c:	8b 45 0c             	mov    0xc(%ebp),%eax
  3f:	89 cb                	mov    %ecx,%ebx
  41:	89 df                	mov    %ebx,%edi
  43:	89 d1                	mov    %edx,%ecx
  45:	fc                   	cld    
  46:	f3 aa                	rep stos %al,%es:(%edi)
  48:	89 ca                	mov    %ecx,%edx
  4a:	89 fb                	mov    %edi,%ebx
  4c:	89 5d 08             	mov    %ebx,0x8(%ebp)
  4f:	89 55 10             	mov    %edx,0x10(%ebp)
               "=D" (addr), "=c" (cnt) :
               "0" (addr), "1" (cnt), "a" (data) :
               "memory", "cc");
}
  52:	90                   	nop
  53:	5b                   	pop    %ebx
  54:	5f                   	pop    %edi
  55:	5d                   	pop    %ebp
  56:	c3                   	ret    

00000057 <strcpy>:
#include "user.h"
#include "x86.h"

char*
strcpy(char *s, char *t)
{
  57:	f3 0f 1e fb          	endbr32 
  5b:	55                   	push   %ebp
  5c:	89 e5                	mov    %esp,%ebp
  5e:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
  61:	8b 45 08             	mov    0x8(%ebp),%eax
  64:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while((*s++ = *t++) != 0)
  67:	90                   	nop
  68:	8b 55 0c             	mov    0xc(%ebp),%edx
  6b:	8d 42 01             	lea    0x1(%edx),%eax
  6e:	89 45 0c             	mov    %eax,0xc(%ebp)
  71:	8b 45 08             	mov    0x8(%ebp),%eax
  74:	8d 48 01             	lea    0x1(%eax),%ecx
  77:	89 4d 08             	mov    %ecx,0x8(%ebp)
  7a:	0f b6 12             	movzbl (%edx),%edx
  7d:	88 10                	mov    %dl,(%eax)
  7f:	0f b6 00             	movzbl (%eax),%eax
  82:	84 c0                	test   %al,%al
  84:	75 e2                	jne    68 <strcpy+0x11>
    ;
  return os;
  86:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
  89:	c9                   	leave  
  8a:	c3                   	ret    

0000008b <strcmp>:

int
strcmp(const char *p, const char *q)
{
  8b:	f3 0f 1e fb          	endbr32 
  8f:	55                   	push   %ebp
  90:	89 e5                	mov    %esp,%ebp
  while(*p && *p == *q)
  92:	eb 08                	jmp    9c <strcmp+0x11>
    p++, q++;
  94:	83 45 08 01          	addl   $0x1,0x8(%ebp)
  98:	83 45 0c 01          	addl   $0x1,0xc(%ebp)
  while(*p && *p == *q)
  9c:	8b 45 08             	mov    0x8(%ebp),%eax
  9f:	0f b6 00             	movzbl (%eax),%eax
  a2:	84 c0                	test   %al,%al
  a4:	74 10                	je     b6 <strcmp+0x2b>
  a6:	8b 45 08             	mov    0x8(%ebp),%eax
  a9:	0f b6 10             	movzbl (%eax),%edx
  ac:	8b 45 0c             	mov    0xc(%ebp),%eax
  af:	0f b6 00             	movzbl (%eax),%eax
  b2:	38 c2                	cmp    %al,%dl
  b4:	74 de                	je     94 <strcmp+0x9>
  return (uchar)*p - (uchar)*q;
  b6:	8b 45 08             	mov    0x8(%ebp),%eax
  b9:	0f b6 00             	movzbl (%eax),%eax
  bc:	0f b6 d0             	movzbl %al,%edx
  bf:	8b 45 0c             	mov    0xc(%ebp),%eax
  c2:	0f b6 00             	movzbl (%eax),%eax
  c5:	0f b6 c0             	movzbl %al,%eax
  c8:	29 c2                	sub    %eax,%edx
  ca:	89 d0                	mov    %edx,%eax
}
  cc:	5d                   	pop    %ebp
  cd:	c3                   	ret    

000000ce <strlen>:

uint
strlen(char *s)
{
  ce:	f3 0f 1e fb          	endbr32 
  d2:	55                   	push   %ebp
  d3:	89 e5                	mov    %esp,%ebp
  d5:	83 ec 10             	sub    $0x10,%esp
  int n;

  for(n = 0; s[n]; n++)
  d8:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  df:	eb 04                	jmp    e5 <strlen+0x17>
  e1:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
  e5:	8b 55 fc             	mov    -0x4(%ebp),%edx
  e8:	8b 45 08             	mov    0x8(%ebp),%eax
  eb:	01 d0                	add    %edx,%eax
  ed:	0f b6 00             	movzbl (%eax),%eax
  f0:	84 c0                	test   %al,%al
  f2:	75 ed                	jne    e1 <strlen+0x13>
    ;
  return n;
  f4:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
  f7:	c9                   	leave  
  f8:	c3                   	ret    

000000f9 <memset>:

void*
memset(void *dst, int c, uint n)
{
  f9:	f3 0f 1e fb          	endbr32 
  fd:	55                   	push   %ebp
  fe:	89 e5                	mov    %esp,%ebp
  stosb(dst, c, n);
 100:	8b 45 10             	mov    0x10(%ebp),%eax
 103:	50                   	push   %eax
 104:	ff 75 0c             	pushl  0xc(%ebp)
 107:	ff 75 08             	pushl  0x8(%ebp)
 10a:	e8 22 ff ff ff       	call   31 <stosb>
 10f:	83 c4 0c             	add    $0xc,%esp
  return dst;
 112:	8b 45 08             	mov    0x8(%ebp),%eax
}
 115:	c9                   	leave  
 116:	c3                   	ret    

00000117 <strchr>:

char*
strchr(const char *s, char c)
{
 117:	f3 0f 1e fb          	endbr32 
 11b:	55                   	push   %ebp
 11c:	89 e5                	mov    %esp,%ebp
 11e:	83 ec 04             	sub    $0x4,%esp
 121:	8b 45 0c             	mov    0xc(%ebp),%eax
 124:	88 45 fc             	mov    %al,-0x4(%ebp)
  for(; *s; s++)
 127:	eb 14                	jmp    13d <strchr+0x26>
    if(*s == c)
 129:	8b 45 08             	mov    0x8(%ebp),%eax
 12c:	0f b6 00             	movzbl (%eax),%eax
 12f:	38 45 fc             	cmp    %al,-0x4(%ebp)
 132:	75 05                	jne    139 <strchr+0x22>
      return (char*)s;
 134:	8b 45 08             	mov    0x8(%ebp),%eax
 137:	eb 13                	jmp    14c <strchr+0x35>
  for(; *s; s++)
 139:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 13d:	8b 45 08             	mov    0x8(%ebp),%eax
 140:	0f b6 00             	movzbl (%eax),%eax
 143:	84 c0                	test   %al,%al
 145:	75 e2                	jne    129 <strchr+0x12>
  return 0;
 147:	b8 00 00 00 00       	mov    $0x0,%eax
}
 14c:	c9                   	leave  
 14d:	c3                   	ret    

0000014e <gets>:

char*
gets(char *buf, int max)
{
 14e:	f3 0f 1e fb          	endbr32 
 152:	55                   	push   %ebp
 153:	89 e5                	mov    %esp,%ebp
 155:	83 ec 18             	sub    $0x18,%esp
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 158:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
 15f:	eb 42                	jmp    1a3 <gets+0x55>
    cc = read(0, &c, 1);
 161:	83 ec 04             	sub    $0x4,%esp
 164:	6a 01                	push   $0x1
 166:	8d 45 ef             	lea    -0x11(%ebp),%eax
 169:	50                   	push   %eax
 16a:	6a 00                	push   $0x0
 16c:	e8 53 01 00 00       	call   2c4 <read>
 171:	83 c4 10             	add    $0x10,%esp
 174:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(cc < 1)
 177:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 17b:	7e 33                	jle    1b0 <gets+0x62>
      break;
    buf[i++] = c;
 17d:	8b 45 f4             	mov    -0xc(%ebp),%eax
 180:	8d 50 01             	lea    0x1(%eax),%edx
 183:	89 55 f4             	mov    %edx,-0xc(%ebp)
 186:	89 c2                	mov    %eax,%edx
 188:	8b 45 08             	mov    0x8(%ebp),%eax
 18b:	01 c2                	add    %eax,%edx
 18d:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 191:	88 02                	mov    %al,(%edx)
    if(c == '\n' || c == '\r')
 193:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 197:	3c 0a                	cmp    $0xa,%al
 199:	74 16                	je     1b1 <gets+0x63>
 19b:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 19f:	3c 0d                	cmp    $0xd,%al
 1a1:	74 0e                	je     1b1 <gets+0x63>
  for(i=0; i+1 < max; ){
 1a3:	8b 45 f4             	mov    -0xc(%ebp),%eax
 1a6:	83 c0 01             	add    $0x1,%eax
 1a9:	39 45 0c             	cmp    %eax,0xc(%ebp)
 1ac:	7f b3                	jg     161 <gets+0x13>
 1ae:	eb 01                	jmp    1b1 <gets+0x63>
      break;
 1b0:	90                   	nop
      break;
  }
  buf[i] = '\0';
 1b1:	8b 55 f4             	mov    -0xc(%ebp),%edx
 1b4:	8b 45 08             	mov    0x8(%ebp),%eax
 1b7:	01 d0                	add    %edx,%eax
 1b9:	c6 00 00             	movb   $0x0,(%eax)
  return buf;
 1bc:	8b 45 08             	mov    0x8(%ebp),%eax
}
 1bf:	c9                   	leave  
 1c0:	c3                   	ret    

000001c1 <stat>:

int
stat(char *n, struct stat *st)
{
 1c1:	f3 0f 1e fb          	endbr32 
 1c5:	55                   	push   %ebp
 1c6:	89 e5                	mov    %esp,%ebp
 1c8:	83 ec 18             	sub    $0x18,%esp
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 1cb:	83 ec 08             	sub    $0x8,%esp
 1ce:	6a 00                	push   $0x0
 1d0:	ff 75 08             	pushl  0x8(%ebp)
 1d3:	e8 14 01 00 00       	call   2ec <open>
 1d8:	83 c4 10             	add    $0x10,%esp
 1db:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(fd < 0)
 1de:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 1e2:	79 07                	jns    1eb <stat+0x2a>
    return -1;
 1e4:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
 1e9:	eb 25                	jmp    210 <stat+0x4f>
  r = fstat(fd, st);
 1eb:	83 ec 08             	sub    $0x8,%esp
 1ee:	ff 75 0c             	pushl  0xc(%ebp)
 1f1:	ff 75 f4             	pushl  -0xc(%ebp)
 1f4:	e8 0b 01 00 00       	call   304 <fstat>
 1f9:	83 c4 10             	add    $0x10,%esp
 1fc:	89 45 f0             	mov    %eax,-0x10(%ebp)
  close(fd);
 1ff:	83 ec 0c             	sub    $0xc,%esp
 202:	ff 75 f4             	pushl  -0xc(%ebp)
 205:	e8 ca 00 00 00       	call   2d4 <close>
 20a:	83 c4 10             	add    $0x10,%esp
  return r;
 20d:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
 210:	c9                   	leave  
 211:	c3                   	ret    

00000212 <atoi>:

int
atoi(const char *s)
{
 212:	f3 0f 1e fb          	endbr32 
 216:	55                   	push   %ebp
 217:	89 e5                	mov    %esp,%ebp
 219:	83 ec 10             	sub    $0x10,%esp
  int n;

  n = 0;
 21c:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 223:	eb 25                	jmp    24a <atoi+0x38>
    n = n*10 + *s++ - '0';
 225:	8b 55 fc             	mov    -0x4(%ebp),%edx
 228:	89 d0                	mov    %edx,%eax
 22a:	c1 e0 02             	shl    $0x2,%eax
 22d:	01 d0                	add    %edx,%eax
 22f:	01 c0                	add    %eax,%eax
 231:	89 c1                	mov    %eax,%ecx
 233:	8b 45 08             	mov    0x8(%ebp),%eax
 236:	8d 50 01             	lea    0x1(%eax),%edx
 239:	89 55 08             	mov    %edx,0x8(%ebp)
 23c:	0f b6 00             	movzbl (%eax),%eax
 23f:	0f be c0             	movsbl %al,%eax
 242:	01 c8                	add    %ecx,%eax
 244:	83 e8 30             	sub    $0x30,%eax
 247:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 24a:	8b 45 08             	mov    0x8(%ebp),%eax
 24d:	0f b6 00             	movzbl (%eax),%eax
 250:	3c 2f                	cmp    $0x2f,%al
 252:	7e 0a                	jle    25e <atoi+0x4c>
 254:	8b 45 08             	mov    0x8(%ebp),%eax
 257:	0f b6 00             	movzbl (%eax),%eax
 25a:	3c 39                	cmp    $0x39,%al
 25c:	7e c7                	jle    225 <atoi+0x13>
  return n;
 25e:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 261:	c9                   	leave  
 262:	c3                   	ret    

00000263 <memmove>:

void*
memmove(void *vdst, void *vsrc, int n)
{
 263:	f3 0f 1e fb          	endbr32 
 267:	55                   	push   %ebp
 268:	89 e5                	mov    %esp,%ebp
 26a:	83 ec 10             	sub    $0x10,%esp
  char *dst, *src;
  
  dst = vdst;
 26d:	8b 45 08             	mov    0x8(%ebp),%eax
 270:	89 45 fc             	mov    %eax,-0x4(%ebp)
  src = vsrc;
 273:	8b 45 0c             	mov    0xc(%ebp),%eax
 276:	89 45 f8             	mov    %eax,-0x8(%ebp)
  while(n-- > 0)
 279:	eb 17                	jmp    292 <memmove+0x2f>
    *dst++ = *src++;
 27b:	8b 55 f8             	mov    -0x8(%ebp),%edx
 27e:	8d 42 01             	lea    0x1(%edx),%eax
 281:	89 45 f8             	mov    %eax,-0x8(%ebp)
 284:	8b 45 fc             	mov    -0x4(%ebp),%eax
 287:	8d 48 01             	lea    0x1(%eax),%ecx
 28a:	89 4d fc             	mov    %ecx,-0x4(%ebp)
 28d:	0f b6 12             	movzbl (%edx),%edx
 290:	88 10                	mov    %dl,(%eax)
  while(n-- > 0)
 292:	8b 45 10             	mov    0x10(%ebp),%eax
 295:	8d 50 ff             	lea    -0x1(%eax),%edx
 298:	89 55 10             	mov    %edx,0x10(%ebp)
 29b:	85 c0                	test   %eax,%eax
 29d:	7f dc                	jg     27b <memmove+0x18>
  return vdst;
 29f:	8b 45 08             	mov    0x8(%ebp),%eax
}
 2a2:	c9                   	leave  
 2a3:	c3                   	ret    

000002a4 <fork>:
  name: \
    movl $SYS_ ## name, %eax; \
    int $T_SYSCALL; \
    ret

SYSCALL(fork)
 2a4:	b8 01 00 00 00       	mov    $0x1,%eax
 2a9:	cd 40                	int    $0x40
 2ab:	c3                   	ret    

000002ac <exit>:
SYSCALL(exit)
 2ac:	b8 02 00 00 00       	mov    $0x2,%eax
 2b1:	cd 40                	int    $0x40
 2b3:	c3                   	ret    

000002b4 <wait>:
SYSCALL(wait)
 2b4:	b8 03 00 00 00       	mov    $0x3,%eax
 2b9:	cd 40                	int    $0x40
 2bb:	c3                   	ret    

000002bc <pipe>:
SYSCALL(pipe)
 2bc:	b8 04 00 00 00       	mov    $0x4,%eax
 2c1:	cd 40                	int    $0x40
 2c3:	c3                   	ret    

000002c4 <read>:
SYSCALL(read)
 2c4:	b8 05 00 00 00       	mov    $0x5,%eax
 2c9:	cd 40                	int    $0x40
 2cb:	c3                   	ret    

000002cc <write>:
SYSCALL(write)
 2cc:	b8 10 00 00 00       	mov    $0x10,%eax
 2d1:	cd 40                	int    $0x40
 2d3:	c3                   	ret    

000002d4 <close>:
SYSCALL(close)
 2d4:	b8 15 00 00 00       	mov    $0x15,%eax
 2d9:	cd 40                	int    $0x40
 2db:	c3                   	ret    

000002dc <kill>:
SYSCALL(kill)
 2dc:	b8 06 00 00 00       	mov    $0x6,%eax
 2e1:	cd 40                	int    $0x40
 2e3:	c3                   	ret    

000002e4 <exec>:
SYSCALL(exec)
 2e4:	b8 07 00 00 00       	mov    $0x7,%eax
 2e9:	cd 40                	int    $0x40
 2eb:	c3                   	ret    

000002ec <open>:
SYSCALL(open)
 2ec:	b8 0f 00 00 00       	mov    $0xf,%eax
 2f1:	cd 40                	int    $0x40
 2f3:	c3                   	ret    

000002f4 <mknod>:
SYSCALL(mknod)
 2f4:	b8 11 00 00 00       	mov    $0x11,%eax
 2f9:	cd 40                	int    $0x40
 2fb:	c3                   	ret    

000002fc <unlink>:
SYSCALL(unlink)
 2fc:	b8 12 00 00 00       	mov    $0x12,%eax
 301:	cd 40                	int    $0x40
 303:	c3                   	ret    

00000304 <fstat>:
SYSCALL(fstat)
 304:	b8 08 00 00 00       	mov    $0x8,%eax
 309:	cd 40                	int    $0x40
 30b:	c3                   	ret    

0000030c <link>:
SYSCALL(link)
 30c:	b8 13 00 00 00       	mov    $0x13,%eax
 311:	cd 40                	int    $0x40
 313:	c3                   	ret    

00000314 <mkdir>:
SYSCALL(mkdir)
 314:	b8 14 00 00 00       	mov    $0x14,%eax
 319:	cd 40                	int    $0x40
 31b:	c3                   	ret    

0000031c <chdir>:
SYSCALL(chdir)
 31c:	b8 09 00 00 00       	mov    $0x9,%eax
 321:	cd 40                	int    $0x40
 323:	c3                   	ret    

00000324 <dup>:
SYSCALL(dup)
 324:	b8 0a 00 00 00       	mov    $0xa,%eax
 329:	cd 40                	int    $0x40
 32b:	c3                   	ret    

0000032c <getpid>:
SYSCALL(getpid)
 32c:	b8 0b 00 00 00       	mov    $0xb,%eax
 331:	cd 40                	int    $0x40
 333:	c3                   	ret    

00000334 <sbrk>:
SYSCALL(sbrk)
 334:	b8 0c 00 00 00       	mov    $0xc,%eax
 339:	cd 40                	int    $0x40
 33b:	c3                   	ret    

0000033c <sleep>:
SYSCALL(sleep)
 33c:	b8 0d 00 00 00       	mov    $0xd,%eax
 341:	cd 40                	int    $0x40
 343:	c3                   	ret    

00000344 <uptime>:
SYSCALL(uptime)
 344:	b8 0e 00 00 00       	mov    $0xe,%eax
 349:	cd 40                	int    $0x40
 34b:	c3                   	ret    

0000034c <shutdown>:
SYSCALL(shutdown)
 34c:	b8 16 00 00 00       	mov    $0x16,%eax
 351:	cd 40                	int    $0x40
 353:	c3                   	ret    

00000354 <enable_sched_trace>:
// CPS3250
SYSCALL(enable_sched_trace)
 354:	b8 17 00 00 00       	mov    $0x17,%eax
 359:	cd 40                	int    $0x40
 35b:	c3                   	ret    

0000035c <set_running_threshold>:
SYSCALL(set_running_threshold)
 35c:	b8 18 00 00 00       	mov    $0x18,%eax
 361:	cd 40                	int    $0x40
 363:	c3                   	ret    

00000364 <set_waiting_threshold>:
SYSCALL(set_waiting_threshold)
 364:	b8 19 00 00 00       	mov    $0x19,%eax
 369:	cd 40                	int    $0x40
 36b:	c3                   	ret    

0000036c <set_rr_binding>:
 36c:	b8 1a 00 00 00       	mov    $0x1a,%eax
 371:	cd 40                	int    $0x40
 373:	c3                   	ret    

00000374 <putc>:
#include "stat.h"
#include "user.h"

static void
putc(int fd, char c)
{
 374:	f3 0f 1e fb          	endbr32 
 378:	55                   	push   %ebp
 379:	89 e5                	mov    %esp,%ebp
 37b:	83 ec 18             	sub    $0x18,%esp
 37e:	8b 45 0c             	mov    0xc(%ebp),%eax
 381:	88 45 f4             	mov    %al,-0xc(%ebp)
  write(fd, &c, 1);
 384:	83 ec 04             	sub    $0x4,%esp
 387:	6a 01                	push   $0x1
 389:	8d 45 f4             	lea    -0xc(%ebp),%eax
 38c:	50                   	push   %eax
 38d:	ff 75 08             	pushl  0x8(%ebp)
 390:	e8 37 ff ff ff       	call   2cc <write>
 395:	83 c4 10             	add    $0x10,%esp
}
 398:	90                   	nop
 399:	c9                   	leave  
 39a:	c3                   	ret    

0000039b <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 39b:	f3 0f 1e fb          	endbr32 
 39f:	55                   	push   %ebp
 3a0:	89 e5                	mov    %esp,%ebp
 3a2:	83 ec 28             	sub    $0x28,%esp
  static char digits[] = "0123456789ABCDEF";
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
 3a5:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  if(sgn && xx < 0){
 3ac:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
 3b0:	74 17                	je     3c9 <printint+0x2e>
 3b2:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
 3b6:	79 11                	jns    3c9 <printint+0x2e>
    neg = 1;
 3b8:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
    x = -xx;
 3bf:	8b 45 0c             	mov    0xc(%ebp),%eax
 3c2:	f7 d8                	neg    %eax
 3c4:	89 45 ec             	mov    %eax,-0x14(%ebp)
 3c7:	eb 06                	jmp    3cf <printint+0x34>
  } else {
    x = xx;
 3c9:	8b 45 0c             	mov    0xc(%ebp),%eax
 3cc:	89 45 ec             	mov    %eax,-0x14(%ebp)
  }

  i = 0;
 3cf:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  do{
    buf[i++] = digits[x % base];
 3d6:	8b 4d 10             	mov    0x10(%ebp),%ecx
 3d9:	8b 45 ec             	mov    -0x14(%ebp),%eax
 3dc:	ba 00 00 00 00       	mov    $0x0,%edx
 3e1:	f7 f1                	div    %ecx
 3e3:	89 d1                	mov    %edx,%ecx
 3e5:	8b 45 f4             	mov    -0xc(%ebp),%eax
 3e8:	8d 50 01             	lea    0x1(%eax),%edx
 3eb:	89 55 f4             	mov    %edx,-0xc(%ebp)
 3ee:	0f b6 91 74 0a 00 00 	movzbl 0xa74(%ecx),%edx
 3f5:	88 54 05 dc          	mov    %dl,-0x24(%ebp,%eax,1)
  }while((x /= base) != 0);
 3f9:	8b 4d 10             	mov    0x10(%ebp),%ecx
 3fc:	8b 45 ec             	mov    -0x14(%ebp),%eax
 3ff:	ba 00 00 00 00       	mov    $0x0,%edx
 404:	f7 f1                	div    %ecx
 406:	89 45 ec             	mov    %eax,-0x14(%ebp)
 409:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 40d:	75 c7                	jne    3d6 <printint+0x3b>
  if(neg)
 40f:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 413:	74 2d                	je     442 <printint+0xa7>
    buf[i++] = '-';
 415:	8b 45 f4             	mov    -0xc(%ebp),%eax
 418:	8d 50 01             	lea    0x1(%eax),%edx
 41b:	89 55 f4             	mov    %edx,-0xc(%ebp)
 41e:	c6 44 05 dc 2d       	movb   $0x2d,-0x24(%ebp,%eax,1)

  while(--i >= 0)
 423:	eb 1d                	jmp    442 <printint+0xa7>
    putc(fd, buf[i]);
 425:	8d 55 dc             	lea    -0x24(%ebp),%edx
 428:	8b 45 f4             	mov    -0xc(%ebp),%eax
 42b:	01 d0                	add    %edx,%eax
 42d:	0f b6 00             	movzbl (%eax),%eax
 430:	0f be c0             	movsbl %al,%eax
 433:	83 ec 08             	sub    $0x8,%esp
 436:	50                   	push   %eax
 437:	ff 75 08             	pushl  0x8(%ebp)
 43a:	e8 35 ff ff ff       	call   374 <putc>
 43f:	83 c4 10             	add    $0x10,%esp
  while(--i >= 0)
 442:	83 6d f4 01          	subl   $0x1,-0xc(%ebp)
 446:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 44a:	79 d9                	jns    425 <printint+0x8a>
}
 44c:	90                   	nop
 44d:	90                   	nop
 44e:	c9                   	leave  
 44f:	c3                   	ret    

00000450 <printf>:

// Print to the given fd. Only understands %d, %x, %p, %s.
void
printf(int fd, char *fmt, ...)
{
 450:	f3 0f 1e fb          	endbr32 
 454:	55                   	push   %ebp
 455:	89 e5                	mov    %esp,%ebp
 457:	83 ec 28             	sub    $0x28,%esp
  char *s;
  int c, i, state;
  uint *ap;

  state = 0;
 45a:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  ap = (uint*)(void*)&fmt + 1;
 461:	8d 45 0c             	lea    0xc(%ebp),%eax
 464:	83 c0 04             	add    $0x4,%eax
 467:	89 45 e8             	mov    %eax,-0x18(%ebp)
  for(i = 0; fmt[i]; i++){
 46a:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
 471:	e9 59 01 00 00       	jmp    5cf <printf+0x17f>
    c = fmt[i] & 0xff;
 476:	8b 55 0c             	mov    0xc(%ebp),%edx
 479:	8b 45 f0             	mov    -0x10(%ebp),%eax
 47c:	01 d0                	add    %edx,%eax
 47e:	0f b6 00             	movzbl (%eax),%eax
 481:	0f be c0             	movsbl %al,%eax
 484:	25 ff 00 00 00       	and    $0xff,%eax
 489:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(state == 0){
 48c:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 490:	75 2c                	jne    4be <printf+0x6e>
      if(c == '%'){
 492:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 496:	75 0c                	jne    4a4 <printf+0x54>
        state = '%';
 498:	c7 45 ec 25 00 00 00 	movl   $0x25,-0x14(%ebp)
 49f:	e9 27 01 00 00       	jmp    5cb <printf+0x17b>
      } else {
        putc(fd, c);
 4a4:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 4a7:	0f be c0             	movsbl %al,%eax
 4aa:	83 ec 08             	sub    $0x8,%esp
 4ad:	50                   	push   %eax
 4ae:	ff 75 08             	pushl  0x8(%ebp)
 4b1:	e8 be fe ff ff       	call   374 <putc>
 4b6:	83 c4 10             	add    $0x10,%esp
 4b9:	e9 0d 01 00 00       	jmp    5cb <printf+0x17b>
      }
    } else if(state == '%'){
 4be:	83 7d ec 25          	cmpl   $0x25,-0x14(%ebp)
 4c2:	0f 85 03 01 00 00    	jne    5cb <printf+0x17b>
      if(c == 'd'){
 4c8:	83 7d e4 64          	cmpl   $0x64,-0x1c(%ebp)
 4cc:	75 1e                	jne    4ec <printf+0x9c>
        printint(fd, *ap, 10, 1);
 4ce:	8b 45 e8             	mov    -0x18(%ebp),%eax
 4d1:	8b 00                	mov    (%eax),%eax
 4d3:	6a 01                	push   $0x1
 4d5:	6a 0a                	push   $0xa
 4d7:	50                   	push   %eax
 4d8:	ff 75 08             	pushl  0x8(%ebp)
 4db:	e8 bb fe ff ff       	call   39b <printint>
 4e0:	83 c4 10             	add    $0x10,%esp
        ap++;
 4e3:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 4e7:	e9 d8 00 00 00       	jmp    5c4 <printf+0x174>
      } else if(c == 'x' || c == 'p'){
 4ec:	83 7d e4 78          	cmpl   $0x78,-0x1c(%ebp)
 4f0:	74 06                	je     4f8 <printf+0xa8>
 4f2:	83 7d e4 70          	cmpl   $0x70,-0x1c(%ebp)
 4f6:	75 1e                	jne    516 <printf+0xc6>
        printint(fd, *ap, 16, 0);
 4f8:	8b 45 e8             	mov    -0x18(%ebp),%eax
 4fb:	8b 00                	mov    (%eax),%eax
 4fd:	6a 00                	push   $0x0
 4ff:	6a 10                	push   $0x10
 501:	50                   	push   %eax
 502:	ff 75 08             	pushl  0x8(%ebp)
 505:	e8 91 fe ff ff       	call   39b <printint>
 50a:	83 c4 10             	add    $0x10,%esp
        ap++;
 50d:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 511:	e9 ae 00 00 00       	jmp    5c4 <printf+0x174>
      } else if(c == 's'){
 516:	83 7d e4 73          	cmpl   $0x73,-0x1c(%ebp)
 51a:	75 43                	jne    55f <printf+0x10f>
        s = (char*)*ap;
 51c:	8b 45 e8             	mov    -0x18(%ebp),%eax
 51f:	8b 00                	mov    (%eax),%eax
 521:	89 45 f4             	mov    %eax,-0xc(%ebp)
        ap++;
 524:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
        if(s == 0)
 528:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 52c:	75 25                	jne    553 <printf+0x103>
          s = "(null)";
 52e:	c7 45 f4 26 08 00 00 	movl   $0x826,-0xc(%ebp)
        while(*s != 0){
 535:	eb 1c                	jmp    553 <printf+0x103>
          putc(fd, *s);
 537:	8b 45 f4             	mov    -0xc(%ebp),%eax
 53a:	0f b6 00             	movzbl (%eax),%eax
 53d:	0f be c0             	movsbl %al,%eax
 540:	83 ec 08             	sub    $0x8,%esp
 543:	50                   	push   %eax
 544:	ff 75 08             	pushl  0x8(%ebp)
 547:	e8 28 fe ff ff       	call   374 <putc>
 54c:	83 c4 10             	add    $0x10,%esp
          s++;
 54f:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
        while(*s != 0){
 553:	8b 45 f4             	mov    -0xc(%ebp),%eax
 556:	0f b6 00             	movzbl (%eax),%eax
 559:	84 c0                	test   %al,%al
 55b:	75 da                	jne    537 <printf+0xe7>
 55d:	eb 65                	jmp    5c4 <printf+0x174>
        }
      } else if(c == 'c'){
 55f:	83 7d e4 63          	cmpl   $0x63,-0x1c(%ebp)
 563:	75 1d                	jne    582 <printf+0x132>
        putc(fd, *ap);
 565:	8b 45 e8             	mov    -0x18(%ebp),%eax
 568:	8b 00                	mov    (%eax),%eax
 56a:	0f be c0             	movsbl %al,%eax
 56d:	83 ec 08             	sub    $0x8,%esp
 570:	50                   	push   %eax
 571:	ff 75 08             	pushl  0x8(%ebp)
 574:	e8 fb fd ff ff       	call   374 <putc>
 579:	83 c4 10             	add    $0x10,%esp
        ap++;
 57c:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 580:	eb 42                	jmp    5c4 <printf+0x174>
      } else if(c == '%'){
 582:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 586:	75 17                	jne    59f <printf+0x14f>
        putc(fd, c);
 588:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 58b:	0f be c0             	movsbl %al,%eax
 58e:	83 ec 08             	sub    $0x8,%esp
 591:	50                   	push   %eax
 592:	ff 75 08             	pushl  0x8(%ebp)
 595:	e8 da fd ff ff       	call   374 <putc>
 59a:	83 c4 10             	add    $0x10,%esp
 59d:	eb 25                	jmp    5c4 <printf+0x174>
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 59f:	83 ec 08             	sub    $0x8,%esp
 5a2:	6a 25                	push   $0x25
 5a4:	ff 75 08             	pushl  0x8(%ebp)
 5a7:	e8 c8 fd ff ff       	call   374 <putc>
 5ac:	83 c4 10             	add    $0x10,%esp
        putc(fd, c);
 5af:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 5b2:	0f be c0             	movsbl %al,%eax
 5b5:	83 ec 08             	sub    $0x8,%esp
 5b8:	50                   	push   %eax
 5b9:	ff 75 08             	pushl  0x8(%ebp)
 5bc:	e8 b3 fd ff ff       	call   374 <putc>
 5c1:	83 c4 10             	add    $0x10,%esp
      }
      state = 0;
 5c4:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  for(i = 0; fmt[i]; i++){
 5cb:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
 5cf:	8b 55 0c             	mov    0xc(%ebp),%edx
 5d2:	8b 45 f0             	mov    -0x10(%ebp),%eax
 5d5:	01 d0                	add    %edx,%eax
 5d7:	0f b6 00             	movzbl (%eax),%eax
 5da:	84 c0                	test   %al,%al
 5dc:	0f 85 94 fe ff ff    	jne    476 <printf+0x26>
    }
  }
}
 5e2:	90                   	nop
 5e3:	90                   	nop
 5e4:	c9                   	leave  
 5e5:	c3                   	ret    

000005e6 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 5e6:	f3 0f 1e fb          	endbr32 
 5ea:	55                   	push   %ebp
 5eb:	89 e5                	mov    %esp,%ebp
 5ed:	83 ec 10             	sub    $0x10,%esp
  Header *bp, *p;

  bp = (Header*)ap - 1;
 5f0:	8b 45 08             	mov    0x8(%ebp),%eax
 5f3:	83 e8 08             	sub    $0x8,%eax
 5f6:	89 45 f8             	mov    %eax,-0x8(%ebp)
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 5f9:	a1 90 0a 00 00       	mov    0xa90,%eax
 5fe:	89 45 fc             	mov    %eax,-0x4(%ebp)
 601:	eb 24                	jmp    627 <free+0x41>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 603:	8b 45 fc             	mov    -0x4(%ebp),%eax
 606:	8b 00                	mov    (%eax),%eax
 608:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 60b:	72 12                	jb     61f <free+0x39>
 60d:	8b 45 f8             	mov    -0x8(%ebp),%eax
 610:	3b 45 fc             	cmp    -0x4(%ebp),%eax
 613:	77 24                	ja     639 <free+0x53>
 615:	8b 45 fc             	mov    -0x4(%ebp),%eax
 618:	8b 00                	mov    (%eax),%eax
 61a:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 61d:	72 1a                	jb     639 <free+0x53>
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 61f:	8b 45 fc             	mov    -0x4(%ebp),%eax
 622:	8b 00                	mov    (%eax),%eax
 624:	89 45 fc             	mov    %eax,-0x4(%ebp)
 627:	8b 45 f8             	mov    -0x8(%ebp),%eax
 62a:	3b 45 fc             	cmp    -0x4(%ebp),%eax
 62d:	76 d4                	jbe    603 <free+0x1d>
 62f:	8b 45 fc             	mov    -0x4(%ebp),%eax
 632:	8b 00                	mov    (%eax),%eax
 634:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 637:	73 ca                	jae    603 <free+0x1d>
      break;
  if(bp + bp->s.size == p->s.ptr){
 639:	8b 45 f8             	mov    -0x8(%ebp),%eax
 63c:	8b 40 04             	mov    0x4(%eax),%eax
 63f:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 646:	8b 45 f8             	mov    -0x8(%ebp),%eax
 649:	01 c2                	add    %eax,%edx
 64b:	8b 45 fc             	mov    -0x4(%ebp),%eax
 64e:	8b 00                	mov    (%eax),%eax
 650:	39 c2                	cmp    %eax,%edx
 652:	75 24                	jne    678 <free+0x92>
    bp->s.size += p->s.ptr->s.size;
 654:	8b 45 f8             	mov    -0x8(%ebp),%eax
 657:	8b 50 04             	mov    0x4(%eax),%edx
 65a:	8b 45 fc             	mov    -0x4(%ebp),%eax
 65d:	8b 00                	mov    (%eax),%eax
 65f:	8b 40 04             	mov    0x4(%eax),%eax
 662:	01 c2                	add    %eax,%edx
 664:	8b 45 f8             	mov    -0x8(%ebp),%eax
 667:	89 50 04             	mov    %edx,0x4(%eax)
    bp->s.ptr = p->s.ptr->s.ptr;
 66a:	8b 45 fc             	mov    -0x4(%ebp),%eax
 66d:	8b 00                	mov    (%eax),%eax
 66f:	8b 10                	mov    (%eax),%edx
 671:	8b 45 f8             	mov    -0x8(%ebp),%eax
 674:	89 10                	mov    %edx,(%eax)
 676:	eb 0a                	jmp    682 <free+0x9c>
  } else
    bp->s.ptr = p->s.ptr;
 678:	8b 45 fc             	mov    -0x4(%ebp),%eax
 67b:	8b 10                	mov    (%eax),%edx
 67d:	8b 45 f8             	mov    -0x8(%ebp),%eax
 680:	89 10                	mov    %edx,(%eax)
  if(p + p->s.size == bp){
 682:	8b 45 fc             	mov    -0x4(%ebp),%eax
 685:	8b 40 04             	mov    0x4(%eax),%eax
 688:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 68f:	8b 45 fc             	mov    -0x4(%ebp),%eax
 692:	01 d0                	add    %edx,%eax
 694:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 697:	75 20                	jne    6b9 <free+0xd3>
    p->s.size += bp->s.size;
 699:	8b 45 fc             	mov    -0x4(%ebp),%eax
 69c:	8b 50 04             	mov    0x4(%eax),%edx
 69f:	8b 45 f8             	mov    -0x8(%ebp),%eax
 6a2:	8b 40 04             	mov    0x4(%eax),%eax
 6a5:	01 c2                	add    %eax,%edx
 6a7:	8b 45 fc             	mov    -0x4(%ebp),%eax
 6aa:	89 50 04             	mov    %edx,0x4(%eax)
    p->s.ptr = bp->s.ptr;
 6ad:	8b 45 f8             	mov    -0x8(%ebp),%eax
 6b0:	8b 10                	mov    (%eax),%edx
 6b2:	8b 45 fc             	mov    -0x4(%ebp),%eax
 6b5:	89 10                	mov    %edx,(%eax)
 6b7:	eb 08                	jmp    6c1 <free+0xdb>
  } else
    p->s.ptr = bp;
 6b9:	8b 45 fc             	mov    -0x4(%ebp),%eax
 6bc:	8b 55 f8             	mov    -0x8(%ebp),%edx
 6bf:	89 10                	mov    %edx,(%eax)
  freep = p;
 6c1:	8b 45 fc             	mov    -0x4(%ebp),%eax
 6c4:	a3 90 0a 00 00       	mov    %eax,0xa90
}
 6c9:	90                   	nop
 6ca:	c9                   	leave  
 6cb:	c3                   	ret    

000006cc <morecore>:

static Header*
morecore(uint nu)
{
 6cc:	f3 0f 1e fb          	endbr32 
 6d0:	55                   	push   %ebp
 6d1:	89 e5                	mov    %esp,%ebp
 6d3:	83 ec 18             	sub    $0x18,%esp
  char *p;
  Header *hp;

  if(nu < 4096)
 6d6:	81 7d 08 ff 0f 00 00 	cmpl   $0xfff,0x8(%ebp)
 6dd:	77 07                	ja     6e6 <morecore+0x1a>
    nu = 4096;
 6df:	c7 45 08 00 10 00 00 	movl   $0x1000,0x8(%ebp)
  p = sbrk(nu * sizeof(Header));
 6e6:	8b 45 08             	mov    0x8(%ebp),%eax
 6e9:	c1 e0 03             	shl    $0x3,%eax
 6ec:	83 ec 0c             	sub    $0xc,%esp
 6ef:	50                   	push   %eax
 6f0:	e8 3f fc ff ff       	call   334 <sbrk>
 6f5:	83 c4 10             	add    $0x10,%esp
 6f8:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(p == (char*)-1)
 6fb:	83 7d f4 ff          	cmpl   $0xffffffff,-0xc(%ebp)
 6ff:	75 07                	jne    708 <morecore+0x3c>
    return 0;
 701:	b8 00 00 00 00       	mov    $0x0,%eax
 706:	eb 26                	jmp    72e <morecore+0x62>
  hp = (Header*)p;
 708:	8b 45 f4             	mov    -0xc(%ebp),%eax
 70b:	89 45 f0             	mov    %eax,-0x10(%ebp)
  hp->s.size = nu;
 70e:	8b 45 f0             	mov    -0x10(%ebp),%eax
 711:	8b 55 08             	mov    0x8(%ebp),%edx
 714:	89 50 04             	mov    %edx,0x4(%eax)
  free((void*)(hp + 1));
 717:	8b 45 f0             	mov    -0x10(%ebp),%eax
 71a:	83 c0 08             	add    $0x8,%eax
 71d:	83 ec 0c             	sub    $0xc,%esp
 720:	50                   	push   %eax
 721:	e8 c0 fe ff ff       	call   5e6 <free>
 726:	83 c4 10             	add    $0x10,%esp
  return freep;
 729:	a1 90 0a 00 00       	mov    0xa90,%eax
}
 72e:	c9                   	leave  
 72f:	c3                   	ret    

00000730 <malloc>:

void*
malloc(uint nbytes)
{
 730:	f3 0f 1e fb          	endbr32 
 734:	55                   	push   %ebp
 735:	89 e5                	mov    %esp,%ebp
 737:	83 ec 18             	sub    $0x18,%esp
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 73a:	8b 45 08             	mov    0x8(%ebp),%eax
 73d:	83 c0 07             	add    $0x7,%eax
 740:	c1 e8 03             	shr    $0x3,%eax
 743:	83 c0 01             	add    $0x1,%eax
 746:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if((prevp = freep) == 0){
 749:	a1 90 0a 00 00       	mov    0xa90,%eax
 74e:	89 45 f0             	mov    %eax,-0x10(%ebp)
 751:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 755:	75 23                	jne    77a <malloc+0x4a>
    base.s.ptr = freep = prevp = &base;
 757:	c7 45 f0 88 0a 00 00 	movl   $0xa88,-0x10(%ebp)
 75e:	8b 45 f0             	mov    -0x10(%ebp),%eax
 761:	a3 90 0a 00 00       	mov    %eax,0xa90
 766:	a1 90 0a 00 00       	mov    0xa90,%eax
 76b:	a3 88 0a 00 00       	mov    %eax,0xa88
    base.s.size = 0;
 770:	c7 05 8c 0a 00 00 00 	movl   $0x0,0xa8c
 777:	00 00 00 
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 77a:	8b 45 f0             	mov    -0x10(%ebp),%eax
 77d:	8b 00                	mov    (%eax),%eax
 77f:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 782:	8b 45 f4             	mov    -0xc(%ebp),%eax
 785:	8b 40 04             	mov    0x4(%eax),%eax
 788:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 78b:	77 4d                	ja     7da <malloc+0xaa>
      if(p->s.size == nunits)
 78d:	8b 45 f4             	mov    -0xc(%ebp),%eax
 790:	8b 40 04             	mov    0x4(%eax),%eax
 793:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 796:	75 0c                	jne    7a4 <malloc+0x74>
        prevp->s.ptr = p->s.ptr;
 798:	8b 45 f4             	mov    -0xc(%ebp),%eax
 79b:	8b 10                	mov    (%eax),%edx
 79d:	8b 45 f0             	mov    -0x10(%ebp),%eax
 7a0:	89 10                	mov    %edx,(%eax)
 7a2:	eb 26                	jmp    7ca <malloc+0x9a>
      else {
        p->s.size -= nunits;
 7a4:	8b 45 f4             	mov    -0xc(%ebp),%eax
 7a7:	8b 40 04             	mov    0x4(%eax),%eax
 7aa:	2b 45 ec             	sub    -0x14(%ebp),%eax
 7ad:	89 c2                	mov    %eax,%edx
 7af:	8b 45 f4             	mov    -0xc(%ebp),%eax
 7b2:	89 50 04             	mov    %edx,0x4(%eax)
        p += p->s.size;
 7b5:	8b 45 f4             	mov    -0xc(%ebp),%eax
 7b8:	8b 40 04             	mov    0x4(%eax),%eax
 7bb:	c1 e0 03             	shl    $0x3,%eax
 7be:	01 45 f4             	add    %eax,-0xc(%ebp)
        p->s.size = nunits;
 7c1:	8b 45 f4             	mov    -0xc(%ebp),%eax
 7c4:	8b 55 ec             	mov    -0x14(%ebp),%edx
 7c7:	89 50 04             	mov    %edx,0x4(%eax)
      }
      freep = prevp;
 7ca:	8b 45 f0             	mov    -0x10(%ebp),%eax
 7cd:	a3 90 0a 00 00       	mov    %eax,0xa90
      return (void*)(p + 1);
 7d2:	8b 45 f4             	mov    -0xc(%ebp),%eax
 7d5:	83 c0 08             	add    $0x8,%eax
 7d8:	eb 3b                	jmp    815 <malloc+0xe5>
    }
    if(p == freep)
 7da:	a1 90 0a 00 00       	mov    0xa90,%eax
 7df:	39 45 f4             	cmp    %eax,-0xc(%ebp)
 7e2:	75 1e                	jne    802 <malloc+0xd2>
      if((p = morecore(nunits)) == 0)
 7e4:	83 ec 0c             	sub    $0xc,%esp
 7e7:	ff 75 ec             	pushl  -0x14(%ebp)
 7ea:	e8 dd fe ff ff       	call   6cc <morecore>
 7ef:	83 c4 10             	add    $0x10,%esp
 7f2:	89 45 f4             	mov    %eax,-0xc(%ebp)
 7f5:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 7f9:	75 07                	jne    802 <malloc+0xd2>
        return 0;
 7fb:	b8 00 00 00 00       	mov    $0x0,%eax
 800:	eb 13                	jmp    815 <malloc+0xe5>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 802:	8b 45 f4             	mov    -0xc(%ebp),%eax
 805:	89 45 f0             	mov    %eax,-0x10(%ebp)
 808:	8b 45 f4             	mov    -0xc(%ebp),%eax
 80b:	8b 00                	mov    (%eax),%eax
 80d:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 810:	e9 6d ff ff ff       	jmp    782 <malloc+0x52>
  }
}
 815:	c9                   	leave  
 816:	c3                   	ret    
