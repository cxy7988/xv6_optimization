
_init:     file format elf32-i386


Disassembly of section .text:

00000000 <main>:

char *argv[] = { "sh", 0 };

int
main(void)
{
   0:	f3 0f 1e fb          	endbr32 
   4:	8d 4c 24 04          	lea    0x4(%esp),%ecx
   8:	83 e4 f0             	and    $0xfffffff0,%esp
   b:	ff 71 fc             	pushl  -0x4(%ecx)
   e:	55                   	push   %ebp
   f:	89 e5                	mov    %esp,%ebp
  11:	51                   	push   %ecx
  12:	83 ec 14             	sub    $0x14,%esp
  int pid, wpid;

  if(open("console", O_RDWR) < 0){
  15:	83 ec 08             	sub    $0x8,%esp
  18:	6a 02                	push   $0x2
  1a:	68 ee 08 00 00       	push   $0x8ee
  1f:	e8 9c 03 00 00       	call   3c0 <open>
  24:	83 c4 10             	add    $0x10,%esp
  27:	85 c0                	test   %eax,%eax
  29:	79 26                	jns    51 <main+0x51>
    mknod("console", 1, 1);
  2b:	83 ec 04             	sub    $0x4,%esp
  2e:	6a 01                	push   $0x1
  30:	6a 01                	push   $0x1
  32:	68 ee 08 00 00       	push   $0x8ee
  37:	e8 8c 03 00 00       	call   3c8 <mknod>
  3c:	83 c4 10             	add    $0x10,%esp
    open("console", O_RDWR);
  3f:	83 ec 08             	sub    $0x8,%esp
  42:	6a 02                	push   $0x2
  44:	68 ee 08 00 00       	push   $0x8ee
  49:	e8 72 03 00 00       	call   3c0 <open>
  4e:	83 c4 10             	add    $0x10,%esp
  }
  dup(0);  // stdout
  51:	83 ec 0c             	sub    $0xc,%esp
  54:	6a 00                	push   $0x0
  56:	e8 9d 03 00 00       	call   3f8 <dup>
  5b:	83 c4 10             	add    $0x10,%esp
  dup(0);  // stderr
  5e:	83 ec 0c             	sub    $0xc,%esp
  61:	6a 00                	push   $0x0
  63:	e8 90 03 00 00       	call   3f8 <dup>
  68:	83 c4 10             	add    $0x10,%esp

  for(;;){
    printf(1, "init: starting sh\n");
  6b:	83 ec 08             	sub    $0x8,%esp
  6e:	68 f6 08 00 00       	push   $0x8f6
  73:	6a 01                	push   $0x1
  75:	e8 aa 04 00 00       	call   524 <printf>
  7a:	83 c4 10             	add    $0x10,%esp
    pid = fork();
  7d:	e8 f6 02 00 00       	call   378 <fork>
  82:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(pid < 0){
  85:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
  89:	79 17                	jns    a2 <main+0xa2>
      printf(1, "init: fork failed\n");
  8b:	83 ec 08             	sub    $0x8,%esp
  8e:	68 09 09 00 00       	push   $0x909
  93:	6a 01                	push   $0x1
  95:	e8 8a 04 00 00       	call   524 <printf>
  9a:	83 c4 10             	add    $0x10,%esp
      exit();
  9d:	e8 de 02 00 00       	call   380 <exit>
    }
    if(pid == 0){
  a2:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
  a6:	75 3e                	jne    e6 <main+0xe6>
      exec("sh", argv);
  a8:	83 ec 08             	sub    $0x8,%esp
  ab:	68 88 0b 00 00       	push   $0xb88
  b0:	68 eb 08 00 00       	push   $0x8eb
  b5:	e8 fe 02 00 00       	call   3b8 <exec>
  ba:	83 c4 10             	add    $0x10,%esp
      printf(1, "init: exec sh failed\n");
  bd:	83 ec 08             	sub    $0x8,%esp
  c0:	68 1c 09 00 00       	push   $0x91c
  c5:	6a 01                	push   $0x1
  c7:	e8 58 04 00 00       	call   524 <printf>
  cc:	83 c4 10             	add    $0x10,%esp
      exit();
  cf:	e8 ac 02 00 00       	call   380 <exit>
    }
    while((wpid=wait()) >= 0 && wpid != pid)
      printf(1, "zombie!\n");
  d4:	83 ec 08             	sub    $0x8,%esp
  d7:	68 32 09 00 00       	push   $0x932
  dc:	6a 01                	push   $0x1
  de:	e8 41 04 00 00       	call   524 <printf>
  e3:	83 c4 10             	add    $0x10,%esp
    while((wpid=wait()) >= 0 && wpid != pid)
  e6:	e8 9d 02 00 00       	call   388 <wait>
  eb:	89 45 f0             	mov    %eax,-0x10(%ebp)
  ee:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
  f2:	0f 88 73 ff ff ff    	js     6b <main+0x6b>
  f8:	8b 45 f0             	mov    -0x10(%ebp),%eax
  fb:	3b 45 f4             	cmp    -0xc(%ebp),%eax
  fe:	75 d4                	jne    d4 <main+0xd4>
    printf(1, "init: starting sh\n");
 100:	e9 66 ff ff ff       	jmp    6b <main+0x6b>

00000105 <stosb>:
               "cc");
}

static inline void
stosb(void *addr, int data, int cnt)
{
 105:	55                   	push   %ebp
 106:	89 e5                	mov    %esp,%ebp
 108:	57                   	push   %edi
 109:	53                   	push   %ebx
  asm volatile("cld; rep stosb" :
 10a:	8b 4d 08             	mov    0x8(%ebp),%ecx
 10d:	8b 55 10             	mov    0x10(%ebp),%edx
 110:	8b 45 0c             	mov    0xc(%ebp),%eax
 113:	89 cb                	mov    %ecx,%ebx
 115:	89 df                	mov    %ebx,%edi
 117:	89 d1                	mov    %edx,%ecx
 119:	fc                   	cld    
 11a:	f3 aa                	rep stos %al,%es:(%edi)
 11c:	89 ca                	mov    %ecx,%edx
 11e:	89 fb                	mov    %edi,%ebx
 120:	89 5d 08             	mov    %ebx,0x8(%ebp)
 123:	89 55 10             	mov    %edx,0x10(%ebp)
               "=D" (addr), "=c" (cnt) :
               "0" (addr), "1" (cnt), "a" (data) :
               "memory", "cc");
}
 126:	90                   	nop
 127:	5b                   	pop    %ebx
 128:	5f                   	pop    %edi
 129:	5d                   	pop    %ebp
 12a:	c3                   	ret    

0000012b <strcpy>:
#include "user.h"
#include "x86.h"

