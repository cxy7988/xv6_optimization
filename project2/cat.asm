
_cat:     file format elf32-i386


Disassembly of section .text:

00000000 <cat>:

char buf[512];

void
cat(int fd)
{
   0:	f3 0f 1e fb          	endbr32 
   4:	55                   	push   %ebp
   5:	89 e5                	mov    %esp,%ebp
   7:	83 ec 18             	sub    $0x18,%esp
  int n;

  while((n = read(fd, buf, sizeof(buf))) > 0)
   a:	eb 15                	jmp    21 <cat+0x21>
    write(1, buf, n);
   c:	83 ec 04             	sub    $0x4,%esp
   f:	ff 75 f4             	pushl  -0xc(%ebp)
  12:	68 c0 0b 00 00       	push   $0xbc0
  17:	6a 01                	push   $0x1
  19:	e8 94 03 00 00       	call   3b2 <write>
  1e:	83 c4 10             	add    $0x10,%esp
  while((n = read(fd, buf, sizeof(buf))) > 0)
  21:	83 ec 04             	sub    $0x4,%esp
  24:	68 00 02 00 00       	push   $0x200
  29:	68 c0 0b 00 00       	push   $0xbc0
  2e:	ff 75 08             	pushl  0x8(%ebp)
  31:	e8 74 03 00 00       	call   3aa <read>
  36:	83 c4 10             	add    $0x10,%esp
  39:	89 45 f4             	mov    %eax,-0xc(%ebp)
  3c:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
  40:	7f ca                	jg     c <cat+0xc>
  if(n < 0){
  42:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
  46:	79 17                	jns    5f <cat+0x5f>
    printf(1, "cat: read error\n");
  48:	83 ec 08             	sub    $0x8,%esp
  4b:	68 ed 08 00 00       	push   $0x8ed
  50:	6a 01                	push   $0x1
  52:	e8 cf 04 00 00       	call   526 <printf>
  57:	83 c4 10             	add    $0x10,%esp
    exit();
  5a:	e8 33 03 00 00       	call   392 <exit>
  }
}
  5f:	90                   	nop
  60:	c9                   	leave  
  61:	c3                   	ret    

00000062 <main>:

int
main(int argc, char *argv[])
{
  62:	f3 0f 1e fb          	endbr32 
  66:	8d 4c 24 04          	lea    0x4(%esp),%ecx
  6a:	83 e4 f0             	and    $0xfffffff0,%esp
  6d:	ff 71 fc             	pushl  -0x4(%ecx)
  70:	55                   	push   %ebp
  71:	89 e5                	mov    %esp,%ebp
  73:	53                   	push   %ebx
  74:	51                   	push   %ecx
  75:	83 ec 10             	sub    $0x10,%esp
  78:	89 cb                	mov    %ecx,%ebx
  int fd, i;

  if(argc <= 1){
  7a:	83 3b 01             	cmpl   $0x1,(%ebx)
  7d:	7f 12                	jg     91 <main+0x2f>
    cat(0);
  7f:	83 ec 0c             	sub    $0xc,%esp
  82:	6a 00                	push   $0x0
  84:	e8 77 ff ff ff       	call   0 <cat>
  89:	83 c4 10             	add    $0x10,%esp
    exit();
  8c:	e8 01 03 00 00       	call   392 <exit>
  }

  for(i = 1; i < argc; i++){
  91:	c7 45 f4 01 00 00 00 	movl   $0x1,-0xc(%ebp)
  98:	eb 71                	jmp    10b <main+0xa9>
    if((fd = open(argv[i], 0)) < 0){
  9a:	8b 45 f4             	mov    -0xc(%ebp),%eax
  9d:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
  a4:	8b 43 04             	mov    0x4(%ebx),%eax
  a7:	01 d0                	add    %edx,%eax
  a9:	8b 00                	mov    (%eax),%eax
  ab:	83 ec 08             	sub    $0x8,%esp
  ae:	6a 00                	push   $0x0
  b0:	50                   	push   %eax
  b1:	e8 1c 03 00 00       	call   3d2 <open>
  b6:	83 c4 10             	add    $0x10,%esp
  b9:	89 45 f0             	mov    %eax,-0x10(%ebp)
  bc:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
  c0:	79 29                	jns    eb <main+0x89>
      printf(1, "cat: cannot open %s\n", argv[i]);
  c2:	8b 45 f4             	mov    -0xc(%ebp),%eax
  c5:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
  cc:	8b 43 04             	mov    0x4(%ebx),%eax
  cf:	01 d0                	add    %edx,%eax
  d1:	8b 00                	mov    (%eax),%eax
  d3:	83 ec 04             	sub    $0x4,%esp
  d6:	50                   	push   %eax
  d7:	68 fe 08 00 00       	push   $0x8fe
  dc:	6a 01                	push   $0x1
  de:	e8 43 04 00 00       	call   526 <printf>
  e3:	83 c4 10             	add    $0x10,%esp
      exit();
  e6:	e8 a7 02 00 00       	call   392 <exit>
    }
    cat(fd);
  eb:	83 ec 0c             	sub    $0xc,%esp
  ee:	ff 75 f0             	pushl  -0x10(%ebp)
  f1:	e8 0a ff ff ff       	call   0 <cat>
  f6:	83 c4 10             	add    $0x10,%esp
    close(fd);
  f9:	83 ec 0c             	sub    $0xc,%esp
  fc:	ff 75 f0             	pushl  -0x10(%ebp)
  ff:	e8 b6 02 00 00       	call   3ba <close>
 104:	83 c4 10             	add    $0x10,%esp
  for(i = 1; i < argc; i++){
 107:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
 10b:	8b 45 f4             	mov    -0xc(%ebp),%eax
 10e:	3b 03                	cmp    (%ebx),%eax
 110:	7c 88                	jl     9a <main+0x38>
  }
  exit();
 112:	e8 7b 02 00 00       	call   392 <exit>

00000117 <stosb>:
               "cc");
}

static inline void
stosb(void *addr, int data, int cnt)
{
 117:	55                   	push   %ebp
 118:	89 e5                	mov    %esp,%ebp
 11a:	57                   	push   %edi
 11b:	53                   	push   %ebx
  asm volatile("cld; rep stosb" :
 11c:	8b 4d 08             	mov    0x8(%ebp),%ecx
 11f:	8b 55 10             	mov    0x10(%ebp),%edx
 122:	8b 45 0c             	mov    0xc(%ebp),%eax
 125:	89 cb                	mov    %ecx,%ebx
 127:	89 df                	mov    %ebx,%edi
 129:	89 d1                	mov    %edx,%ecx
 12b:	fc                   	cld    
 12c:	f3 aa                	rep stos %al,%es:(%edi)
 12e:	89 ca                	mov    %ecx,%edx
 130:	89 fb                	mov    %edi,%ebx
 132:	89 5d 08             	mov    %ebx,0x8(%ebp)
 135:	89 55 10             	mov    %edx,0x10(%ebp)
               "=D" (addr), "=c" (cnt) :
               "0" (addr), "1" (cnt), "a" (data) :
               "memory", "cc");
}
 138:	90                   	nop
 139:	5b                   	pop    %ebx
 13a:	5f                   	pop    %edi
 13b:	5d                   	pop    %ebp
 13c:	c3                   	ret    

