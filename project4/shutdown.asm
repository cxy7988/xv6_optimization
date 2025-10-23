
_shutdown:     file format elf32-i386


Disassembly of section .text:

00000000 <main>:
    }
//-------------end------------------
*/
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
    printf(1, "\nBYEBYE XV6\n\n");
  15:	83 ec 08             	sub    $0x8,%esp
  18:	68 f7 07 00 00       	push   $0x7f7
  1d:	6a 01                	push   $0x1
  1f:	e8 0c 04 00 00       	call   430 <printf>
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

00000354 <putc>:
#include "stat.h"
#include "user.h"

static void
putc(int fd, char c)
{
 354:	f3 0f 1e fb          	endbr32 
 358:	55                   	push   %ebp
 359:	89 e5                	mov    %esp,%ebp
 35b:	83 ec 18             	sub    $0x18,%esp
 35e:	8b 45 0c             	mov    0xc(%ebp),%eax
 361:	88 45 f4             	mov    %al,-0xc(%ebp)
  write(fd, &c, 1);
 364:	83 ec 04             	sub    $0x4,%esp
 367:	6a 01                	push   $0x1
 369:	8d 45 f4             	lea    -0xc(%ebp),%eax
 36c:	50                   	push   %eax
 36d:	ff 75 08             	pushl  0x8(%ebp)
 370:	e8 57 ff ff ff       	call   2cc <write>
 375:	83 c4 10             	add    $0x10,%esp
}
 378:	90                   	nop
 379:	c9                   	leave  
 37a:	c3                   	ret    

0000037b <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 37b:	f3 0f 1e fb          	endbr32 
 37f:	55                   	push   %ebp
 380:	89 e5                	mov    %esp,%ebp
 382:	83 ec 28             	sub    $0x28,%esp
  static char digits[] = "0123456789ABCDEF";
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
 385:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  if(sgn && xx < 0){
 38c:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
 390:	74 17                	je     3a9 <printint+0x2e>
 392:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
 396:	79 11                	jns    3a9 <printint+0x2e>
    neg = 1;
 398:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
    x = -xx;
 39f:	8b 45 0c             	mov    0xc(%ebp),%eax
 3a2:	f7 d8                	neg    %eax
 3a4:	89 45 ec             	mov    %eax,-0x14(%ebp)
 3a7:	eb 06                	jmp    3af <printint+0x34>
  } else {
    x = xx;
 3a9:	8b 45 0c             	mov    0xc(%ebp),%eax
 3ac:	89 45 ec             	mov    %eax,-0x14(%ebp)
  }

  i = 0;
 3af:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  do{
    buf[i++] = digits[x % base];
 3b6:	8b 4d 10             	mov    0x10(%ebp),%ecx
 3b9:	8b 45 ec             	mov    -0x14(%ebp),%eax
 3bc:	ba 00 00 00 00       	mov    $0x0,%edx
 3c1:	f7 f1                	div    %ecx
 3c3:	89 d1                	mov    %edx,%ecx
 3c5:	8b 45 f4             	mov    -0xc(%ebp),%eax
 3c8:	8d 50 01             	lea    0x1(%eax),%edx
 3cb:	89 55 f4             	mov    %edx,-0xc(%ebp)
 3ce:	0f b6 91 50 0a 00 00 	movzbl 0xa50(%ecx),%edx
 3d5:	88 54 05 dc          	mov    %dl,-0x24(%ebp,%eax,1)
  }while((x /= base) != 0);
 3d9:	8b 4d 10             	mov    0x10(%ebp),%ecx
 3dc:	8b 45 ec             	mov    -0x14(%ebp),%eax
 3df:	ba 00 00 00 00       	mov    $0x0,%edx
 3e4:	f7 f1                	div    %ecx
 3e6:	89 45 ec             	mov    %eax,-0x14(%ebp)
 3e9:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 3ed:	75 c7                	jne    3b6 <printint+0x3b>
  if(neg)
 3ef:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 3f3:	74 2d                	je     422 <printint+0xa7>
    buf[i++] = '-';
 3f5:	8b 45 f4             	mov    -0xc(%ebp),%eax
 3f8:	8d 50 01             	lea    0x1(%eax),%edx
 3fb:	89 55 f4             	mov    %edx,-0xc(%ebp)
 3fe:	c6 44 05 dc 2d       	movb   $0x2d,-0x24(%ebp,%eax,1)

  while(--i >= 0)
 403:	eb 1d                	jmp    422 <printint+0xa7>
    putc(fd, buf[i]);
 405:	8d 55 dc             	lea    -0x24(%ebp),%edx
 408:	8b 45 f4             	mov    -0xc(%ebp),%eax
 40b:	01 d0                	add    %edx,%eax
 40d:	0f b6 00             	movzbl (%eax),%eax
 410:	0f be c0             	movsbl %al,%eax
 413:	83 ec 08             	sub    $0x8,%esp
 416:	50                   	push   %eax
 417:	ff 75 08             	pushl  0x8(%ebp)
 41a:	e8 35 ff ff ff       	call   354 <putc>
 41f:	83 c4 10             	add    $0x10,%esp
  while(--i >= 0)
 422:	83 6d f4 01          	subl   $0x1,-0xc(%ebp)
 426:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 42a:	79 d9                	jns    405 <printint+0x8a>
}
 42c:	90                   	nop
 42d:	90                   	nop
 42e:	c9                   	leave  
 42f:	c3                   	ret    