char*
strcpy(char *s, char *t)
{
 12b:	f3 0f 1e fb          	endbr32 
 12f:	55                   	push   %ebp
 130:	89 e5                	mov    %esp,%ebp
 132:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
 135:	8b 45 08             	mov    0x8(%ebp),%eax
 138:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while((*s++ = *t++) != 0)
 13b:	90                   	nop
 13c:	8b 55 0c             	mov    0xc(%ebp),%edx
 13f:	8d 42 01             	lea    0x1(%edx),%eax
 142:	89 45 0c             	mov    %eax,0xc(%ebp)
 145:	8b 45 08             	mov    0x8(%ebp),%eax
 148:	8d 48 01             	lea    0x1(%eax),%ecx
 14b:	89 4d 08             	mov    %ecx,0x8(%ebp)
 14e:	0f b6 12             	movzbl (%edx),%edx
 151:	88 10                	mov    %dl,(%eax)
 153:	0f b6 00             	movzbl (%eax),%eax
 156:	84 c0                	test   %al,%al
 158:	75 e2                	jne    13c <strcpy+0x11>
    ;
  return os;
 15a:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 15d:	c9                   	leave  
 15e:	c3                   	ret    

0000015f <strcmp>:

int
strcmp(const char *p, const char *q)
{
 15f:	f3 0f 1e fb          	endbr32 
 163:	55                   	push   %ebp
 164:	89 e5                	mov    %esp,%ebp
  while(*p && *p == *q)
 166:	eb 08                	jmp    170 <strcmp+0x11>
    p++, q++;
 168:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 16c:	83 45 0c 01          	addl   $0x1,0xc(%ebp)
  while(*p && *p == *q)
 170:	8b 45 08             	mov    0x8(%ebp),%eax
 173:	0f b6 00             	movzbl (%eax),%eax
 176:	84 c0                	test   %al,%al
 178:	74 10                	je     18a <strcmp+0x2b>
 17a:	8b 45 08             	mov    0x8(%ebp),%eax
 17d:	0f b6 10             	movzbl (%eax),%edx
 180:	8b 45 0c             	mov    0xc(%ebp),%eax
 183:	0f b6 00             	movzbl (%eax),%eax
 186:	38 c2                	cmp    %al,%dl
 188:	74 de                	je     168 <strcmp+0x9>
  return (uchar)*p - (uchar)*q;
 18a:	8b 45 08             	mov    0x8(%ebp),%eax
 18d:	0f b6 00             	movzbl (%eax),%eax
 190:	0f b6 d0             	movzbl %al,%edx
 193:	8b 45 0c             	mov    0xc(%ebp),%eax
 196:	0f b6 00             	movzbl (%eax),%eax
 199:	0f b6 c0             	movzbl %al,%eax
 19c:	29 c2                	sub    %eax,%edx
 19e:	89 d0                	mov    %edx,%eax
}
 1a0:	5d                   	pop    %ebp
 1a1:	c3                   	ret    

000001a2 <strlen>:

uint
strlen(char *s)
{
 1a2:	f3 0f 1e fb          	endbr32 
 1a6:	55                   	push   %ebp
 1a7:	89 e5                	mov    %esp,%ebp
 1a9:	83 ec 10             	sub    $0x10,%esp
  int n;

  for(n = 0; s[n]; n++)
 1ac:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
 1b3:	eb 04                	jmp    1b9 <strlen+0x17>
 1b5:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
 1b9:	8b 55 fc             	mov    -0x4(%ebp),%edx
 1bc:	8b 45 08             	mov    0x8(%ebp),%eax
 1bf:	01 d0                	add    %edx,%eax
 1c1:	0f b6 00             	movzbl (%eax),%eax
 1c4:	84 c0                	test   %al,%al
 1c6:	75 ed                	jne    1b5 <strlen+0x13>
    ;
  return n;
 1c8:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 1cb:	c9                   	leave  
 1cc:	c3                   	ret    

000001cd <memset>:

void*
memset(void *dst, int c, uint n)
{
 1cd:	f3 0f 1e fb          	endbr32 
 1d1:	55                   	push   %ebp
 1d2:	89 e5                	mov    %esp,%ebp
  stosb(dst, c, n);
 1d4:	8b 45 10             	mov    0x10(%ebp),%eax
 1d7:	50                   	push   %eax
 1d8:	ff 75 0c             	pushl  0xc(%ebp)
 1db:	ff 75 08             	pushl  0x8(%ebp)
 1de:	e8 22 ff ff ff       	call   105 <stosb>
 1e3:	83 c4 0c             	add    $0xc,%esp
  return dst;
 1e6:	8b 45 08             	mov    0x8(%ebp),%eax
}
 1e9:	c9                   	leave  
 1ea:	c3                   	ret    

000001eb <strchr>:

char*
strchr(const char *s, char c)
{
 1eb:	f3 0f 1e fb          	endbr32 
 1ef:	55                   	push   %ebp
 1f0:	89 e5                	mov    %esp,%ebp
 1f2:	83 ec 04             	sub    $0x4,%esp
 1f5:	8b 45 0c             	mov    0xc(%ebp),%eax
 1f8:	88 45 fc             	mov    %al,-0x4(%ebp)
  for(; *s; s++)
 1fb:	eb 14                	jmp    211 <strchr+0x26>
    if(*s == c)
 1fd:	8b 45 08             	mov    0x8(%ebp),%eax
 200:	0f b6 00             	movzbl (%eax),%eax
 203:	38 45 fc             	cmp    %al,-0x4(%ebp)
 206:	75 05                	jne    20d <strchr+0x22>
      return (char*)s;
 208:	8b 45 08             	mov    0x8(%ebp),%eax
 20b:	eb 13                	jmp    220 <strchr+0x35>
  for(; *s; s++)
 20d:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 211:	8b 45 08             	mov    0x8(%ebp),%eax
 214:	0f b6 00             	movzbl (%eax),%eax
 217:	84 c0                	test   %al,%al
 219:	75 e2                	jne    1fd <strchr+0x12>
  return 0;
 21b:	b8 00 00 00 00       	mov    $0x0,%eax
}
 220:	c9                   	leave  
 221:	c3                   	ret    

00000222 <gets>:

char*
gets(char *buf, int max)
{
 222:	f3 0f 1e fb          	endbr32 
 226:	55                   	push   %ebp
 227:	89 e5                	mov    %esp,%ebp
 229:	83 ec 18             	sub    $0x18,%esp
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 22c:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
 233:	eb 42                	jmp    277 <gets+0x55>
    cc = read(0, &c, 1);
 235:	83 ec 04             	sub    $0x4,%esp
 238:	6a 01                	push   $0x1
 23a:	8d 45 ef             	lea    -0x11(%ebp),%eax
 23d:	50                   	push   %eax
 23e:	6a 00                	push   $0x0
 240:	e8 53 01 00 00       	call   398 <read>
 245:	83 c4 10             	add    $0x10,%esp
 248:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(cc < 1)
 24b:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 24f:	7e 33                	jle    284 <gets+0x62>
      break;
    buf[i++] = c;
 251:	8b 45 f4             	mov    -0xc(%ebp),%eax
 254:	8d 50 01             	lea    0x1(%eax),%edx
 257:	89 55 f4             	mov    %edx,-0xc(%ebp)
 25a:	89 c2                	mov    %eax,%edx
 25c:	8b 45 08             	mov    0x8(%ebp),%eax
 25f:	01 c2                	add    %eax,%edx
 261:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 265:	88 02                	mov    %al,(%edx)
    if(c == '\n' || c == '\r')
 267:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 26b:	3c 0a                	cmp    $0xa,%al
 26d:	74 16                	je     285 <gets+0x63>
 26f:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 273:	3c 0d                	cmp    $0xd,%al
 275:	74 0e                	je     285 <gets+0x63>
  for(i=0; i+1 < max; ){
 277:	8b 45 f4             	mov    -0xc(%ebp),%eax
 27a:	83 c0 01             	add    $0x1,%eax
 27d:	39 45 0c             	cmp    %eax,0xc(%ebp)
 280:	7f b3                	jg     235 <gets+0x13>
 282:	eb 01                	jmp    285 <gets+0x63>
      break;
 284:	90                   	nop
      break;
  }
  buf[i] = '\0';
 285:	8b 55 f4             	mov    -0xc(%ebp),%edx
 288:	8b 45 08             	mov    0x8(%ebp),%eax
 28b:	01 d0                	add    %edx,%eax
 28d:	c6 00 00             	movb   $0x0,(%eax)
  return buf;
 290:	8b 45 08             	mov    0x8(%ebp),%eax
}
 293:	c9                   	leave  
 294:	c3                   	ret    

00000295 <stat>:

int
stat(char *n, struct stat *st)
{
 295:	f3 0f 1e fb          	endbr32 
 299:	55                   	push   %ebp
 29a:	89 e5                	mov    %esp,%ebp
 29c:	83 ec 18             	sub    $0x18,%esp
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 29f:	83 ec 08             	sub    $0x8,%esp
 2a2:	6a 00                	push   $0x0
 2a4:	ff 75 08             	pushl  0x8(%ebp)
 2a7:	e8 14 01 00 00       	call   3c0 <open>
 2ac:	83 c4 10             	add    $0x10,%esp
 2af:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(fd < 0)
 2b2:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 2b6:	79 07                	jns    2bf <stat+0x2a>
    return -1;
 2b8:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
 2bd:	eb 25                	jmp    2e4 <stat+0x4f>
  r = fstat(fd, st);
 2bf:	83 ec 08             	sub    $0x8,%esp
 2c2:	ff 75 0c             	pushl  0xc(%ebp)
 2c5:	ff 75 f4             	pushl  -0xc(%ebp)
 2c8:	e8 0b 01 00 00       	call   3d8 <fstat>
 2cd:	83 c4 10             	add    $0x10,%esp
 2d0:	89 45 f0             	mov    %eax,-0x10(%ebp)
  close(fd);
 2d3:	83 ec 0c             	sub    $0xc,%esp
 2d6:	ff 75 f4             	pushl  -0xc(%ebp)
 2d9:	e8 ca 00 00 00       	call   3a8 <close>
 2de:	83 c4 10             	add    $0x10,%esp
  return r;
 2e1:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
 2e4:	c9                   	leave  
 2e5:	c3                   	ret    

000002e6 <atoi>:

int
atoi(const char *s)
{
 2e6:	f3 0f 1e fb          	endbr32 
 2ea:	55                   	push   %ebp
 2eb:	89 e5                	mov    %esp,%ebp
 2ed:	83 ec 10             	sub    $0x10,%esp
  int n;

  n = 0;
 2f0:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 2f7:	eb 25                	jmp    31e <atoi+0x38>
    n = n*10 + *s++ - '0';
 2f9:	8b 55 fc             	mov    -0x4(%ebp),%edx
 2fc:	89 d0                	mov    %edx,%eax
 2fe:	c1 e0 02             	shl    $0x2,%eax
 301:	01 d0                	add    %edx,%eax
 303:	01 c0                	add    %eax,%eax
 305:	89 c1                	mov    %eax,%ecx
 307:	8b 45 08             	mov    0x8(%ebp),%eax
 30a:	8d 50 01             	lea    0x1(%eax),%edx
 30d:	89 55 08             	mov    %edx,0x8(%ebp)
 310:	0f b6 00             	movzbl (%eax),%eax
 313:	0f be c0             	movsbl %al,%eax
 316:	01 c8                	add    %ecx,%eax
 318:	83 e8 30             	sub    $0x30,%eax
 31b:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 31e:	8b 45 08             	mov    0x8(%ebp),%eax
 321:	0f b6 00             	movzbl (%eax),%eax
 324:	3c 2f                	cmp    $0x2f,%al
 326:	7e 0a                	jle    332 <atoi+0x4c>
 328:	8b 45 08             	mov    0x8(%ebp),%eax
 32b:	0f b6 00             	movzbl (%eax),%eax
 32e:	3c 39                	cmp    $0x39,%al
 330:	7e c7                	jle    2f9 <atoi+0x13>
  return n;
 332:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 335:	c9                   	leave  
 336:	c3                   	ret    

00000337 <memmove>:

void*
memmove(void *vdst, void *vsrc, int n)
{
 337:	f3 0f 1e fb          	endbr32 
 33b:	55                   	push   %ebp
 33c:	89 e5                	mov    %esp,%ebp
 33e:	83 ec 10             	sub    $0x10,%esp
  char *dst, *src;
  
  dst = vdst;
 341:	8b 45 08             	mov    0x8(%ebp),%eax
 344:	89 45 fc             	mov    %eax,-0x4(%ebp)
  src = vsrc;
 347:	8b 45 0c             	mov    0xc(%ebp),%eax
 34a:	89 45 f8             	mov    %eax,-0x8(%ebp)
  while(n-- > 0)
 34d:	eb 17                	jmp    366 <memmove+0x2f>
    *dst++ = *src++;
 34f:	8b 55 f8             	mov    -0x8(%ebp),%edx
 352:	8d 42 01             	lea    0x1(%edx),%eax
 355:	89 45 f8             	mov    %eax,-0x8(%ebp)
 358:	8b 45 fc             	mov    -0x4(%ebp),%eax
 35b:	8d 48 01             	lea    0x1(%eax),%ecx
 35e:	89 4d fc             	mov    %ecx,-0x4(%ebp)
 361:	0f b6 12             	movzbl (%edx),%edx
 364:	88 10                	mov    %dl,(%eax)
  while(n-- > 0)
 366:	8b 45 10             	mov    0x10(%ebp),%eax
 369:	8d 50 ff             	lea    -0x1(%eax),%edx
 36c:	89 55 10             	mov    %edx,0x10(%ebp)
 36f:	85 c0                	test   %eax,%eax
 371:	7f dc                	jg     34f <memmove+0x18>
  return vdst;
 373:	8b 45 08             	mov    0x8(%ebp),%eax
}
 376:	c9                   	leave  
 377:	c3                   	ret    

00000378 <fork>:
  name: \
    movl $SYS_ ## name, %eax; \
    int $T_SYSCALL; \
    ret

SYSCALL(fork)
 378:	b8 01 00 00 00       	mov    $0x1,%eax
 37d:	cd 40                	int    $0x40
 37f:	c3                   	ret    

00000380 <exit>:
SYSCALL(exit)
 380:	b8 02 00 00 00       	mov    $0x2,%eax
 385:	cd 40                	int    $0x40
 387:	c3                   	ret    

00000388 <wait>:
SYSCALL(wait)
 388:	b8 03 00 00 00       	mov    $0x3,%eax
 38d:	cd 40                	int    $0x40
 38f:	c3                   	ret    

00000390 <pipe>:
SYSCALL(pipe)
 390:	b8 04 00 00 00       	mov    $0x4,%eax
 395:	cd 40                	int    $0x40
 397:	c3                   	ret    

00000398 <read>:
SYSCALL(read)
 398:	b8 05 00 00 00       	mov    $0x5,%eax
 39d:	cd 40                	int    $0x40
 39f:	c3                   	ret    

000003a0 <write>:
SYSCALL(write)
 3a0:	b8 10 00 00 00       	mov    $0x10,%eax
 3a5:	cd 40                	int    $0x40
 3a7:	c3                   	ret    

000003a8 <close>:
SYSCALL(close)
 3a8:	b8 15 00 00 00       	mov    $0x15,%eax
 3ad:	cd 40                	int    $0x40
 3af:	c3                   	ret    

000003b0 <kill>:
SYSCALL(kill)
 3b0:	b8 06 00 00 00       	mov    $0x6,%eax
 3b5:	cd 40                	int    $0x40
 3b7:	c3                   	ret    

000003b8 <exec>:
SYSCALL(exec)
 3b8:	b8 07 00 00 00       	mov    $0x7,%eax
 3bd:	cd 40                	int    $0x40
 3bf:	c3                   	ret    

000003c0 <open>:
SYSCALL(open)
 3c0:	b8 0f 00 00 00       	mov    $0xf,%eax
 3c5:	cd 40                	int    $0x40
 3c7:	c3                   	ret    

000003c8 <mknod>:
SYSCALL(mknod)
 3c8:	b8 11 00 00 00       	mov    $0x11,%eax
 3cd:	cd 40                	int    $0x40
 3cf:	c3                   	ret    

000003d0 <unlink>:
SYSCALL(unlink)
 3d0:	b8 12 00 00 00       	mov    $0x12,%eax
 3d5:	cd 40                	int    $0x40
 3d7:	c3                   	ret    

000003d8 <fstat>:
SYSCALL(fstat)
 3d8:	b8 08 00 00 00       	mov    $0x8,%eax
 3dd:	cd 40                	int    $0x40
 3df:	c3                   	ret    

000003e0 <link>:
SYSCALL(link)
 3e0:	b8 13 00 00 00       	mov    $0x13,%eax
 3e5:	cd 40                	int    $0x40
 3e7:	c3                   	ret    

000003e8 <mkdir>:
SYSCALL(mkdir)
 3e8:	b8 14 00 00 00       	mov    $0x14,%eax
 3ed:	cd 40                	int    $0x40
 3ef:	c3                   	ret    

000003f0 <chdir>:
SYSCALL(chdir)
 3f0:	b8 09 00 00 00       	mov    $0x9,%eax
 3f5:	cd 40                	int    $0x40
 3f7:	c3                   	ret    

000003f8 <dup>:
SYSCALL(dup)
 3f8:	b8 0a 00 00 00       	mov    $0xa,%eax
 3fd:	cd 40                	int    $0x40
 3ff:	c3                   	ret    

00000400 <getpid>:
SYSCALL(getpid)
 400:	b8 0b 00 00 00       	mov    $0xb,%eax
 405:	cd 40                	int    $0x40
 407:	c3                   	ret    

00000408 <sbrk>:
SYSCALL(sbrk)
 408:	b8 0c 00 00 00       	mov    $0xc,%eax
 40d:	cd 40                	int    $0x40
 40f:	c3                   	ret    

00000410 <sleep>:
SYSCALL(sleep)
 410:	b8 0d 00 00 00       	mov    $0xd,%eax
 415:	cd 40                	int    $0x40
 417:	c3                   	ret    

00000418 <uptime>:
SYSCALL(uptime)
 418:	b8 0e 00 00 00       	mov    $0xe,%eax
 41d:	cd 40                	int    $0x40
 41f:	c3                   	ret    

00000420 <shutdown>:
SYSCALL(shutdown)
 420:	b8 16 00 00 00       	mov    $0x16,%eax
 425:	cd 40                	int    $0x40
 427:	c3                   	ret    

00000428 <enable_sched_trace>:
// CPS3250
SYSCALL(enable_sched_trace)
 428:	b8 17 00 00 00       	mov    $0x17,%eax
 42d:	cd 40                	int    $0x40
 42f:	c3                   	ret    

00000430 <set_running_threshold>:
SYSCALL(set_running_threshold)
 430:	b8 18 00 00 00       	mov    $0x18,%eax
 435:	cd 40                	int    $0x40
 437:	c3                   	ret    

00000438 <set_waiting_threshold>:
SYSCALL(set_waiting_threshold)
 438:	b8 19 00 00 00       	mov    $0x19,%eax
 43d:	cd 40                	int    $0x40
 43f:	c3                   	ret    

00000440 <set_rr_binding>:
 440:	b8 1a 00 00 00       	mov    $0x1a,%eax
 445:	cd 40                	int    $0x40
 447:	c3                   	ret    

00000448 <putc>:
#include "stat.h"
#include "user.h"

static void
putc(int fd, char c)
{
 448:	f3 0f 1e fb          	endbr32 
 44c:	55                   	push   %ebp
 44d:	89 e5                	mov    %esp,%ebp
 44f:	83 ec 18             	sub    $0x18,%esp
 452:	8b 45 0c             	mov    0xc(%ebp),%eax
 455:	88 45 f4             	mov    %al,-0xc(%ebp)
  write(fd, &c, 1);
 458:	83 ec 04             	sub    $0x4,%esp
 45b:	6a 01                	push   $0x1
 45d:	8d 45 f4             	lea    -0xc(%ebp),%eax
 460:	50                   	push   %eax
 461:	ff 75 08             	pushl  0x8(%ebp)
 464:	e8 37 ff ff ff       	call   3a0 <write>
 469:	83 c4 10             	add    $0x10,%esp
}
 46c:	90                   	nop
 46d:	c9                   	leave  
 46e:	c3                   	ret    

0000046f <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 46f:	f3 0f 1e fb          	endbr32 
 473:	55                   	push   %ebp
 474:	89 e5                	mov    %esp,%ebp
 476:	83 ec 28             	sub    $0x28,%esp
  static char digits[] = "0123456789ABCDEF";
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
 479:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  if(sgn && xx < 0){
 480:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
 484:	74 17                	je     49d <printint+0x2e>
 486:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
 48a:	79 11                	jns    49d <printint+0x2e>
    neg = 1;
 48c:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
    x = -xx;
 493:	8b 45 0c             	mov    0xc(%ebp),%eax
 496:	f7 d8                	neg    %eax
 498:	89 45 ec             	mov    %eax,-0x14(%ebp)
 49b:	eb 06                	jmp    4a3 <printint+0x34>
  } else {
    x = xx;
 49d:	8b 45 0c             	mov    0xc(%ebp),%eax
 4a0:	89 45 ec             	mov    %eax,-0x14(%ebp)
  }

  i = 0;
 4a3:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  do{
    buf[i++] = digits[x % base];
 4aa:	8b 4d 10             	mov    0x10(%ebp),%ecx
 4ad:	8b 45 ec             	mov    -0x14(%ebp),%eax
 4b0:	ba 00 00 00 00       	mov    $0x0,%edx
 4b5:	f7 f1                	div    %ecx
 4b7:	89 d1                	mov    %edx,%ecx
 4b9:	8b 45 f4             	mov    -0xc(%ebp),%eax
 4bc:	8d 50 01             	lea    0x1(%eax),%edx
 4bf:	89 55 f4             	mov    %edx,-0xc(%ebp)
 4c2:	0f b6 91 90 0b 00 00 	movzbl 0xb90(%ecx),%edx
 4c9:	88 54 05 dc          	mov    %dl,-0x24(%ebp,%eax,1)
  }while((x /= base) != 0);
 4cd:	8b 4d 10             	mov    0x10(%ebp),%ecx
 4d0:	8b 45 ec             	mov    -0x14(%ebp),%eax
 4d3:	ba 00 00 00 00       	mov    $0x0,%edx
 4d8:	f7 f1                	div    %ecx
 4da:	89 45 ec             	mov    %eax,-0x14(%ebp)
 4dd:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 4e1:	75 c7                	jne    4aa <printint+0x3b>
  if(neg)
 4e3:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 4e7:	74 2d                	je     516 <printint+0xa7>
    buf[i++] = '-';
 4e9:	8b 45 f4             	mov    -0xc(%ebp),%eax
 4ec:	8d 50 01             	lea    0x1(%eax),%edx
 4ef:	89 55 f4             	mov    %edx,-0xc(%ebp)
 4f2:	c6 44 05 dc 2d       	movb   $0x2d,-0x24(%ebp,%eax,1)

  while(--i >= 0)
 4f7:	eb 1d                	jmp    516 <printint+0xa7>
    putc(fd, buf[i]);
 4f9:	8d 55 dc             	lea    -0x24(%ebp),%edx
 4fc:	8b 45 f4             	mov    -0xc(%ebp),%eax
 4ff:	01 d0                	add    %edx,%eax
 501:	0f b6 00             	movzbl (%eax),%eax
 504:	0f be c0             	movsbl %al,%eax
 507:	83 ec 08             	sub    $0x8,%esp
 50a:	50                   	push   %eax
 50b:	ff 75 08             	pushl  0x8(%ebp)
 50e:	e8 35 ff ff ff       	call   448 <putc>
 513:	83 c4 10             	add    $0x10,%esp
  while(--i >= 0)
 516:	83 6d f4 01          	subl   $0x1,-0xc(%ebp)
 51a:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 51e:	79 d9                	jns    4f9 <printint+0x8a>
}
 520:	90                   	nop
 521:	90                   	nop
 522:	c9                   	leave  
 523:	c3                   	ret    

00000524 <printf>:

// Print to the given fd. Only understands %d, %x, %p, %s.
void
printf(int fd, char *fmt, ...)
{
 524:	f3 0f 1e fb          	endbr32 
 528:	55                   	push   %ebp
 529:	89 e5                	mov    %esp,%ebp
 52b:	83 ec 28             	sub    $0x28,%esp
  char *s;
  int c, i, state;
  uint *ap;

  state = 0;
 52e:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  ap = (uint*)(void*)&fmt + 1;
 535:	8d 45 0c             	lea    0xc(%ebp),%eax
 538:	83 c0 04             	add    $0x4,%eax
 53b:	89 45 e8             	mov    %eax,-0x18(%ebp)
  for(i = 0; fmt[i]; i++){
 53e:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
 545:	e9 59 01 00 00       	jmp    6a3 <printf+0x17f>
    c = fmt[i] & 0xff;
 54a:	8b 55 0c             	mov    0xc(%ebp),%edx
 54d:	8b 45 f0             	mov    -0x10(%ebp),%eax
 550:	01 d0                	add    %edx,%eax
 552:	0f b6 00             	movzbl (%eax),%eax
 555:	0f be c0             	movsbl %al,%eax
 558:	25 ff 00 00 00       	and    $0xff,%eax
 55d:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(state == 0){
 560:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 564:	75 2c                	jne    592 <printf+0x6e>
      if(c == '%'){
 566:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 56a:	75 0c                	jne    578 <printf+0x54>
        state = '%';
 56c:	c7 45 ec 25 00 00 00 	movl   $0x25,-0x14(%ebp)
 573:	e9 27 01 00 00       	jmp    69f <printf+0x17b>
      } else {
        putc(fd, c);
 578:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 57b:	0f be c0             	movsbl %al,%eax
 57e:	83 ec 08             	sub    $0x8,%esp
 581:	50                   	push   %eax
 582:	ff 75 08             	pushl  0x8(%ebp)
 585:	e8 be fe ff ff       	call   448 <putc>
 58a:	83 c4 10             	add    $0x10,%esp
 58d:	e9 0d 01 00 00       	jmp    69f <printf+0x17b>
      }
    } else if(state == '%'){
 592:	83 7d ec 25          	cmpl   $0x25,-0x14(%ebp)
 596:	0f 85 03 01 00 00    	jne    69f <printf+0x17b>
      if(c == 'd'){
 59c:	83 7d e4 64          	cmpl   $0x64,-0x1c(%ebp)
 5a0:	75 1e                	jne    5c0 <printf+0x9c>
        printint(fd, *ap, 10, 1);
 5a2:	8b 45 e8             	mov    -0x18(%ebp),%eax
 5a5:	8b 00                	mov    (%eax),%eax
 5a7:	6a 01                	push   $0x1
 5a9:	6a 0a                	push   $0xa
 5ab:	50                   	push   %eax
 5ac:	ff 75 08             	pushl  0x8(%ebp)
 5af:	e8 bb fe ff ff       	call   46f <printint>
 5b4:	83 c4 10             	add    $0x10,%esp
        ap++;
 5b7:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 5bb:	e9 d8 00 00 00       	jmp    698 <printf+0x174>
      } else if(c == 'x' || c == 'p'){
 5c0:	83 7d e4 78          	cmpl   $0x78,-0x1c(%ebp)
 5c4:	74 06                	je     5cc <printf+0xa8>
 5c6:	83 7d e4 70          	cmpl   $0x70,-0x1c(%ebp)
 5ca:	75 1e                	jne    5ea <printf+0xc6>
        printint(fd, *ap, 16, 0);
 5cc:	8b 45 e8             	mov    -0x18(%ebp),%eax
 5cf:	8b 00                	mov    (%eax),%eax
 5d1:	6a 00                	push   $0x0
 5d3:	6a 10                	push   $0x10
 5d5:	50                   	push   %eax
 5d6:	ff 75 08             	pushl  0x8(%ebp)
 5d9:	e8 91 fe ff ff       	call   46f <printint>
 5de:	83 c4 10             	add    $0x10,%esp
        ap++;
 5e1:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 5e5:	e9 ae 00 00 00       	jmp    698 <printf+0x174>
      } else if(c == 's'){
 5ea:	83 7d e4 73          	cmpl   $0x73,-0x1c(%ebp)
 5ee:	75 43                	jne    633 <printf+0x10f>
        s = (char*)*ap;
 5f0:	8b 45 e8             	mov    -0x18(%ebp),%eax
 5f3:	8b 00                	mov    (%eax),%eax
 5f5:	89 45 f4             	mov    %eax,-0xc(%ebp)
        ap++;
 5f8:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
        if(s == 0)
 5fc:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 600:	75 25                	jne    627 <printf+0x103>
          s = "(null)";
 602:	c7 45 f4 3b 09 00 00 	movl   $0x93b,-0xc(%ebp)
        while(*s != 0){
 609:	eb 1c                	jmp    627 <printf+0x103>
          putc(fd, *s);
 60b:	8b 45 f4             	mov    -0xc(%ebp),%eax
 60e:	0f b6 00             	movzbl (%eax),%eax
 611:	0f be c0             	movsbl %al,%eax
 614:	83 ec 08             	sub    $0x8,%esp
 617:	50                   	push   %eax
 618:	ff 75 08             	pushl  0x8(%ebp)
 61b:	e8 28 fe ff ff       	call   448 <putc>
 620:	83 c4 10             	add    $0x10,%esp
          s++;
 623:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
        while(*s != 0){
 627:	8b 45 f4             	mov    -0xc(%ebp),%eax
 62a:	0f b6 00             	movzbl (%eax),%eax
 62d:	84 c0                	test   %al,%al
 62f:	75 da                	jne    60b <printf+0xe7>
 631:	eb 65                	jmp    698 <printf+0x174>
        }
      } else if(c == 'c'){
 633:	83 7d e4 63          	cmpl   $0x63,-0x1c(%ebp)
 637:	75 1d                	jne    656 <printf+0x132>
        putc(fd, *ap);
 639:	8b 45 e8             	mov    -0x18(%ebp),%eax
 63c:	8b 00                	mov    (%eax),%eax
 63e:	0f be c0             	movsbl %al,%eax
 641:	83 ec 08             	sub    $0x8,%esp
 644:	50                   	push   %eax
 645:	ff 75 08             	pushl  0x8(%ebp)
 648:	e8 fb fd ff ff       	call   448 <putc>
 64d:	83 c4 10             	add    $0x10,%esp
        ap++;
 650:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 654:	eb 42                	jmp    698 <printf+0x174>
      } else if(c == '%'){
 656:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 65a:	75 17                	jne    673 <printf+0x14f>
        putc(fd, c);
 65c:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 65f:	0f be c0             	movsbl %al,%eax
 662:	83 ec 08             	sub    $0x8,%esp
 665:	50                   	push   %eax
 666:	ff 75 08             	pushl  0x8(%ebp)
 669:	e8 da fd ff ff       	call   448 <putc>
 66e:	83 c4 10             	add    $0x10,%esp
 671:	eb 25                	jmp    698 <printf+0x174>
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 673:	83 ec 08             	sub    $0x8,%esp
 676:	6a 25                	push   $0x25
 678:	ff 75 08             	pushl  0x8(%ebp)
 67b:	e8 c8 fd ff ff       	call   448 <putc>
 680:	83 c4 10             	add    $0x10,%esp
        putc(fd, c);
 683:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 686:	0f be c0             	movsbl %al,%eax
 689:	83 ec 08             	sub    $0x8,%esp
 68c:	50                   	push   %eax
 68d:	ff 75 08             	pushl  0x8(%ebp)
 690:	e8 b3 fd ff ff       	call   448 <putc>
 695:	83 c4 10             	add    $0x10,%esp
      }
      state = 0;
 698:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  for(i = 0; fmt[i]; i++){
 69f:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
 6a3:	8b 55 0c             	mov    0xc(%ebp),%edx
 6a6:	8b 45 f0             	mov    -0x10(%ebp),%eax
 6a9:	01 d0                	add    %edx,%eax
 6ab:	0f b6 00             	movzbl (%eax),%eax
 6ae:	84 c0                	test   %al,%al
 6b0:	0f 85 94 fe ff ff    	jne    54a <printf+0x26>
    }
  }
}
 6b6:	90                   	nop
 6b7:	90                   	nop
 6b8:	c9                   	leave  
 6b9:	c3                   	ret    

000006ba <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 6ba:	f3 0f 1e fb          	endbr32 
 6be:	55                   	push   %ebp
 6bf:	89 e5                	mov    %esp,%ebp
 6c1:	83 ec 10             	sub    $0x10,%esp
  Header *bp, *p;

  bp = (Header*)ap - 1;
 6c4:	8b 45 08             	mov    0x8(%ebp),%eax
 6c7:	83 e8 08             	sub    $0x8,%eax
 6ca:	89 45 f8             	mov    %eax,-0x8(%ebp)
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 6cd:	a1 ac 0b 00 00       	mov    0xbac,%eax
 6d2:	89 45 fc             	mov    %eax,-0x4(%ebp)
 6d5:	eb 24                	jmp    6fb <free+0x41>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 6d7:	8b 45 fc             	mov    -0x4(%ebp),%eax
 6da:	8b 00                	mov    (%eax),%eax
 6dc:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 6df:	72 12                	jb     6f3 <free+0x39>
 6e1:	8b 45 f8             	mov    -0x8(%ebp),%eax
 6e4:	3b 45 fc             	cmp    -0x4(%ebp),%eax
 6e7:	77 24                	ja     70d <free+0x53>
 6e9:	8b 45 fc             	mov    -0x4(%ebp),%eax
 6ec:	8b 00                	mov    (%eax),%eax
 6ee:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 6f1:	72 1a                	jb     70d <free+0x53>
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 6f3:	8b 45 fc             	mov    -0x4(%ebp),%eax
 6f6:	8b 00                	mov    (%eax),%eax
 6f8:	89 45 fc             	mov    %eax,-0x4(%ebp)
 6fb:	8b 45 f8             	mov    -0x8(%ebp),%eax
 6fe:	3b 45 fc             	cmp    -0x4(%ebp),%eax
 701:	76 d4                	jbe    6d7 <free+0x1d>
 703:	8b 45 fc             	mov    -0x4(%ebp),%eax
 706:	8b 00                	mov    (%eax),%eax
 708:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 70b:	73 ca                	jae    6d7 <free+0x1d>
      break;
  if(bp + bp->s.size == p->s.ptr){
 70d:	8b 45 f8             	mov    -0x8(%ebp),%eax
 710:	8b 40 04             	mov    0x4(%eax),%eax
 713:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 71a:	8b 45 f8             	mov    -0x8(%ebp),%eax
 71d:	01 c2                	add    %eax,%edx
 71f:	8b 45 fc             	mov    -0x4(%ebp),%eax
 722:	8b 00                	mov    (%eax),%eax
 724:	39 c2                	cmp    %eax,%edx
 726:	75 24                	jne    74c <free+0x92>
    bp->s.size += p->s.ptr->s.size;
 728:	8b 45 f8             	mov    -0x8(%ebp),%eax
 72b:	8b 50 04             	mov    0x4(%eax),%edx
 72e:	8b 45 fc             	mov    -0x4(%ebp),%eax
 731:	8b 00                	mov    (%eax),%eax
 733:	8b 40 04             	mov    0x4(%eax),%eax
 736:	01 c2                	add    %eax,%edx
 738:	8b 45 f8             	mov    -0x8(%ebp),%eax
 73b:	89 50 04             	mov    %edx,0x4(%eax)
    bp->s.ptr = p->s.ptr->s.ptr;
 73e:	8b 45 fc             	mov    -0x4(%ebp),%eax
 741:	8b 00                	mov    (%eax),%eax
 743:	8b 10                	mov    (%eax),%edx
 745:	8b 45 f8             	mov    -0x8(%ebp),%eax
 748:	89 10                	mov    %edx,(%eax)
 74a:	eb 0a                	jmp    756 <free+0x9c>
  } else
    bp->s.ptr = p->s.ptr;
 74c:	8b 45 fc             	mov    -0x4(%ebp),%eax
 74f:	8b 10                	mov    (%eax),%edx
 751:	8b 45 f8             	mov    -0x8(%ebp),%eax
 754:	89 10                	mov    %edx,(%eax)
  if(p + p->s.size == bp){
 756:	8b 45 fc             	mov    -0x4(%ebp),%eax
 759:	8b 40 04             	mov    0x4(%eax),%eax
 75c:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 763:	8b 45 fc             	mov    -0x4(%ebp),%eax
 766:	01 d0                	add    %edx,%eax
 768:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 76b:	75 20                	jne    78d <free+0xd3>
    p->s.size += bp->s.size;
 76d:	8b 45 fc             	mov    -0x4(%ebp),%eax
 770:	8b 50 04             	mov    0x4(%eax),%edx
 773:	8b 45 f8             	mov    -0x8(%ebp),%eax
 776:	8b 40 04             	mov    0x4(%eax),%eax
 779:	01 c2                	add    %eax,%edx
 77b:	8b 45 fc             	mov    -0x4(%ebp),%eax
 77e:	89 50 04             	mov    %edx,0x4(%eax)
    p->s.ptr = bp->s.ptr;
 781:	8b 45 f8             	mov    -0x8(%ebp),%eax
 784:	8b 10                	mov    (%eax),%edx
 786:	8b 45 fc             	mov    -0x4(%ebp),%eax
 789:	89 10                	mov    %edx,(%eax)
 78b:	eb 08                	jmp    795 <free+0xdb>
  } else
    p->s.ptr = bp;
 78d:	8b 45 fc             	mov    -0x4(%ebp),%eax
 790:	8b 55 f8             	mov    -0x8(%ebp),%edx
 793:	89 10                	mov    %edx,(%eax)
  freep = p;
 795:	8b 45 fc             	mov    -0x4(%ebp),%eax
 798:	a3 ac 0b 00 00       	mov    %eax,0xbac
}
 79d:	90                   	nop
 79e:	c9                   	leave  
 79f:	c3                   	ret    

000007a0 <morecore>:

static Header*
morecore(uint nu)
{
 7a0:	f3 0f 1e fb          	endbr32 
 7a4:	55                   	push   %ebp
 7a5:	89 e5                	mov    %esp,%ebp
 7a7:	83 ec 18             	sub    $0x18,%esp
  char *p;
  Header *hp;

  if(nu < 4096)
 7aa:	81 7d 08 ff 0f 00 00 	cmpl   $0xfff,0x8(%ebp)
 7b1:	77 07                	ja     7ba <morecore+0x1a>
    nu = 4096;
 7b3:	c7 45 08 00 10 00 00 	movl   $0x1000,0x8(%ebp)
  p = sbrk(nu * sizeof(Header));
 7ba:	8b 45 08             	mov    0x8(%ebp),%eax
 7bd:	c1 e0 03             	shl    $0x3,%eax
 7c0:	83 ec 0c             	sub    $0xc,%esp
 7c3:	50                   	push   %eax
 7c4:	e8 3f fc ff ff       	call   408 <sbrk>
 7c9:	83 c4 10             	add    $0x10,%esp
 7cc:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(p == (char*)-1)
 7cf:	83 7d f4 ff          	cmpl   $0xffffffff,-0xc(%ebp)
 7d3:	75 07                	jne    7dc <morecore+0x3c>
    return 0;
 7d5:	b8 00 00 00 00       	mov    $0x0,%eax
 7da:	eb 26                	jmp    802 <morecore+0x62>
  hp = (Header*)p;
 7dc:	8b 45 f4             	mov    -0xc(%ebp),%eax
 7df:	89 45 f0             	mov    %eax,-0x10(%ebp)
  hp->s.size = nu;
 7e2:	8b 45 f0             	mov    -0x10(%ebp),%eax
 7e5:	8b 55 08             	mov    0x8(%ebp),%edx
 7e8:	89 50 04             	mov    %edx,0x4(%eax)
  free((void*)(hp + 1));
 7eb:	8b 45 f0             	mov    -0x10(%ebp),%eax
 7ee:	83 c0 08             	add    $0x8,%eax
 7f1:	83 ec 0c             	sub    $0xc,%esp
 7f4:	50                   	push   %eax
 7f5:	e8 c0 fe ff ff       	call   6ba <free>
 7fa:	83 c4 10             	add    $0x10,%esp
  return freep;
 7fd:	a1 ac 0b 00 00       	mov    0xbac,%eax
}
 802:	c9                   	leave  
 803:	c3                   	ret    

00000804 <malloc>:

void*
malloc(uint nbytes)
{
 804:	f3 0f 1e fb          	endbr32 
 808:	55                   	push   %ebp
 809:	89 e5                	mov    %esp,%ebp
 80b:	83 ec 18             	sub    $0x18,%esp
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 80e:	8b 45 08             	mov    0x8(%ebp),%eax
 811:	83 c0 07             	add    $0x7,%eax
 814:	c1 e8 03             	shr    $0x3,%eax
 817:	83 c0 01             	add    $0x1,%eax
 81a:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if((prevp = freep) == 0){
 81d:	a1 ac 0b 00 00       	mov    0xbac,%eax
 822:	89 45 f0             	mov    %eax,-0x10(%ebp)
 825:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 829:	75 23                	jne    84e <malloc+0x4a>
    base.s.ptr = freep = prevp = &base;
 82b:	c7 45 f0 a4 0b 00 00 	movl   $0xba4,-0x10(%ebp)
 832:	8b 45 f0             	mov    -0x10(%ebp),%eax
 835:	a3 ac 0b 00 00       	mov    %eax,0xbac
 83a:	a1 ac 0b 00 00       	mov    0xbac,%eax
 83f:	a3 a4 0b 00 00       	mov    %eax,0xba4
    base.s.size = 0;
 844:	c7 05 a8 0b 00 00 00 	movl   $0x0,0xba8
 84b:	00 00 00 
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 84e:	8b 45 f0             	mov    -0x10(%ebp),%eax
 851:	8b 00                	mov    (%eax),%eax
 853:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 856:	8b 45 f4             	mov    -0xc(%ebp),%eax
 859:	8b 40 04             	mov    0x4(%eax),%eax
 85c:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 85f:	77 4d                	ja     8ae <malloc+0xaa>
      if(p->s.size == nunits)
 861:	8b 45 f4             	mov    -0xc(%ebp),%eax
 864:	8b 40 04             	mov    0x4(%eax),%eax
 867:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 86a:	75 0c                	jne    878 <malloc+0x74>
        prevp->s.ptr = p->s.ptr;
 86c:	8b 45 f4             	mov    -0xc(%ebp),%eax
 86f:	8b 10                	mov    (%eax),%edx
 871:	8b 45 f0             	mov    -0x10(%ebp),%eax
 874:	89 10                	mov    %edx,(%eax)
 876:	eb 26                	jmp    89e <malloc+0x9a>
      else {
        p->s.size -= nunits;
 878:	8b 45 f4             	mov    -0xc(%ebp),%eax
 87b:	8b 40 04             	mov    0x4(%eax),%eax
 87e:	2b 45 ec             	sub    -0x14(%ebp),%eax
 881:	89 c2                	mov    %eax,%edx
 883:	8b 45 f4             	mov    -0xc(%ebp),%eax
 886:	89 50 04             	mov    %edx,0x4(%eax)
        p += p->s.size;
 889:	8b 45 f4             	mov    -0xc(%ebp),%eax
 88c:	8b 40 04             	mov    0x4(%eax),%eax
 88f:	c1 e0 03             	shl    $0x3,%eax
 892:	01 45 f4             	add    %eax,-0xc(%ebp)
        p->s.size = nunits;
 895:	8b 45 f4             	mov    -0xc(%ebp),%eax
 898:	8b 55 ec             	mov    -0x14(%ebp),%edx
 89b:	89 50 04             	mov    %edx,0x4(%eax)
      }
      freep = prevp;
 89e:	8b 45 f0             	mov    -0x10(%ebp),%eax
 8a1:	a3 ac 0b 00 00       	mov    %eax,0xbac
      return (void*)(p + 1);
 8a6:	8b 45 f4             	mov    -0xc(%ebp),%eax
 8a9:	83 c0 08             	add    $0x8,%eax
 8ac:	eb 3b                	jmp    8e9 <malloc+0xe5>
    }
    if(p == freep)
 8ae:	a1 ac 0b 00 00       	mov    0xbac,%eax
 8b3:	39 45 f4             	cmp    %eax,-0xc(%ebp)
 8b6:	75 1e                	jne    8d6 <malloc+0xd2>
      if((p = morecore(nunits)) == 0)
 8b8:	83 ec 0c             	sub    $0xc,%esp
 8bb:	ff 75 ec             	pushl  -0x14(%ebp)
 8be:	e8 dd fe ff ff       	call   7a0 <morecore>
 8c3:	83 c4 10             	add    $0x10,%esp
 8c6:	89 45 f4             	mov    %eax,-0xc(%ebp)
 8c9:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 8cd:	75 07                	jne    8d6 <malloc+0xd2>
        return 0;
 8cf:	b8 00 00 00 00       	mov    $0x0,%eax
 8d4:	eb 13                	jmp    8e9 <malloc+0xe5>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 8d6:	8b 45 f4             	mov    -0xc(%ebp),%eax
 8d9:	89 45 f0             	mov    %eax,-0x10(%ebp)
 8dc:	8b 45 f4             	mov    -0xc(%ebp),%eax
 8df:	8b 00                	mov    (%eax),%eax
 8e1:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 8e4:	e9 6d ff ff ff       	jmp    856 <malloc+0x52>
  }
}
 8e9:	c9                   	leave  
 8ea:	c3                   	ret    