0000013d <strcpy>:
#include "user.h"
#include "x86.h"

char*
strcpy(char *s, char *t)
{
 13d:	f3 0f 1e fb          	endbr32 
 141:	55                   	push   %ebp
 142:	89 e5                	mov    %esp,%ebp
 144:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
 147:	8b 45 08             	mov    0x8(%ebp),%eax
 14a:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while((*s++ = *t++) != 0)
 14d:	90                   	nop
 14e:	8b 55 0c             	mov    0xc(%ebp),%edx
 151:	8d 42 01             	lea    0x1(%edx),%eax
 154:	89 45 0c             	mov    %eax,0xc(%ebp)
 157:	8b 45 08             	mov    0x8(%ebp),%eax
 15a:	8d 48 01             	lea    0x1(%eax),%ecx
 15d:	89 4d 08             	mov    %ecx,0x8(%ebp)
 160:	0f b6 12             	movzbl (%edx),%edx
 163:	88 10                	mov    %dl,(%eax)
 165:	0f b6 00             	movzbl (%eax),%eax
 168:	84 c0                	test   %al,%al
 16a:	75 e2                	jne    14e <strcpy+0x11>
    ;
  return os;
 16c:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 16f:	c9                   	leave  
 170:	c3                   	ret    

00000171 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 171:	f3 0f 1e fb          	endbr32 
 175:	55                   	push   %ebp
 176:	89 e5                	mov    %esp,%ebp
  while(*p && *p == *q)
 178:	eb 08                	jmp    182 <strcmp+0x11>
    p++, q++;
 17a:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 17e:	83 45 0c 01          	addl   $0x1,0xc(%ebp)
  while(*p && *p == *q)
 182:	8b 45 08             	mov    0x8(%ebp),%eax
 185:	0f b6 00             	movzbl (%eax),%eax
 188:	84 c0                	test   %al,%al
 18a:	74 10                	je     19c <strcmp+0x2b>
 18c:	8b 45 08             	mov    0x8(%ebp),%eax
 18f:	0f b6 10             	movzbl (%eax),%edx
 192:	8b 45 0c             	mov    0xc(%ebp),%eax
 195:	0f b6 00             	movzbl (%eax),%eax
 198:	38 c2                	cmp    %al,%dl
 19a:	74 de                	je     17a <strcmp+0x9>
  return (uchar)*p - (uchar)*q;
 19c:	8b 45 08             	mov    0x8(%ebp),%eax
 19f:	0f b6 00             	movzbl (%eax),%eax
 1a2:	0f b6 d0             	movzbl %al,%edx
 1a5:	8b 45 0c             	mov    0xc(%ebp),%eax
 1a8:	0f b6 00             	movzbl (%eax),%eax
 1ab:	0f b6 c0             	movzbl %al,%eax
 1ae:	29 c2                	sub    %eax,%edx
 1b0:	89 d0                	mov    %edx,%eax
}
 1b2:	5d                   	pop    %ebp
 1b3:	c3                   	ret    

000001b4 <strlen>:

uint
strlen(char *s)
{
 1b4:	f3 0f 1e fb          	endbr32 
 1b8:	55                   	push   %ebp
 1b9:	89 e5                	mov    %esp,%ebp
 1bb:	83 ec 10             	sub    $0x10,%esp
  int n;

  for(n = 0; s[n]; n++)
 1be:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
 1c5:	eb 04                	jmp    1cb <strlen+0x17>
 1c7:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
 1cb:	8b 55 fc             	mov    -0x4(%ebp),%edx
 1ce:	8b 45 08             	mov    0x8(%ebp),%eax
 1d1:	01 d0                	add    %edx,%eax
 1d3:	0f b6 00             	movzbl (%eax),%eax
 1d6:	84 c0                	test   %al,%al
 1d8:	75 ed                	jne    1c7 <strlen+0x13>
    ;
  return n;
 1da:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 1dd:	c9                   	leave  
 1de:	c3                   	ret    

000001df <memset>:

void*
memset(void *dst, int c, uint n)
{
 1df:	f3 0f 1e fb          	endbr32 
 1e3:	55                   	push   %ebp
 1e4:	89 e5                	mov    %esp,%ebp
  stosb(dst, c, n);
 1e6:	8b 45 10             	mov    0x10(%ebp),%eax
 1e9:	50                   	push   %eax
 1ea:	ff 75 0c             	pushl  0xc(%ebp)
 1ed:	ff 75 08             	pushl  0x8(%ebp)
 1f0:	e8 22 ff ff ff       	call   117 <stosb>
 1f5:	83 c4 0c             	add    $0xc,%esp
  return dst;
 1f8:	8b 45 08             	mov    0x8(%ebp),%eax
}
 1fb:	c9                   	leave  
 1fc:	c3                   	ret    

000001fd <strchr>:

char*
strchr(const char *s, char c)
{
 1fd:	f3 0f 1e fb          	endbr32 
 201:	55                   	push   %ebp
 202:	89 e5                	mov    %esp,%ebp
 204:	83 ec 04             	sub    $0x4,%esp
 207:	8b 45 0c             	mov    0xc(%ebp),%eax
 20a:	88 45 fc             	mov    %al,-0x4(%ebp)
  for(; *s; s++)
 20d:	eb 14                	jmp    223 <strchr+0x26>
    if(*s == c)
 20f:	8b 45 08             	mov    0x8(%ebp),%eax
 212:	0f b6 00             	movzbl (%eax),%eax
 215:	38 45 fc             	cmp    %al,-0x4(%ebp)
 218:	75 05                	jne    21f <strchr+0x22>
      return (char*)s;
 21a:	8b 45 08             	mov    0x8(%ebp),%eax
 21d:	eb 13                	jmp    232 <strchr+0x35>
  for(; *s; s++)
 21f:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 223:	8b 45 08             	mov    0x8(%ebp),%eax
 226:	0f b6 00             	movzbl (%eax),%eax
 229:	84 c0                	test   %al,%al
 22b:	75 e2                	jne    20f <strchr+0x12>
  return 0;
 22d:	b8 00 00 00 00       	mov    $0x0,%eax
}
 232:	c9                   	leave  
 233:	c3                   	ret    

00000234 <gets>:

char*
gets(char *buf, int max)
{
 234:	f3 0f 1e fb          	endbr32 
 238:	55                   	push   %ebp
 239:	89 e5                	mov    %esp,%ebp
 23b:	83 ec 18             	sub    $0x18,%esp
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 23e:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
 245:	eb 42                	jmp    289 <gets+0x55>
    cc = read(0, &c, 1);
 247:	83 ec 04             	sub    $0x4,%esp
 24a:	6a 01                	push   $0x1
 24c:	8d 45 ef             	lea    -0x11(%ebp),%eax
 24f:	50                   	push   %eax
 250:	6a 00                	push   $0x0
 252:	e8 53 01 00 00       	call   3aa <read>
 257:	83 c4 10             	add    $0x10,%esp
 25a:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(cc < 1)
 25d:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 261:	7e 33                	jle    296 <gets+0x62>
      break;
    buf[i++] = c;
 263:	8b 45 f4             	mov    -0xc(%ebp),%eax
 266:	8d 50 01             	lea    0x1(%eax),%edx
 269:	89 55 f4             	mov    %edx,-0xc(%ebp)
 26c:	89 c2                	mov    %eax,%edx
 26e:	8b 45 08             	mov    0x8(%ebp),%eax
 271:	01 c2                	add    %eax,%edx
 273:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 277:	88 02                	mov    %al,(%edx)
    if(c == '\n' || c == '\r')
 279:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 27d:	3c 0a                	cmp    $0xa,%al
 27f:	74 16                	je     297 <gets+0x63>
 281:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 285:	3c 0d                	cmp    $0xd,%al
 287:	74 0e                	je     297 <gets+0x63>
  for(i=0; i+1 < max; ){
 289:	8b 45 f4             	mov    -0xc(%ebp),%eax
 28c:	83 c0 01             	add    $0x1,%eax
 28f:	39 45 0c             	cmp    %eax,0xc(%ebp)
 292:	7f b3                	jg     247 <gets+0x13>
 294:	eb 01                	jmp    297 <gets+0x63>
      break;
 296:	90                   	nop
      break;
  }
  buf[i] = '\0';
 297:	8b 55 f4             	mov    -0xc(%ebp),%edx
 29a:	8b 45 08             	mov    0x8(%ebp),%eax
 29d:	01 d0                	add    %edx,%eax
 29f:	c6 00 00             	movb   $0x0,(%eax)
  return buf;
 2a2:	8b 45 08             	mov    0x8(%ebp),%eax
}
 2a5:	c9                   	leave  
 2a6:	c3                   	ret    

000002a7 <stat>:

int
stat(char *n, struct stat *st)
{
 2a7:	f3 0f 1e fb          	endbr32 
 2ab:	55                   	push   %ebp
 2ac:	89 e5                	mov    %esp,%ebp
 2ae:	83 ec 18             	sub    $0x18,%esp
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 2b1:	83 ec 08             	sub    $0x8,%esp
 2b4:	6a 00                	push   $0x0
 2b6:	ff 75 08             	pushl  0x8(%ebp)
 2b9:	e8 14 01 00 00       	call   3d2 <open>
 2be:	83 c4 10             	add    $0x10,%esp
 2c1:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(fd < 0)
 2c4:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 2c8:	79 07                	jns    2d1 <stat+0x2a>
    return -1;
 2ca:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
 2cf:	eb 25                	jmp    2f6 <stat+0x4f>
  r = fstat(fd, st);
 2d1:	83 ec 08             	sub    $0x8,%esp
 2d4:	ff 75 0c             	pushl  0xc(%ebp)
 2d7:	ff 75 f4             	pushl  -0xc(%ebp)
 2da:	e8 0b 01 00 00       	call   3ea <fstat>
 2df:	83 c4 10             	add    $0x10,%esp
 2e2:	89 45 f0             	mov    %eax,-0x10(%ebp)
  close(fd);
 2e5:	83 ec 0c             	sub    $0xc,%esp
 2e8:	ff 75 f4             	pushl  -0xc(%ebp)
 2eb:	e8 ca 00 00 00       	call   3ba <close>
 2f0:	83 c4 10             	add    $0x10,%esp
  return r;
 2f3:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
 2f6:	c9                   	leave  
 2f7:	c3                   	ret    

000002f8 <atoi>:

int
atoi(const char *s)
{
 2f8:	f3 0f 1e fb          	endbr32 
 2fc:	55                   	push   %ebp
 2fd:	89 e5                	mov    %esp,%ebp
 2ff:	83 ec 10             	sub    $0x10,%esp
  int n;

  n = 0;
 302:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 309:	eb 25                	jmp    330 <atoi+0x38>
    n = n*10 + *s++ - '0';
 30b:	8b 55 fc             	mov    -0x4(%ebp),%edx
 30e:	89 d0                	mov    %edx,%eax
 310:	c1 e0 02             	shl    $0x2,%eax
 313:	01 d0                	add    %edx,%eax
 315:	01 c0                	add    %eax,%eax
 317:	89 c1                	mov    %eax,%ecx
 319:	8b 45 08             	mov    0x8(%ebp),%eax
 31c:	8d 50 01             	lea    0x1(%eax),%edx
 31f:	89 55 08             	mov    %edx,0x8(%ebp)
 322:	0f b6 00             	movzbl (%eax),%eax
 325:	0f be c0             	movsbl %al,%eax
 328:	01 c8                	add    %ecx,%eax
 32a:	83 e8 30             	sub    $0x30,%eax
 32d:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 330:	8b 45 08             	mov    0x8(%ebp),%eax
 333:	0f b6 00             	movzbl (%eax),%eax
 336:	3c 2f                	cmp    $0x2f,%al
 338:	7e 0a                	jle    344 <atoi+0x4c>
 33a:	8b 45 08             	mov    0x8(%ebp),%eax
 33d:	0f b6 00             	movzbl (%eax),%eax
 340:	3c 39                	cmp    $0x39,%al
 342:	7e c7                	jle    30b <atoi+0x13>
  return n;
 344:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 347:	c9                   	leave  
 348:	c3                   	ret    

00000349 <memmove>:

void*
memmove(void *vdst, void *vsrc, int n)
{
 349:	f3 0f 1e fb          	endbr32 
 34d:	55                   	push   %ebp
 34e:	89 e5                	mov    %esp,%ebp
 350:	83 ec 10             	sub    $0x10,%esp
  char *dst, *src;
  
  dst = vdst;
 353:	8b 45 08             	mov    0x8(%ebp),%eax
 356:	89 45 fc             	mov    %eax,-0x4(%ebp)
  src = vsrc;
 359:	8b 45 0c             	mov    0xc(%ebp),%eax
 35c:	89 45 f8             	mov    %eax,-0x8(%ebp)
  while(n-- > 0)
 35f:	eb 17                	jmp    378 <memmove+0x2f>
    *dst++ = *src++;
 361:	8b 55 f8             	mov    -0x8(%ebp),%edx
 364:	8d 42 01             	lea    0x1(%edx),%eax
 367:	89 45 f8             	mov    %eax,-0x8(%ebp)
 36a:	8b 45 fc             	mov    -0x4(%ebp),%eax
 36d:	8d 48 01             	lea    0x1(%eax),%ecx
 370:	89 4d fc             	mov    %ecx,-0x4(%ebp)
 373:	0f b6 12             	movzbl (%edx),%edx
 376:	88 10                	mov    %dl,(%eax)
  while(n-- > 0)
 378:	8b 45 10             	mov    0x10(%ebp),%eax
 37b:	8d 50 ff             	lea    -0x1(%eax),%edx
 37e:	89 55 10             	mov    %edx,0x10(%ebp)
 381:	85 c0                	test   %eax,%eax
 383:	7f dc                	jg     361 <memmove+0x18>
  return vdst;
 385:	8b 45 08             	mov    0x8(%ebp),%eax
}
 388:	c9                   	leave  
 389:	c3                   	ret    

0000038a <fork>:
  name: \
    movl $SYS_ ## name, %eax; \
    int $T_SYSCALL; \
    ret

SYSCALL(fork)
 38a:	b8 01 00 00 00       	mov    $0x1,%eax
 38f:	cd 40                	int    $0x40
 391:	c3                   	ret    

00000392 <exit>:
SYSCALL(exit)
 392:	b8 02 00 00 00       	mov    $0x2,%eax
 397:	cd 40                	int    $0x40
 399:	c3                   	ret    

0000039a <wait>:
SYSCALL(wait)
 39a:	b8 03 00 00 00       	mov    $0x3,%eax
 39f:	cd 40                	int    $0x40
 3a1:	c3                   	ret    

000003a2 <pipe>:
SYSCALL(pipe)
 3a2:	b8 04 00 00 00       	mov    $0x4,%eax
 3a7:	cd 40                	int    $0x40
 3a9:	c3                   	ret    

000003aa <read>:
SYSCALL(read)
 3aa:	b8 05 00 00 00       	mov    $0x5,%eax
 3af:	cd 40                	int    $0x40
 3b1:	c3                   	ret    

000003b2 <write>:
SYSCALL(write)
 3b2:	b8 10 00 00 00       	mov    $0x10,%eax
 3b7:	cd 40                	int    $0x40
 3b9:	c3                   	ret    

000003ba <close>:
SYSCALL(close)
 3ba:	b8 15 00 00 00       	mov    $0x15,%eax
 3bf:	cd 40                	int    $0x40
 3c1:	c3                   	ret    

000003c2 <kill>:
SYSCALL(kill)
 3c2:	b8 06 00 00 00       	mov    $0x6,%eax
 3c7:	cd 40                	int    $0x40
 3c9:	c3                   	ret    

000003ca <exec>:
SYSCALL(exec)
 3ca:	b8 07 00 00 00       	mov    $0x7,%eax
 3cf:	cd 40                	int    $0x40
 3d1:	c3                   	ret    

000003d2 <open>:
SYSCALL(open)
 3d2:	b8 0f 00 00 00       	mov    $0xf,%eax
 3d7:	cd 40                	int    $0x40
 3d9:	c3                   	ret    

000003da <mknod>:
SYSCALL(mknod)
 3da:	b8 11 00 00 00       	mov    $0x11,%eax
 3df:	cd 40                	int    $0x40
 3e1:	c3                   	ret    

000003e2 <unlink>:
SYSCALL(unlink)
 3e2:	b8 12 00 00 00       	mov    $0x12,%eax
 3e7:	cd 40                	int    $0x40
 3e9:	c3                   	ret    

000003ea <fstat>:
SYSCALL(fstat)
 3ea:	b8 08 00 00 00       	mov    $0x8,%eax
 3ef:	cd 40                	int    $0x40
 3f1:	c3                   	ret    

000003f2 <link>:
SYSCALL(link)
 3f2:	b8 13 00 00 00       	mov    $0x13,%eax
 3f7:	cd 40                	int    $0x40
 3f9:	c3                   	ret    

000003fa <mkdir>:
SYSCALL(mkdir)
 3fa:	b8 14 00 00 00       	mov    $0x14,%eax
 3ff:	cd 40                	int    $0x40
 401:	c3                   	ret    

00000402 <chdir>:
SYSCALL(chdir)
 402:	b8 09 00 00 00       	mov    $0x9,%eax
 407:	cd 40                	int    $0x40
 409:	c3                   	ret    

0000040a <dup>:
SYSCALL(dup)
 40a:	b8 0a 00 00 00       	mov    $0xa,%eax
 40f:	cd 40                	int    $0x40
 411:	c3                   	ret    

00000412 <getpid>:
SYSCALL(getpid)
 412:	b8 0b 00 00 00       	mov    $0xb,%eax
 417:	cd 40                	int    $0x40
 419:	c3                   	ret    

0000041a <sbrk>:
SYSCALL(sbrk)
 41a:	b8 0c 00 00 00       	mov    $0xc,%eax
 41f:	cd 40                	int    $0x40
 421:	c3                   	ret    

00000422 <sleep>:
SYSCALL(sleep)
 422:	b8 0d 00 00 00       	mov    $0xd,%eax
 427:	cd 40                	int    $0x40
 429:	c3                   	ret    

0000042a <uptime>:
SYSCALL(uptime)
 42a:	b8 0e 00 00 00       	mov    $0xe,%eax
 42f:	cd 40                	int    $0x40
 431:	c3                   	ret    

00000432 <shutdown>:
// CPS3250
SYSCALL(shutdown)
 432:	b8 16 00 00 00       	mov    $0x16,%eax
 437:	cd 40                	int    $0x40
 439:	c3                   	ret    

0000043a <print_free_frame_cnt>:
SYSCALL(print_free_frame_cnt)
 43a:	b8 17 00 00 00       	mov    $0x17,%eax
 43f:	cd 40                	int    $0x40
 441:	c3                   	ret    

00000442 <set_page_allocator>:
 442:	b8 18 00 00 00       	mov    $0x18,%eax
 447:	cd 40                	int    $0x40
 449:	c3                   	ret    

0000044a <putc>:
#include "stat.h"
#include "user.h"

static void
putc(int fd, char c)
{
 44a:	f3 0f 1e fb          	endbr32 
 44e:	55                   	push   %ebp
 44f:	89 e5                	mov    %esp,%ebp
 451:	83 ec 18             	sub    $0x18,%esp
 454:	8b 45 0c             	mov    0xc(%ebp),%eax
 457:	88 45 f4             	mov    %al,-0xc(%ebp)
  write(fd, &c, 1);
 45a:	83 ec 04             	sub    $0x4,%esp
 45d:	6a 01                	push   $0x1
 45f:	8d 45 f4             	lea    -0xc(%ebp),%eax
 462:	50                   	push   %eax
 463:	ff 75 08             	pushl  0x8(%ebp)
 466:	e8 47 ff ff ff       	call   3b2 <write>
 46b:	83 c4 10             	add    $0x10,%esp
}
 46e:	90                   	nop
 46f:	c9                   	leave  
 470:	c3                   	ret    

00000471 <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 471:	f3 0f 1e fb          	endbr32 
 475:	55                   	push   %ebp
 476:	89 e5                	mov    %esp,%ebp
 478:	83 ec 28             	sub    $0x28,%esp
  static char digits[] = "0123456789ABCDEF";
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
 47b:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  if(sgn && xx < 0){
 482:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
 486:	74 17                	je     49f <printint+0x2e>
 488:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
 48c:	79 11                	jns    49f <printint+0x2e>
    neg = 1;
 48e:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
    x = -xx;
 495:	8b 45 0c             	mov    0xc(%ebp),%eax
 498:	f7 d8                	neg    %eax
 49a:	89 45 ec             	mov    %eax,-0x14(%ebp)
 49d:	eb 06                	jmp    4a5 <printint+0x34>
  } else {
    x = xx;
 49f:	8b 45 0c             	mov    0xc(%ebp),%eax
 4a2:	89 45 ec             	mov    %eax,-0x14(%ebp)
  }

  i = 0;
 4a5:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  do{
    buf[i++] = digits[x % base];
 4ac:	8b 4d 10             	mov    0x10(%ebp),%ecx
 4af:	8b 45 ec             	mov    -0x14(%ebp),%eax
 4b2:	ba 00 00 00 00       	mov    $0x0,%edx
 4b7:	f7 f1                	div    %ecx
 4b9:	89 d1                	mov    %edx,%ecx
 4bb:	8b 45 f4             	mov    -0xc(%ebp),%eax
 4be:	8d 50 01             	lea    0x1(%eax),%edx
 4c1:	89 55 f4             	mov    %edx,-0xc(%ebp)
 4c4:	0f b6 91 84 0b 00 00 	movzbl 0xb84(%ecx),%edx
 4cb:	88 54 05 dc          	mov    %dl,-0x24(%ebp,%eax,1)
  }while((x /= base) != 0);
 4cf:	8b 4d 10             	mov    0x10(%ebp),%ecx
 4d2:	8b 45 ec             	mov    -0x14(%ebp),%eax
 4d5:	ba 00 00 00 00       	mov    $0x0,%edx
 4da:	f7 f1                	div    %ecx
 4dc:	89 45 ec             	mov    %eax,-0x14(%ebp)
 4df:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 4e3:	75 c7                	jne    4ac <printint+0x3b>
  if(neg)
 4e5:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 4e9:	74 2d                	je     518 <printint+0xa7>
    buf[i++] = '-';
 4eb:	8b 45 f4             	mov    -0xc(%ebp),%eax
 4ee:	8d 50 01             	lea    0x1(%eax),%edx
 4f1:	89 55 f4             	mov    %edx,-0xc(%ebp)
 4f4:	c6 44 05 dc 2d       	movb   $0x2d,-0x24(%ebp,%eax,1)

  while(--i >= 0)
 4f9:	eb 1d                	jmp    518 <printint+0xa7>
    putc(fd, buf[i]);
 4fb:	8d 55 dc             	lea    -0x24(%ebp),%edx
 4fe:	8b 45 f4             	mov    -0xc(%ebp),%eax
 501:	01 d0                	add    %edx,%eax
 503:	0f b6 00             	movzbl (%eax),%eax
 506:	0f be c0             	movsbl %al,%eax
 509:	83 ec 08             	sub    $0x8,%esp
 50c:	50                   	push   %eax
 50d:	ff 75 08             	pushl  0x8(%ebp)
 510:	e8 35 ff ff ff       	call   44a <putc>
 515:	83 c4 10             	add    $0x10,%esp
  while(--i >= 0)
 518:	83 6d f4 01          	subl   $0x1,-0xc(%ebp)
 51c:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 520:	79 d9                	jns    4fb <printint+0x8a>
}
 522:	90                   	nop
 523:	90                   	nop
 524:	c9                   	leave  
 525:	c3                   	ret    

00000526 <printf>:

// Print to the given fd. Only understands %d, %x, %p, %s.
void
printf(int fd, char *fmt, ...)
{
 526:	f3 0f 1e fb          	endbr32 
 52a:	55                   	push   %ebp
 52b:	89 e5                	mov    %esp,%ebp
 52d:	83 ec 28             	sub    $0x28,%esp
  char *s;
  int c, i, state;
  uint *ap;

  state = 0;
 530:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  ap = (uint*)(void*)&fmt + 1;
 537:	8d 45 0c             	lea    0xc(%ebp),%eax
 53a:	83 c0 04             	add    $0x4,%eax
 53d:	89 45 e8             	mov    %eax,-0x18(%ebp)
  for(i = 0; fmt[i]; i++){
 540:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
 547:	e9 59 01 00 00       	jmp    6a5 <printf+0x17f>
    c = fmt[i] & 0xff;
 54c:	8b 55 0c             	mov    0xc(%ebp),%edx
 54f:	8b 45 f0             	mov    -0x10(%ebp),%eax
 552:	01 d0                	add    %edx,%eax
 554:	0f b6 00             	movzbl (%eax),%eax
 557:	0f be c0             	movsbl %al,%eax
 55a:	25 ff 00 00 00       	and    $0xff,%eax
 55f:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(state == 0){
 562:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 566:	75 2c                	jne    594 <printf+0x6e>
      if(c == '%'){
 568:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 56c:	75 0c                	jne    57a <printf+0x54>
        state = '%';
 56e:	c7 45 ec 25 00 00 00 	movl   $0x25,-0x14(%ebp)
 575:	e9 27 01 00 00       	jmp    6a1 <printf+0x17b>
      } else {
        putc(fd, c);
 57a:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 57d:	0f be c0             	movsbl %al,%eax
 580:	83 ec 08             	sub    $0x8,%esp
 583:	50                   	push   %eax
 584:	ff 75 08             	pushl  0x8(%ebp)
 587:	e8 be fe ff ff       	call   44a <putc>
 58c:	83 c4 10             	add    $0x10,%esp
 58f:	e9 0d 01 00 00       	jmp    6a1 <printf+0x17b>
      }
    } else if(state == '%'){
 594:	83 7d ec 25          	cmpl   $0x25,-0x14(%ebp)
 598:	0f 85 03 01 00 00    	jne    6a1 <printf+0x17b>
      if(c == 'd'){
 59e:	83 7d e4 64          	cmpl   $0x64,-0x1c(%ebp)
 5a2:	75 1e                	jne    5c2 <printf+0x9c>
        printint(fd, *ap, 10, 1);
 5a4:	8b 45 e8             	mov    -0x18(%ebp),%eax
 5a7:	8b 00                	mov    (%eax),%eax
 5a9:	6a 01                	push   $0x1
 5ab:	6a 0a                	push   $0xa
 5ad:	50                   	push   %eax
 5ae:	ff 75 08             	pushl  0x8(%ebp)
 5b1:	e8 bb fe ff ff       	call   471 <printint>
 5b6:	83 c4 10             	add    $0x10,%esp
        ap++;
 5b9:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 5bd:	e9 d8 00 00 00       	jmp    69a <printf+0x174>
      } else if(c == 'x' || c == 'p'){
 5c2:	83 7d e4 78          	cmpl   $0x78,-0x1c(%ebp)
 5c6:	74 06                	je     5ce <printf+0xa8>
 5c8:	83 7d e4 70          	cmpl   $0x70,-0x1c(%ebp)
 5cc:	75 1e                	jne    5ec <printf+0xc6>
        printint(fd, *ap, 16, 0);
 5ce:	8b 45 e8             	mov    -0x18(%ebp),%eax
 5d1:	8b 00                	mov    (%eax),%eax
 5d3:	6a 00                	push   $0x0
 5d5:	6a 10                	push   $0x10
 5d7:	50                   	push   %eax
 5d8:	ff 75 08             	pushl  0x8(%ebp)
 5db:	e8 91 fe ff ff       	call   471 <printint>
 5e0:	83 c4 10             	add    $0x10,%esp
        ap++;
 5e3:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 5e7:	e9 ae 00 00 00       	jmp    69a <printf+0x174>
      } else if(c == 's'){
 5ec:	83 7d e4 73          	cmpl   $0x73,-0x1c(%ebp)
 5f0:	75 43                	jne    635 <printf+0x10f>
        s = (char*)*ap;
 5f2:	8b 45 e8             	mov    -0x18(%ebp),%eax
 5f5:	8b 00                	mov    (%eax),%eax
 5f7:	89 45 f4             	mov    %eax,-0xc(%ebp)
        ap++;
 5fa:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
        if(s == 0)
 5fe:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 602:	75 25                	jne    629 <printf+0x103>
          s = "(null)";
 604:	c7 45 f4 13 09 00 00 	movl   $0x913,-0xc(%ebp)
        while(*s != 0){
 60b:	eb 1c                	jmp    629 <printf+0x103>
          putc(fd, *s);
 60d:	8b 45 f4             	mov    -0xc(%ebp),%eax
 610:	0f b6 00             	movzbl (%eax),%eax
 613:	0f be c0             	movsbl %al,%eax
 616:	83 ec 08             	sub    $0x8,%esp
 619:	50                   	push   %eax
 61a:	ff 75 08             	pushl  0x8(%ebp)
 61d:	e8 28 fe ff ff       	call   44a <putc>
 622:	83 c4 10             	add    $0x10,%esp
          s++;
 625:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
        while(*s != 0){
 629:	8b 45 f4             	mov    -0xc(%ebp),%eax
 62c:	0f b6 00             	movzbl (%eax),%eax
 62f:	84 c0                	test   %al,%al
 631:	75 da                	jne    60d <printf+0xe7>
 633:	eb 65                	jmp    69a <printf+0x174>
        }
      } else if(c == 'c'){
 635:	83 7d e4 63          	cmpl   $0x63,-0x1c(%ebp)
 639:	75 1d                	jne    658 <printf+0x132>
        putc(fd, *ap);
 63b:	8b 45 e8             	mov    -0x18(%ebp),%eax
 63e:	8b 00                	mov    (%eax),%eax
 640:	0f be c0             	movsbl %al,%eax
 643:	83 ec 08             	sub    $0x8,%esp
 646:	50                   	push   %eax
 647:	ff 75 08             	pushl  0x8(%ebp)
 64a:	e8 fb fd ff ff       	call   44a <putc>
 64f:	83 c4 10             	add    $0x10,%esp
        ap++;
 652:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 656:	eb 42                	jmp    69a <printf+0x174>
      } else if(c == '%'){
 658:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 65c:	75 17                	jne    675 <printf+0x14f>
        putc(fd, c);
 65e:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 661:	0f be c0             	movsbl %al,%eax
 664:	83 ec 08             	sub    $0x8,%esp
 667:	50                   	push   %eax
 668:	ff 75 08             	pushl  0x8(%ebp)
 66b:	e8 da fd ff ff       	call   44a <putc>
 670:	83 c4 10             	add    $0x10,%esp
 673:	eb 25                	jmp    69a <printf+0x174>
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 675:	83 ec 08             	sub    $0x8,%esp
 678:	6a 25                	push   $0x25
 67a:	ff 75 08             	pushl  0x8(%ebp)
 67d:	e8 c8 fd ff ff       	call   44a <putc>
 682:	83 c4 10             	add    $0x10,%esp
        putc(fd, c);
 685:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 688:	0f be c0             	movsbl %al,%eax
 68b:	83 ec 08             	sub    $0x8,%esp
 68e:	50                   	push   %eax
 68f:	ff 75 08             	pushl  0x8(%ebp)
 692:	e8 b3 fd ff ff       	call   44a <putc>
 697:	83 c4 10             	add    $0x10,%esp
      }
      state = 0;
 69a:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  for(i = 0; fmt[i]; i++){
 6a1:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
 6a5:	8b 55 0c             	mov    0xc(%ebp),%edx
 6a8:	8b 45 f0             	mov    -0x10(%ebp),%eax
 6ab:	01 d0                	add    %edx,%eax
 6ad:	0f b6 00             	movzbl (%eax),%eax
 6b0:	84 c0                	test   %al,%al
 6b2:	0f 85 94 fe ff ff    	jne    54c <printf+0x26>
    }
  }
}
 6b8:	90                   	nop
 6b9:	90                   	nop
 6ba:	c9                   	leave  
 6bb:	c3                   	ret    

000006bc <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 6bc:	f3 0f 1e fb          	endbr32 
 6c0:	55                   	push   %ebp
 6c1:	89 e5                	mov    %esp,%ebp
 6c3:	83 ec 10             	sub    $0x10,%esp
  Header *bp, *p;

  bp = (Header*)ap - 1;
 6c6:	8b 45 08             	mov    0x8(%ebp),%eax
 6c9:	83 e8 08             	sub    $0x8,%eax
 6cc:	89 45 f8             	mov    %eax,-0x8(%ebp)
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 6cf:	a1 a8 0b 00 00       	mov    0xba8,%eax
 6d4:	89 45 fc             	mov    %eax,-0x4(%ebp)
 6d7:	eb 24                	jmp    6fd <free+0x41>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 6d9:	8b 45 fc             	mov    -0x4(%ebp),%eax
 6dc:	8b 00                	mov    (%eax),%eax
 6de:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 6e1:	72 12                	jb     6f5 <free+0x39>
 6e3:	8b 45 f8             	mov    -0x8(%ebp),%eax
 6e6:	3b 45 fc             	cmp    -0x4(%ebp),%eax
 6e9:	77 24                	ja     70f <free+0x53>
 6eb:	8b 45 fc             	mov    -0x4(%ebp),%eax
 6ee:	8b 00                	mov    (%eax),%eax
 6f0:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 6f3:	72 1a                	jb     70f <free+0x53>
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 6f5:	8b 45 fc             	mov    -0x4(%ebp),%eax
 6f8:	8b 00                	mov    (%eax),%eax
 6fa:	89 45 fc             	mov    %eax,-0x4(%ebp)
 6fd:	8b 45 f8             	mov    -0x8(%ebp),%eax
 700:	3b 45 fc             	cmp    -0x4(%ebp),%eax
 703:	76 d4                	jbe    6d9 <free+0x1d>
 705:	8b 45 fc             	mov    -0x4(%ebp),%eax
 708:	8b 00                	mov    (%eax),%eax
 70a:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 70d:	73 ca                	jae    6d9 <free+0x1d>
      break;
  if(bp + bp->s.size == p->s.ptr){
 70f:	8b 45 f8             	mov    -0x8(%ebp),%eax
 712:	8b 40 04             	mov    0x4(%eax),%eax
 715:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 71c:	8b 45 f8             	mov    -0x8(%ebp),%eax
 71f:	01 c2                	add    %eax,%edx
 721:	8b 45 fc             	mov    -0x4(%ebp),%eax
 724:	8b 00                	mov    (%eax),%eax
 726:	39 c2                	cmp    %eax,%edx
 728:	75 24                	jne    74e <free+0x92>
    bp->s.size += p->s.ptr->s.size;
 72a:	8b 45 f8             	mov    -0x8(%ebp),%eax
 72d:	8b 50 04             	mov    0x4(%eax),%edx
 730:	8b 45 fc             	mov    -0x4(%ebp),%eax
 733:	8b 00                	mov    (%eax),%eax
 735:	8b 40 04             	mov    0x4(%eax),%eax
 738:	01 c2                	add    %eax,%edx
 73a:	8b 45 f8             	mov    -0x8(%ebp),%eax
 73d:	89 50 04             	mov    %edx,0x4(%eax)
    bp->s.ptr = p->s.ptr->s.ptr;
 740:	8b 45 fc             	mov    -0x4(%ebp),%eax
 743:	8b 00                	mov    (%eax),%eax
 745:	8b 10                	mov    (%eax),%edx
 747:	8b 45 f8             	mov    -0x8(%ebp),%eax
 74a:	89 10                	mov    %edx,(%eax)
 74c:	eb 0a                	jmp    758 <free+0x9c>
  } else
    bp->s.ptr = p->s.ptr;
 74e:	8b 45 fc             	mov    -0x4(%ebp),%eax
 751:	8b 10                	mov    (%eax),%edx
 753:	8b 45 f8             	mov    -0x8(%ebp),%eax
 756:	89 10                	mov    %edx,(%eax)
  if(p + p->s.size == bp){
 758:	8b 45 fc             	mov    -0x4(%ebp),%eax
 75b:	8b 40 04             	mov    0x4(%eax),%eax
 75e:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 765:	8b 45 fc             	mov    -0x4(%ebp),%eax
 768:	01 d0                	add    %edx,%eax
 76a:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 76d:	75 20                	jne    78f <free+0xd3>
    p->s.size += bp->s.size;
 76f:	8b 45 fc             	mov    -0x4(%ebp),%eax
 772:	8b 50 04             	mov    0x4(%eax),%edx
 775:	8b 45 f8             	mov    -0x8(%ebp),%eax
 778:	8b 40 04             	mov    0x4(%eax),%eax
 77b:	01 c2                	add    %eax,%edx
 77d:	8b 45 fc             	mov    -0x4(%ebp),%eax
 780:	89 50 04             	mov    %edx,0x4(%eax)
    p->s.ptr = bp->s.ptr;
 783:	8b 45 f8             	mov    -0x8(%ebp),%eax
 786:	8b 10                	mov    (%eax),%edx
 788:	8b 45 fc             	mov    -0x4(%ebp),%eax
 78b:	89 10                	mov    %edx,(%eax)
 78d:	eb 08                	jmp    797 <free+0xdb>
  } else
    p->s.ptr = bp;
 78f:	8b 45 fc             	mov    -0x4(%ebp),%eax
 792:	8b 55 f8             	mov    -0x8(%ebp),%edx
 795:	89 10                	mov    %edx,(%eax)
  freep = p;
 797:	8b 45 fc             	mov    -0x4(%ebp),%eax
 79a:	a3 a8 0b 00 00       	mov    %eax,0xba8
}
 79f:	90                   	nop
 7a0:	c9                   	leave  
 7a1:	c3                   	ret    

000007a2 <morecore>:

static Header*
morecore(uint nu)
{
 7a2:	f3 0f 1e fb          	endbr32 
 7a6:	55                   	push   %ebp
 7a7:	89 e5                	mov    %esp,%ebp
 7a9:	83 ec 18             	sub    $0x18,%esp
  char *p;
  Header *hp;

  if(nu < 4096)
 7ac:	81 7d 08 ff 0f 00 00 	cmpl   $0xfff,0x8(%ebp)
 7b3:	77 07                	ja     7bc <morecore+0x1a>
    nu = 4096;
 7b5:	c7 45 08 00 10 00 00 	movl   $0x1000,0x8(%ebp)
  p = sbrk(nu * sizeof(Header));
 7bc:	8b 45 08             	mov    0x8(%ebp),%eax
 7bf:	c1 e0 03             	shl    $0x3,%eax
 7c2:	83 ec 0c             	sub    $0xc,%esp
 7c5:	50                   	push   %eax
 7c6:	e8 4f fc ff ff       	call   41a <sbrk>
 7cb:	83 c4 10             	add    $0x10,%esp
 7ce:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(p == (char*)-1)
 7d1:	83 7d f4 ff          	cmpl   $0xffffffff,-0xc(%ebp)
 7d5:	75 07                	jne    7de <morecore+0x3c>
    return 0;
 7d7:	b8 00 00 00 00       	mov    $0x0,%eax
 7dc:	eb 26                	jmp    804 <morecore+0x62>
  hp = (Header*)p;
 7de:	8b 45 f4             	mov    -0xc(%ebp),%eax
 7e1:	89 45 f0             	mov    %eax,-0x10(%ebp)
  hp->s.size = nu;
 7e4:	8b 45 f0             	mov    -0x10(%ebp),%eax
 7e7:	8b 55 08             	mov    0x8(%ebp),%edx
 7ea:	89 50 04             	mov    %edx,0x4(%eax)
  free((void*)(hp + 1));
 7ed:	8b 45 f0             	mov    -0x10(%ebp),%eax
 7f0:	83 c0 08             	add    $0x8,%eax
 7f3:	83 ec 0c             	sub    $0xc,%esp
 7f6:	50                   	push   %eax
 7f7:	e8 c0 fe ff ff       	call   6bc <free>
 7fc:	83 c4 10             	add    $0x10,%esp
  return freep;
 7ff:	a1 a8 0b 00 00       	mov    0xba8,%eax
}
 804:	c9                   	leave  
 805:	c3                   	ret    

00000806 <malloc>:

void*
malloc(uint nbytes)
{
 806:	f3 0f 1e fb          	endbr32 
 80a:	55                   	push   %ebp
 80b:	89 e5                	mov    %esp,%ebp
 80d:	83 ec 18             	sub    $0x18,%esp
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 810:	8b 45 08             	mov    0x8(%ebp),%eax
 813:	83 c0 07             	add    $0x7,%eax
 816:	c1 e8 03             	shr    $0x3,%eax
 819:	83 c0 01             	add    $0x1,%eax
 81c:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if((prevp = freep) == 0){
 81f:	a1 a8 0b 00 00       	mov    0xba8,%eax
 824:	89 45 f0             	mov    %eax,-0x10(%ebp)
 827:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 82b:	75 23                	jne    850 <malloc+0x4a>
    base.s.ptr = freep = prevp = &base;
 82d:	c7 45 f0 a0 0b 00 00 	movl   $0xba0,-0x10(%ebp)
 834:	8b 45 f0             	mov    -0x10(%ebp),%eax
 837:	a3 a8 0b 00 00       	mov    %eax,0xba8
 83c:	a1 a8 0b 00 00       	mov    0xba8,%eax
 841:	a3 a0 0b 00 00       	mov    %eax,0xba0
    base.s.size = 0;
 846:	c7 05 a4 0b 00 00 00 	movl   $0x0,0xba4
 84d:	00 00 00 
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 850:	8b 45 f0             	mov    -0x10(%ebp),%eax
 853:	8b 00                	mov    (%eax),%eax
 855:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 858:	8b 45 f4             	mov    -0xc(%ebp),%eax
 85b:	8b 40 04             	mov    0x4(%eax),%eax
 85e:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 861:	77 4d                	ja     8b0 <malloc+0xaa>
      if(p->s.size == nunits)
 863:	8b 45 f4             	mov    -0xc(%ebp),%eax
 866:	8b 40 04             	mov    0x4(%eax),%eax
 869:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 86c:	75 0c                	jne    87a <malloc+0x74>
        prevp->s.ptr = p->s.ptr;
 86e:	8b 45 f4             	mov    -0xc(%ebp),%eax
 871:	8b 10                	mov    (%eax),%edx
 873:	8b 45 f0             	mov    -0x10(%ebp),%eax
 876:	89 10                	mov    %edx,(%eax)
 878:	eb 26                	jmp    8a0 <malloc+0x9a>
      else {
        p->s.size -= nunits;
 87a:	8b 45 f4             	mov    -0xc(%ebp),%eax
 87d:	8b 40 04             	mov    0x4(%eax),%eax
 880:	2b 45 ec             	sub    -0x14(%ebp),%eax
 883:	89 c2                	mov    %eax,%edx
 885:	8b 45 f4             	mov    -0xc(%ebp),%eax
 888:	89 50 04             	mov    %edx,0x4(%eax)
        p += p->s.size;
 88b:	8b 45 f4             	mov    -0xc(%ebp),%eax
 88e:	8b 40 04             	mov    0x4(%eax),%eax
 891:	c1 e0 03             	shl    $0x3,%eax
 894:	01 45 f4             	add    %eax,-0xc(%ebp)
        p->s.size = nunits;
 897:	8b 45 f4             	mov    -0xc(%ebp),%eax
 89a:	8b 55 ec             	mov    -0x14(%ebp),%edx
 89d:	89 50 04             	mov    %edx,0x4(%eax)
      }
      freep = prevp;
 8a0:	8b 45 f0             	mov    -0x10(%ebp),%eax
 8a3:	a3 a8 0b 00 00       	mov    %eax,0xba8
      return (void*)(p + 1);
 8a8:	8b 45 f4             	mov    -0xc(%ebp),%eax
 8ab:	83 c0 08             	add    $0x8,%eax
 8ae:	eb 3b                	jmp    8eb <malloc+0xe5>
    }
    if(p == freep)
 8b0:	a1 a8 0b 00 00       	mov    0xba8,%eax
 8b5:	39 45 f4             	cmp    %eax,-0xc(%ebp)
 8b8:	75 1e                	jne    8d8 <malloc+0xd2>
      if((p = morecore(nunits)) == 0)
 8ba:	83 ec 0c             	sub    $0xc,%esp
 8bd:	ff 75 ec             	pushl  -0x14(%ebp)
 8c0:	e8 dd fe ff ff       	call   7a2 <morecore>
 8c5:	83 c4 10             	add    $0x10,%esp
 8c8:	89 45 f4             	mov    %eax,-0xc(%ebp)
 8cb:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 8cf:	75 07                	jne    8d8 <malloc+0xd2>
        return 0;
 8d1:	b8 00 00 00 00       	mov    $0x0,%eax
 8d6:	eb 13                	jmp    8eb <malloc+0xe5>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 8d8:	8b 45 f4             	mov    -0xc(%ebp),%eax
 8db:	89 45 f0             	mov    %eax,-0x10(%ebp)
 8de:	8b 45 f4             	mov    -0xc(%ebp),%eax
 8e1:	8b 00                	mov    (%eax),%eax
 8e3:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 8e6:	e9 6d ff ff ff       	jmp    858 <malloc+0x52>
  }
}
 8eb:	c9                   	leave  
 8ec:	c3                   	ret    