00000430 <printf>:

// Print to the given fd. Only understands %d, %x, %p, %s.
void
printf(int fd, char *fmt, ...)
{
 430:	f3 0f 1e fb          	endbr32 
 434:	55                   	push   %ebp
 435:	89 e5                	mov    %esp,%ebp
 437:	83 ec 28             	sub    $0x28,%esp
  char *s;
  int c, i, state;
  uint *ap;

  state = 0;
 43a:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  ap = (uint*)(void*)&fmt + 1;
 441:	8d 45 0c             	lea    0xc(%ebp),%eax
 444:	83 c0 04             	add    $0x4,%eax
 447:	89 45 e8             	mov    %eax,-0x18(%ebp)
  for(i = 0; fmt[i]; i++){
 44a:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
 451:	e9 59 01 00 00       	jmp    5af <printf+0x17f>
    c = fmt[i] & 0xff;
 456:	8b 55 0c             	mov    0xc(%ebp),%edx
 459:	8b 45 f0             	mov    -0x10(%ebp),%eax
 45c:	01 d0                	add    %edx,%eax
 45e:	0f b6 00             	movzbl (%eax),%eax
 461:	0f be c0             	movsbl %al,%eax
 464:	25 ff 00 00 00       	and    $0xff,%eax
 469:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(state == 0){
 46c:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 470:	75 2c                	jne    49e <printf+0x6e>
      if(c == '%'){
 472:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 476:	75 0c                	jne    484 <printf+0x54>
        state = '%';
 478:	c7 45 ec 25 00 00 00 	movl   $0x25,-0x14(%ebp)
 47f:	e9 27 01 00 00       	jmp    5ab <printf+0x17b>
      } else {
        putc(fd, c);
 484:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 487:	0f be c0             	movsbl %al,%eax
 48a:	83 ec 08             	sub    $0x8,%esp
 48d:	50                   	push   %eax
 48e:	ff 75 08             	pushl  0x8(%ebp)
 491:	e8 be fe ff ff       	call   354 <putc>
 496:	83 c4 10             	add    $0x10,%esp
 499:	e9 0d 01 00 00       	jmp    5ab <printf+0x17b>
      }
    } else if(state == '%'){
 49e:	83 7d ec 25          	cmpl   $0x25,-0x14(%ebp)
 4a2:	0f 85 03 01 00 00    	jne    5ab <printf+0x17b>
      if(c == 'd'){
 4a8:	83 7d e4 64          	cmpl   $0x64,-0x1c(%ebp)
 4ac:	75 1e                	jne    4cc <printf+0x9c>
        printint(fd, *ap, 10, 1);
 4ae:	8b 45 e8             	mov    -0x18(%ebp),%eax
 4b1:	8b 00                	mov    (%eax),%eax
 4b3:	6a 01                	push   $0x1
 4b5:	6a 0a                	push   $0xa
 4b7:	50                   	push   %eax
 4b8:	ff 75 08             	pushl  0x8(%ebp)
 4bb:	e8 bb fe ff ff       	call   37b <printint>
 4c0:	83 c4 10             	add    $0x10,%esp
        ap++;
 4c3:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 4c7:	e9 d8 00 00 00       	jmp    5a4 <printf+0x174>
      } else if(c == 'x' || c == 'p'){
 4cc:	83 7d e4 78          	cmpl   $0x78,-0x1c(%ebp)
 4d0:	74 06                	je     4d8 <printf+0xa8>
 4d2:	83 7d e4 70          	cmpl   $0x70,-0x1c(%ebp)
 4d6:	75 1e                	jne    4f6 <printf+0xc6>
        printint(fd, *ap, 16, 0);
 4d8:	8b 45 e8             	mov    -0x18(%ebp),%eax
 4db:	8b 00                	mov    (%eax),%eax
 4dd:	6a 00                	push   $0x0
 4df:	6a 10                	push   $0x10
 4e1:	50                   	push   %eax
 4e2:	ff 75 08             	pushl  0x8(%ebp)
 4e5:	e8 91 fe ff ff       	call   37b <printint>
 4ea:	83 c4 10             	add    $0x10,%esp
        ap++;
 4ed:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 4f1:	e9 ae 00 00 00       	jmp    5a4 <printf+0x174>
      } else if(c == 's'){
 4f6:	83 7d e4 73          	cmpl   $0x73,-0x1c(%ebp)
 4fa:	75 43                	jne    53f <printf+0x10f>
        s = (char*)*ap;
 4fc:	8b 45 e8             	mov    -0x18(%ebp),%eax
 4ff:	8b 00                	mov    (%eax),%eax
 501:	89 45 f4             	mov    %eax,-0xc(%ebp)
        ap++;
 504:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
        if(s == 0)
 508:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 50c:	75 25                	jne    533 <printf+0x103>
          s = "(null)";
 50e:	c7 45 f4 05 08 00 00 	movl   $0x805,-0xc(%ebp)
        while(*s != 0){
 515:	eb 1c                	jmp    533 <printf+0x103>
          putc(fd, *s);
 517:	8b 45 f4             	mov    -0xc(%ebp),%eax
 51a:	0f b6 00             	movzbl (%eax),%eax
 51d:	0f be c0             	movsbl %al,%eax
 520:	83 ec 08             	sub    $0x8,%esp
 523:	50                   	push   %eax
 524:	ff 75 08             	pushl  0x8(%ebp)
 527:	e8 28 fe ff ff       	call   354 <putc>
 52c:	83 c4 10             	add    $0x10,%esp
          s++;
 52f:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
        while(*s != 0){
 533:	8b 45 f4             	mov    -0xc(%ebp),%eax
 536:	0f b6 00             	movzbl (%eax),%eax
 539:	84 c0                	test   %al,%al
 53b:	75 da                	jne    517 <printf+0xe7>
 53d:	eb 65                	jmp    5a4 <printf+0x174>
        }
      } else if(c == 'c'){
 53f:	83 7d e4 63          	cmpl   $0x63,-0x1c(%ebp)
 543:	75 1d                	jne    562 <printf+0x132>
        putc(fd, *ap);
 545:	8b 45 e8             	mov    -0x18(%ebp),%eax
 548:	8b 00                	mov    (%eax),%eax
 54a:	0f be c0             	movsbl %al,%eax
 54d:	83 ec 08             	sub    $0x8,%esp
 550:	50                   	push   %eax
 551:	ff 75 08             	pushl  0x8(%ebp)
 554:	e8 fb fd ff ff       	call   354 <putc>
 559:	83 c4 10             	add    $0x10,%esp
        ap++;
 55c:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 560:	eb 42                	jmp    5a4 <printf+0x174>
      } else if(c == '%'){
 562:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 566:	75 17                	jne    57f <printf+0x14f>
        putc(fd, c);
 568:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 56b:	0f be c0             	movsbl %al,%eax
 56e:	83 ec 08             	sub    $0x8,%esp
 571:	50                   	push   %eax
 572:	ff 75 08             	pushl  0x8(%ebp)
 575:	e8 da fd ff ff       	call   354 <putc>
 57a:	83 c4 10             	add    $0x10,%esp
 57d:	eb 25                	jmp    5a4 <printf+0x174>
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 57f:	83 ec 08             	sub    $0x8,%esp
 582:	6a 25                	push   $0x25
 584:	ff 75 08             	pushl  0x8(%ebp)
 587:	e8 c8 fd ff ff       	call   354 <putc>
 58c:	83 c4 10             	add    $0x10,%esp
        putc(fd, c);
 58f:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 592:	0f be c0             	movsbl %al,%eax
 595:	83 ec 08             	sub    $0x8,%esp
 598:	50                   	push   %eax
 599:	ff 75 08             	pushl  0x8(%ebp)
 59c:	e8 b3 fd ff ff       	call   354 <putc>
 5a1:	83 c4 10             	add    $0x10,%esp
      }
      state = 0;
 5a4:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  for(i = 0; fmt[i]; i++){
 5ab:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
 5af:	8b 55 0c             	mov    0xc(%ebp),%edx
 5b2:	8b 45 f0             	mov    -0x10(%ebp),%eax
 5b5:	01 d0                	add    %edx,%eax
 5b7:	0f b6 00             	movzbl (%eax),%eax
 5ba:	84 c0                	test   %al,%al
 5bc:	0f 85 94 fe ff ff    	jne    456 <printf+0x26>
    }
  }
}
 5c2:	90                   	nop
 5c3:	90                   	nop
 5c4:	c9                   	leave  
 5c5:	c3                   	ret    

000005c6 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 5c6:	f3 0f 1e fb          	endbr32 
 5ca:	55                   	push   %ebp
 5cb:	89 e5                	mov    %esp,%ebp
 5cd:	83 ec 10             	sub    $0x10,%esp
  Header *bp, *p;

  bp = (Header*)ap - 1;
 5d0:	8b 45 08             	mov    0x8(%ebp),%eax
 5d3:	83 e8 08             	sub    $0x8,%eax
 5d6:	89 45 f8             	mov    %eax,-0x8(%ebp)
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 5d9:	a1 6c 0a 00 00       	mov    0xa6c,%eax
 5de:	89 45 fc             	mov    %eax,-0x4(%ebp)
 5e1:	eb 24                	jmp    607 <free+0x41>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 5e3:	8b 45 fc             	mov    -0x4(%ebp),%eax
 5e6:	8b 00                	mov    (%eax),%eax
 5e8:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 5eb:	72 12                	jb     5ff <free+0x39>
 5ed:	8b 45 f8             	mov    -0x8(%ebp),%eax
 5f0:	3b 45 fc             	cmp    -0x4(%ebp),%eax
 5f3:	77 24                	ja     619 <free+0x53>
 5f5:	8b 45 fc             	mov    -0x4(%ebp),%eax
 5f8:	8b 00                	mov    (%eax),%eax
 5fa:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 5fd:	72 1a                	jb     619 <free+0x53>
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 5ff:	8b 45 fc             	mov    -0x4(%ebp),%eax
 602:	8b 00                	mov    (%eax),%eax
 604:	89 45 fc             	mov    %eax,-0x4(%ebp)
 607:	8b 45 f8             	mov    -0x8(%ebp),%eax
 60a:	3b 45 fc             	cmp    -0x4(%ebp),%eax
 60d:	76 d4                	jbe    5e3 <free+0x1d>
 60f:	8b 45 fc             	mov    -0x4(%ebp),%eax
 612:	8b 00                	mov    (%eax),%eax
 614:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 617:	73 ca                	jae    5e3 <free+0x1d>
      break;
  if(bp + bp->s.size == p->s.ptr){
 619:	8b 45 f8             	mov    -0x8(%ebp),%eax
 61c:	8b 40 04             	mov    0x4(%eax),%eax
 61f:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 626:	8b 45 f8             	mov    -0x8(%ebp),%eax
 629:	01 c2                	add    %eax,%edx
 62b:	8b 45 fc             	mov    -0x4(%ebp),%eax
 62e:	8b 00                	mov    (%eax),%eax
 630:	39 c2                	cmp    %eax,%edx
 632:	75 24                	jne    658 <free+0x92>
    bp->s.size += p->s.ptr->s.size;
 634:	8b 45 f8             	mov    -0x8(%ebp),%eax
 637:	8b 50 04             	mov    0x4(%eax),%edx
 63a:	8b 45 fc             	mov    -0x4(%ebp),%eax
 63d:	8b 00                	mov    (%eax),%eax
 63f:	8b 40 04             	mov    0x4(%eax),%eax
 642:	01 c2                	add    %eax,%edx
 644:	8b 45 f8             	mov    -0x8(%ebp),%eax
 647:	89 50 04             	mov    %edx,0x4(%eax)
    bp->s.ptr = p->s.ptr->s.ptr;
 64a:	8b 45 fc             	mov    -0x4(%ebp),%eax
 64d:	8b 00                	mov    (%eax),%eax
 64f:	8b 10                	mov    (%eax),%edx
 651:	8b 45 f8             	mov    -0x8(%ebp),%eax
 654:	89 10                	mov    %edx,(%eax)
 656:	eb 0a                	jmp    662 <free+0x9c>
  } else
    bp->s.ptr = p->s.ptr;
 658:	8b 45 fc             	mov    -0x4(%ebp),%eax
 65b:	8b 10                	mov    (%eax),%edx
 65d:	8b 45 f8             	mov    -0x8(%ebp),%eax
 660:	89 10                	mov    %edx,(%eax)
  if(p + p->s.size == bp){
 662:	8b 45 fc             	mov    -0x4(%ebp),%eax
 665:	8b 40 04             	mov    0x4(%eax),%eax
 668:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 66f:	8b 45 fc             	mov    -0x4(%ebp),%eax
 672:	01 d0                	add    %edx,%eax
 674:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 677:	75 20                	jne    699 <free+0xd3>
    p->s.size += bp->s.size;
 679:	8b 45 fc             	mov    -0x4(%ebp),%eax
 67c:	8b 50 04             	mov    0x4(%eax),%edx
 67f:	8b 45 f8             	mov    -0x8(%ebp),%eax
 682:	8b 40 04             	mov    0x4(%eax),%eax
 685:	01 c2                	add    %eax,%edx
 687:	8b 45 fc             	mov    -0x4(%ebp),%eax
 68a:	89 50 04             	mov    %edx,0x4(%eax)
    p->s.ptr = bp->s.ptr;
 68d:	8b 45 f8             	mov    -0x8(%ebp),%eax
 690:	8b 10                	mov    (%eax),%edx
 692:	8b 45 fc             	mov    -0x4(%ebp),%eax
 695:	89 10                	mov    %edx,(%eax)
 697:	eb 08                	jmp    6a1 <free+0xdb>
  } else
    p->s.ptr = bp;
 699:	8b 45 fc             	mov    -0x4(%ebp),%eax
 69c:	8b 55 f8             	mov    -0x8(%ebp),%edx
 69f:	89 10                	mov    %edx,(%eax)
  freep = p;
 6a1:	8b 45 fc             	mov    -0x4(%ebp),%eax
 6a4:	a3 6c 0a 00 00       	mov    %eax,0xa6c
}
 6a9:	90                   	nop
 6aa:	c9                   	leave  
 6ab:	c3                   	ret    

000006ac <morecore>:

static Header*
morecore(uint nu)
{
 6ac:	f3 0f 1e fb          	endbr32 
 6b0:	55                   	push   %ebp
 6b1:	89 e5                	mov    %esp,%ebp
 6b3:	83 ec 18             	sub    $0x18,%esp
  char *p;
  Header *hp;

  if(nu < 4096)
 6b6:	81 7d 08 ff 0f 00 00 	cmpl   $0xfff,0x8(%ebp)
 6bd:	77 07                	ja     6c6 <morecore+0x1a>
    nu = 4096;
 6bf:	c7 45 08 00 10 00 00 	movl   $0x1000,0x8(%ebp)
  p = sbrk(nu * sizeof(Header));
 6c6:	8b 45 08             	mov    0x8(%ebp),%eax
 6c9:	c1 e0 03             	shl    $0x3,%eax
 6cc:	83 ec 0c             	sub    $0xc,%esp
 6cf:	50                   	push   %eax
 6d0:	e8 5f fc ff ff       	call   334 <sbrk>
 6d5:	83 c4 10             	add    $0x10,%esp
 6d8:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(p == (char*)-1)
 6db:	83 7d f4 ff          	cmpl   $0xffffffff,-0xc(%ebp)
 6df:	75 07                	jne    6e8 <morecore+0x3c>
    return 0;
 6e1:	b8 00 00 00 00       	mov    $0x0,%eax
 6e6:	eb 26                	jmp    70e <morecore+0x62>
  hp = (Header*)p;
 6e8:	8b 45 f4             	mov    -0xc(%ebp),%eax
 6eb:	89 45 f0             	mov    %eax,-0x10(%ebp)
  hp->s.size = nu;
 6ee:	8b 45 f0             	mov    -0x10(%ebp),%eax
 6f1:	8b 55 08             	mov    0x8(%ebp),%edx
 6f4:	89 50 04             	mov    %edx,0x4(%eax)
  free((void*)(hp + 1));
 6f7:	8b 45 f0             	mov    -0x10(%ebp),%eax
 6fa:	83 c0 08             	add    $0x8,%eax
 6fd:	83 ec 0c             	sub    $0xc,%esp
 700:	50                   	push   %eax
 701:	e8 c0 fe ff ff       	call   5c6 <free>
 706:	83 c4 10             	add    $0x10,%esp
  return freep;
 709:	a1 6c 0a 00 00       	mov    0xa6c,%eax
}
 70e:	c9                   	leave  
 70f:	c3                   	ret    

00000710 <malloc>:

void*
malloc(uint nbytes)
{
 710:	f3 0f 1e fb          	endbr32 
 714:	55                   	push   %ebp
 715:	89 e5                	mov    %esp,%ebp
 717:	83 ec 18             	sub    $0x18,%esp
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 71a:	8b 45 08             	mov    0x8(%ebp),%eax
 71d:	83 c0 07             	add    $0x7,%eax
 720:	c1 e8 03             	shr    $0x3,%eax
 723:	83 c0 01             	add    $0x1,%eax
 726:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if((prevp = freep) == 0){
 729:	a1 6c 0a 00 00       	mov    0xa6c,%eax
 72e:	89 45 f0             	mov    %eax,-0x10(%ebp)
 731:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 735:	75 23                	jne    75a <malloc+0x4a>
    base.s.ptr = freep = prevp = &base;
 737:	c7 45 f0 64 0a 00 00 	movl   $0xa64,-0x10(%ebp)
 73e:	8b 45 f0             	mov    -0x10(%ebp),%eax
 741:	a3 6c 0a 00 00       	mov    %eax,0xa6c
 746:	a1 6c 0a 00 00       	mov    0xa6c,%eax
 74b:	a3 64 0a 00 00       	mov    %eax,0xa64
    base.s.size = 0;
 750:	c7 05 68 0a 00 00 00 	movl   $0x0,0xa68
 757:	00 00 00 
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 75a:	8b 45 f0             	mov    -0x10(%ebp),%eax
 75d:	8b 00                	mov    (%eax),%eax
 75f:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 762:	8b 45 f4             	mov    -0xc(%ebp),%eax
 765:	8b 40 04             	mov    0x4(%eax),%eax
 768:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 76b:	77 4d                	ja     7ba <malloc+0xaa>
      if(p->s.size == nunits)
 76d:	8b 45 f4             	mov    -0xc(%ebp),%eax
 770:	8b 40 04             	mov    0x4(%eax),%eax
 773:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 776:	75 0c                	jne    784 <malloc+0x74>
        prevp->s.ptr = p->s.ptr;
 778:	8b 45 f4             	mov    -0xc(%ebp),%eax
 77b:	8b 10                	mov    (%eax),%edx
 77d:	8b 45 f0             	mov    -0x10(%ebp),%eax
 780:	89 10                	mov    %edx,(%eax)
 782:	eb 26                	jmp    7aa <malloc+0x9a>
      else {
        p->s.size -= nunits;
 784:	8b 45 f4             	mov    -0xc(%ebp),%eax
 787:	8b 40 04             	mov    0x4(%eax),%eax
 78a:	2b 45 ec             	sub    -0x14(%ebp),%eax
 78d:	89 c2                	mov    %eax,%edx
 78f:	8b 45 f4             	mov    -0xc(%ebp),%eax
 792:	89 50 04             	mov    %edx,0x4(%eax)
        p += p->s.size;
 795:	8b 45 f4             	mov    -0xc(%ebp),%eax
 798:	8b 40 04             	mov    0x4(%eax),%eax
 79b:	c1 e0 03             	shl    $0x3,%eax
 79e:	01 45 f4             	add    %eax,-0xc(%ebp)
        p->s.size = nunits;
 7a1:	8b 45 f4             	mov    -0xc(%ebp),%eax
 7a4:	8b 55 ec             	mov    -0x14(%ebp),%edx
 7a7:	89 50 04             	mov    %edx,0x4(%eax)
      }
      freep = prevp;
 7aa:	8b 45 f0             	mov    -0x10(%ebp),%eax
 7ad:	a3 6c 0a 00 00       	mov    %eax,0xa6c
      return (void*)(p + 1);
 7b2:	8b 45 f4             	mov    -0xc(%ebp),%eax
 7b5:	83 c0 08             	add    $0x8,%eax
 7b8:	eb 3b                	jmp    7f5 <malloc+0xe5>
    }
    if(p == freep)
 7ba:	a1 6c 0a 00 00       	mov    0xa6c,%eax
 7bf:	39 45 f4             	cmp    %eax,-0xc(%ebp)
 7c2:	75 1e                	jne    7e2 <malloc+0xd2>
      if((p = morecore(nunits)) == 0)
 7c4:	83 ec 0c             	sub    $0xc,%esp
 7c7:	ff 75 ec             	pushl  -0x14(%ebp)
 7ca:	e8 dd fe ff ff       	call   6ac <morecore>
 7cf:	83 c4 10             	add    $0x10,%esp
 7d2:	89 45 f4             	mov    %eax,-0xc(%ebp)
 7d5:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 7d9:	75 07                	jne    7e2 <malloc+0xd2>
        return 0;
 7db:	b8 00 00 00 00       	mov    $0x0,%eax
 7e0:	eb 13                	jmp    7f5 <malloc+0xe5>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 7e2:	8b 45 f4             	mov    -0xc(%ebp),%eax
 7e5:	89 45 f0             	mov    %eax,-0x10(%ebp)
 7e8:	8b 45 f4             	mov    -0xc(%ebp),%eax
 7eb:	8b 00                	mov    (%eax),%eax
 7ed:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 7f0:	e9 6d ff ff ff       	jmp    762 <malloc+0x52>
  }
}
 7f5:	c9                   	leave  
 7f6:	c3                   	ret    
