
_proj4_test:     file format elf32-i386


Disassembly of section .text:

00000000 <usage>:

#include "types.h"
#include "user.h"

void usage(void)
{
   0:	f3 0f 1e fb          	endbr32 
   4:	55                   	push   %ebp
   5:	89 e5                	mov    %esp,%ebp
   7:	83 ec 08             	sub    $0x8,%esp
    printf(1, "Usage: proj4_test 0|1 \n"
   a:	83 ec 08             	sub    $0x8,%esp
   d:	68 68 0f 00 00       	push   $0xf68
  12:	6a 01                	push   $0x1
  14:	e8 85 0b 00 00       	call   b9e <printf>
  19:	83 c4 10             	add    $0x10,%esp
              "\t0: Default Page Allocator \n"
              "\t1: Lazy Page Allocator \n");
}
  1c:	90                   	nop
  1d:	c9                   	leave  
  1e:	c3                   	ret    

0000001f <main>:
  
int
main(int argc, char *argv[])
{
  1f:	f3 0f 1e fb          	endbr32 
  23:	8d 4c 24 04          	lea    0x4(%esp),%ecx
  27:	83 e4 f0             	and    $0xfffffff0,%esp
  2a:	ff 71 fc             	pushl  -0x4(%ecx)
  2d:	55                   	push   %ebp
  2e:	89 e5                	mov    %esp,%ebp
  30:	51                   	push   %ecx
  31:	83 ec 24             	sub    $0x24,%esp
  34:	89 c8                	mov    %ecx,%eax
    int ret = 0;
  36:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
    int a = 0;
  3d:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
    int size = 0;
  44:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
    char * addr = (void *)0;
  4b:	c7 45 e8 00 00 00 00 	movl   $0x0,-0x18(%ebp)
    char * cur_break = (void *)0;
  52:	c7 45 e4 00 00 00 00 	movl   $0x0,-0x1c(%ebp)
    char * old_break = (void *)0;
  59:	c7 45 e0 00 00 00 00 	movl   $0x0,-0x20(%ebp)

    if (argc < 2)
  60:	83 38 01             	cmpl   $0x1,(%eax)
  63:	7f 0a                	jg     6f <main+0x50>
    {
        usage();
  65:	e8 96 ff ff ff       	call   0 <usage>
        exit();
  6a:	e8 9b 09 00 00       	call   a0a <exit>
    }

    if (argv[1][0] == '0')
  6f:	8b 40 04             	mov    0x4(%eax),%eax
  72:	83 c0 04             	add    $0x4,%eax
  75:	8b 00                	mov    (%eax),%eax
  77:	0f b6 00             	movzbl (%eax),%eax
  7a:	3c 30                	cmp    $0x30,%al
  7c:	75 1b                	jne    99 <main+0x7a>
    {
        a = 0;
  7e:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
        printf(1, "\nUsing the DEFAULT page allocator ...\n");
  85:	83 ec 08             	sub    $0x8,%esp
  88:	68 b8 0f 00 00       	push   $0xfb8
  8d:	6a 01                	push   $0x1
  8f:	e8 0a 0b 00 00       	call   b9e <printf>
  94:	83 c4 10             	add    $0x10,%esp
  97:	eb 19                	jmp    b2 <main+0x93>
    }
    else
    {
        a = 1;
  99:	c7 45 f4 01 00 00 00 	movl   $0x1,-0xc(%ebp)
        printf(1, "\nUsing the LAZY page allocator ...\n");
  a0:	83 ec 08             	sub    $0x8,%esp
  a3:	68 e0 0f 00 00       	push   $0xfe0
  a8:	6a 01                	push   $0x1
  aa:	e8 ef 0a 00 00       	call   b9e <printf>
  af:	83 c4 10             	add    $0x10,%esp
    }  

    ret = set_page_allocator(a);
  b2:	83 ec 0c             	sub    $0xc,%esp
  b5:	ff 75 f4             	pushl  -0xc(%ebp)
  b8:	e8 fd 09 00 00       	call   aba <set_page_allocator>
  bd:	83 c4 10             	add    $0x10,%esp
  c0:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if ( ret == -1)
  c3:	83 7d f0 ff          	cmpl   $0xffffffff,-0x10(%ebp)
  c7:	75 1a                	jne    e3 <main+0xc4>
    {
    	printf(1, "\nImplement the LAZY page allocator before tests: %d\n\n", ret);
  c9:	83 ec 04             	sub    $0x4,%esp
  cc:	ff 75 f0             	pushl  -0x10(%ebp)
  cf:	68 04 10 00 00       	push   $0x1004
  d4:	6a 01                	push   $0x1
  d6:	e8 c3 0a 00 00       	call   b9e <printf>
  db:	83 c4 10             	add    $0x10,%esp
	exit();
  de:	e8 27 09 00 00       	call   a0a <exit>
    }

    //=========================
    size = 10;
  e3:	c7 45 ec 0a 00 00 00 	movl   $0xa,-0x14(%ebp)
    printf(1, "\n=========== TEST 1: sbrk(%d) ===========\n", size);
  ea:	83 ec 04             	sub    $0x4,%esp
  ed:	ff 75 ec             	pushl  -0x14(%ebp)
  f0:	68 3c 10 00 00       	push   $0x103c
  f5:	6a 01                	push   $0x1
  f7:	e8 a2 0a 00 00       	call   b9e <printf>
  fc:	83 c4 10             	add    $0x10,%esp
    cur_break = sbrk(0);
  ff:	83 ec 0c             	sub    $0xc,%esp
 102:	6a 00                	push   $0x0
 104:	e8 89 09 00 00       	call   a92 <sbrk>
 109:	83 c4 10             	add    $0x10,%esp
 10c:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    printf(1, "Before sbrk(%d), break 0x%x ", size, cur_break);
 10f:	ff 75 e4             	pushl  -0x1c(%ebp)
 112:	ff 75 ec             	pushl  -0x14(%ebp)
 115:	68 67 10 00 00       	push   $0x1067
 11a:	6a 01                	push   $0x1
 11c:	e8 7d 0a 00 00       	call   b9e <printf>
 121:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 124:	e8 89 09 00 00       	call   ab2 <print_free_frame_cnt>
    printf(1, "Calling sbrk(%d) ... \n", size);
 129:	83 ec 04             	sub    $0x4,%esp
 12c:	ff 75 ec             	pushl  -0x14(%ebp)
 12f:	68 84 10 00 00       	push   $0x1084
 134:	6a 01                	push   $0x1
 136:	e8 63 0a 00 00       	call   b9e <printf>
 13b:	83 c4 10             	add    $0x10,%esp
    sbrk(size);
 13e:	83 ec 0c             	sub    $0xc,%esp
 141:	ff 75 ec             	pushl  -0x14(%ebp)
 144:	e8 49 09 00 00       	call   a92 <sbrk>
 149:	83 c4 10             	add    $0x10,%esp
    cur_break = sbrk(0);
 14c:	83 ec 0c             	sub    $0xc,%esp
 14f:	6a 00                	push   $0x0
 151:	e8 3c 09 00 00       	call   a92 <sbrk>
 156:	83 c4 10             	add    $0x10,%esp
 159:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    printf(1, "After sbrk(%d), break 0x%x ", size, cur_break);
 15c:	ff 75 e4             	pushl  -0x1c(%ebp)
 15f:	ff 75 ec             	pushl  -0x14(%ebp)
 162:	68 9b 10 00 00       	push   $0x109b
 167:	6a 01                	push   $0x1
 169:	e8 30 0a 00 00       	call   b9e <printf>
 16e:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 171:	e8 3c 09 00 00       	call   ab2 <print_free_frame_cnt>


    printf(1, "\n=========== TEST 2: write valid bytes ===========\n", addr);
 176:	83 ec 04             	sub    $0x4,%esp
 179:	ff 75 e8             	pushl  -0x18(%ebp)
 17c:	68 b8 10 00 00       	push   $0x10b8
 181:	6a 01                	push   $0x1
 183:	e8 16 0a 00 00       	call   b9e <printf>
 188:	83 c4 10             	add    $0x10,%esp
    cur_break = sbrk(0);
 18b:	83 ec 0c             	sub    $0xc,%esp
 18e:	6a 00                	push   $0x0
 190:	e8 fd 08 00 00       	call   a92 <sbrk>
 195:	83 c4 10             	add    $0x10,%esp
 198:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    printf(1, "Before the write, break 0x%x ", cur_break);
 19b:	83 ec 04             	sub    $0x4,%esp
 19e:	ff 75 e4             	pushl  -0x1c(%ebp)
 1a1:	68 ec 10 00 00       	push   $0x10ec
 1a6:	6a 01                	push   $0x1
 1a8:	e8 f1 09 00 00       	call   b9e <printf>
 1ad:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 1b0:	e8 fd 08 00 00       	call   ab2 <print_free_frame_cnt>
    addr = cur_break;
 1b5:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 1b8:	89 45 e8             	mov    %eax,-0x18(%ebp)
    printf(1, "Writing to 0x%x ...\n", addr);
 1bb:	83 ec 04             	sub    $0x4,%esp
 1be:	ff 75 e8             	pushl  -0x18(%ebp)
 1c1:	68 0a 11 00 00       	push   $0x110a
 1c6:	6a 01                	push   $0x1
 1c8:	e8 d1 09 00 00       	call   b9e <printf>
 1cd:	83 c4 10             	add    $0x10,%esp
    *addr = 1;
 1d0:	8b 45 e8             	mov    -0x18(%ebp),%eax
 1d3:	c6 00 01             	movb   $0x1,(%eax)
    printf(1, "After the write, ");
 1d6:	83 ec 08             	sub    $0x8,%esp
 1d9:	68 1f 11 00 00       	push   $0x111f
 1de:	6a 01                	push   $0x1
 1e0:	e8 b9 09 00 00       	call   b9e <printf>
 1e5:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 1e8:	e8 c5 08 00 00       	call   ab2 <print_free_frame_cnt>

    printf(1, "\nBefore the write, ");
 1ed:	83 ec 08             	sub    $0x8,%esp
 1f0:	68 31 11 00 00       	push   $0x1131
 1f5:	6a 01                	push   $0x1
 1f7:	e8 a2 09 00 00       	call   b9e <printf>
 1fc:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 1ff:	e8 ae 08 00 00       	call   ab2 <print_free_frame_cnt>
    addr = cur_break -  1;
 204:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 207:	83 e8 01             	sub    $0x1,%eax
 20a:	89 45 e8             	mov    %eax,-0x18(%ebp)
    printf(1, "Writing to 0x%x ...\n", addr);
 20d:	83 ec 04             	sub    $0x4,%esp
 210:	ff 75 e8             	pushl  -0x18(%ebp)
 213:	68 0a 11 00 00       	push   $0x110a
 218:	6a 01                	push   $0x1
 21a:	e8 7f 09 00 00       	call   b9e <printf>
 21f:	83 c4 10             	add    $0x10,%esp
    *addr = 1;
 222:	8b 45 e8             	mov    -0x18(%ebp),%eax
 225:	c6 00 01             	movb   $0x1,(%eax)
    printf(1, "After the write, ");
 228:	83 ec 08             	sub    $0x8,%esp
 22b:	68 1f 11 00 00       	push   $0x111f
 230:	6a 01                	push   $0x1
 232:	e8 67 09 00 00       	call   b9e <printf>
 237:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 23a:	e8 73 08 00 00       	call   ab2 <print_free_frame_cnt>


    printf(1, "\n=========== TEST 3: sbrk(+) --> sbrk(-) --> write ===========\n", addr);
 23f:	83 ec 04             	sub    $0x4,%esp
 242:	ff 75 e8             	pushl  -0x18(%ebp)
 245:	68 48 11 00 00       	push   $0x1148
 24a:	6a 01                	push   $0x1
 24c:	e8 4d 09 00 00       	call   b9e <printf>
 251:	83 c4 10             	add    $0x10,%esp
    cur_break = sbrk(0);
 254:	83 ec 0c             	sub    $0xc,%esp
 257:	6a 00                	push   $0x0
 259:	e8 34 08 00 00       	call   a92 <sbrk>
 25e:	83 c4 10             	add    $0x10,%esp
 261:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    printf(1, "Before the sbrk(+), break 0x%x ", cur_break);
 264:	83 ec 04             	sub    $0x4,%esp
 267:	ff 75 e4             	pushl  -0x1c(%ebp)
 26a:	68 88 11 00 00       	push   $0x1188
 26f:	6a 01                	push   $0x1
 271:	e8 28 09 00 00       	call   b9e <printf>
 276:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 279:	e8 34 08 00 00       	call   ab2 <print_free_frame_cnt>
    size = 0x10;
 27e:	c7 45 ec 10 00 00 00 	movl   $0x10,-0x14(%ebp)
    printf(1, "Calling sbrk(%d) ...\n", size);
 285:	83 ec 04             	sub    $0x4,%esp
 288:	ff 75 ec             	pushl  -0x14(%ebp)
 28b:	68 a8 11 00 00       	push   $0x11a8
 290:	6a 01                	push   $0x1
 292:	e8 07 09 00 00       	call   b9e <printf>
 297:	83 c4 10             	add    $0x10,%esp
    sbrk(size);
 29a:	83 ec 0c             	sub    $0xc,%esp
 29d:	ff 75 ec             	pushl  -0x14(%ebp)
 2a0:	e8 ed 07 00 00       	call   a92 <sbrk>
 2a5:	83 c4 10             	add    $0x10,%esp
    cur_break = sbrk(0);
 2a8:	83 ec 0c             	sub    $0xc,%esp
 2ab:	6a 00                	push   $0x0
 2ad:	e8 e0 07 00 00       	call   a92 <sbrk>
 2b2:	83 c4 10             	add    $0x10,%esp
 2b5:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    printf(1, "After the sbrk(+), break 0x%x ", cur_break);
 2b8:	83 ec 04             	sub    $0x4,%esp
 2bb:	ff 75 e4             	pushl  -0x1c(%ebp)
 2be:	68 c0 11 00 00       	push   $0x11c0
 2c3:	6a 01                	push   $0x1
 2c5:	e8 d4 08 00 00       	call   b9e <printf>
 2ca:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 2cd:	e8 e0 07 00 00       	call   ab2 <print_free_frame_cnt>

    cur_break = sbrk(0);
 2d2:	83 ec 0c             	sub    $0xc,%esp
 2d5:	6a 00                	push   $0x0
 2d7:	e8 b6 07 00 00       	call   a92 <sbrk>
 2dc:	83 c4 10             	add    $0x10,%esp
 2df:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    printf(1, "\nBefore the sbrk(-), break 0x%x ", cur_break);
 2e2:	83 ec 04             	sub    $0x4,%esp
 2e5:	ff 75 e4             	pushl  -0x1c(%ebp)
 2e8:	68 e0 11 00 00       	push   $0x11e0
 2ed:	6a 01                	push   $0x1
 2ef:	e8 aa 08 00 00       	call   b9e <printf>
 2f4:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 2f7:	e8 b6 07 00 00       	call   ab2 <print_free_frame_cnt>
    size = -1;
 2fc:	c7 45 ec ff ff ff ff 	movl   $0xffffffff,-0x14(%ebp)
    printf(1, "Calling sbrk(%d) ...\n", size);
 303:	83 ec 04             	sub    $0x4,%esp
 306:	ff 75 ec             	pushl  -0x14(%ebp)
 309:	68 a8 11 00 00       	push   $0x11a8
 30e:	6a 01                	push   $0x1
 310:	e8 89 08 00 00       	call   b9e <printf>
 315:	83 c4 10             	add    $0x10,%esp
    sbrk(size);
 318:	83 ec 0c             	sub    $0xc,%esp
 31b:	ff 75 ec             	pushl  -0x14(%ebp)
 31e:	e8 6f 07 00 00       	call   a92 <sbrk>
 323:	83 c4 10             	add    $0x10,%esp
    cur_break = sbrk(0);
 326:	83 ec 0c             	sub    $0xc,%esp
 329:	6a 00                	push   $0x0
 32b:	e8 62 07 00 00       	call   a92 <sbrk>
 330:	83 c4 10             	add    $0x10,%esp
 333:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    printf(1, "After the sbrk(-), break 0x%x ", cur_break);
 336:	83 ec 04             	sub    $0x4,%esp
 339:	ff 75 e4             	pushl  -0x1c(%ebp)
 33c:	68 04 12 00 00       	push   $0x1204
 341:	6a 01                	push   $0x1
 343:	e8 56 08 00 00       	call   b9e <printf>
 348:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 34b:	e8 62 07 00 00       	call   ab2 <print_free_frame_cnt>

    printf(1, "\nBefore the write, ");
 350:	83 ec 08             	sub    $0x8,%esp
 353:	68 31 11 00 00       	push   $0x1131
 358:	6a 01                	push   $0x1
 35a:	e8 3f 08 00 00       	call   b9e <printf>
 35f:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 362:	e8 4b 07 00 00       	call   ab2 <print_free_frame_cnt>
    addr = cur_break;
 367:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 36a:	89 45 e8             	mov    %eax,-0x18(%ebp)
    printf(1, "Writing to 0x%x ...\n", addr);
 36d:	83 ec 04             	sub    $0x4,%esp
 370:	ff 75 e8             	pushl  -0x18(%ebp)
 373:	68 0a 11 00 00       	push   $0x110a
 378:	6a 01                	push   $0x1
 37a:	e8 1f 08 00 00       	call   b9e <printf>
 37f:	83 c4 10             	add    $0x10,%esp
    *addr = 1;
 382:	8b 45 e8             	mov    -0x18(%ebp),%eax
 385:	c6 00 01             	movb   $0x1,(%eax)
    printf(1, "After the write, ");
 388:	83 ec 08             	sub    $0x8,%esp
 38b:	68 1f 11 00 00       	push   $0x111f
 390:	6a 01                	push   $0x1
 392:	e8 07 08 00 00       	call   b9e <printf>
 397:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 39a:	e8 13 07 00 00       	call   ab2 <print_free_frame_cnt>


    printf(1, "\n=========== "
 39f:	83 ec 08             	sub    $0x8,%esp
 3a2:	68 24 12 00 00       	push   $0x1224
 3a7:	6a 01                	push   $0x1
 3a9:	e8 f0 07 00 00       	call   b9e <printf>
 3ae:	83 c4 10             	add    $0x10,%esp
              "write in 1st/2nd pages \n"
              "--> sbrk(-1 page) --> "
              "sbrk(-1 page) --> "
              "sbrk(-1 page) "
              "===========\n");
    cur_break = sbrk(0);
 3b1:	83 ec 0c             	sub    $0xc,%esp
 3b4:	6a 00                	push   $0x0
 3b6:	e8 d7 06 00 00       	call   a92 <sbrk>
 3bb:	83 c4 10             	add    $0x10,%esp
 3be:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    old_break = cur_break;
 3c1:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 3c4:	89 45 e0             	mov    %eax,-0x20(%ebp)
    printf(1, "Before the sbrk(3 pages), break 0x%x ", cur_break);
 3c7:	83 ec 04             	sub    $0x4,%esp
 3ca:	ff 75 e4             	pushl  -0x1c(%ebp)
 3cd:	68 a8 12 00 00       	push   $0x12a8
 3d2:	6a 01                	push   $0x1
 3d4:	e8 c5 07 00 00       	call   b9e <printf>
 3d9:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 3dc:	e8 d1 06 00 00       	call   ab2 <print_free_frame_cnt>
    size = 4096 * 3;
 3e1:	c7 45 ec 00 30 00 00 	movl   $0x3000,-0x14(%ebp)
    printf(1, "Calling sbrk(%d) ...\n", size);
 3e8:	83 ec 04             	sub    $0x4,%esp
 3eb:	ff 75 ec             	pushl  -0x14(%ebp)
 3ee:	68 a8 11 00 00       	push   $0x11a8
 3f3:	6a 01                	push   $0x1
 3f5:	e8 a4 07 00 00       	call   b9e <printf>
 3fa:	83 c4 10             	add    $0x10,%esp
    sbrk(size);
 3fd:	83 ec 0c             	sub    $0xc,%esp
 400:	ff 75 ec             	pushl  -0x14(%ebp)
 403:	e8 8a 06 00 00       	call   a92 <sbrk>
 408:	83 c4 10             	add    $0x10,%esp
    cur_break = sbrk(0);
 40b:	83 ec 0c             	sub    $0xc,%esp
 40e:	6a 00                	push   $0x0
 410:	e8 7d 06 00 00       	call   a92 <sbrk>
 415:	83 c4 10             	add    $0x10,%esp
 418:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    printf(1, "After the sbrk(3 pages), break 0x%x ", cur_break);
 41b:	83 ec 04             	sub    $0x4,%esp
 41e:	ff 75 e4             	pushl  -0x1c(%ebp)
 421:	68 d0 12 00 00       	push   $0x12d0
 426:	6a 01                	push   $0x1
 428:	e8 71 07 00 00       	call   b9e <printf>
 42d:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 430:	e8 7d 06 00 00       	call   ab2 <print_free_frame_cnt>

    printf(1, "\nBefore the write (in 1st page), ");
 435:	83 ec 08             	sub    $0x8,%esp
 438:	68 f8 12 00 00       	push   $0x12f8
 43d:	6a 01                	push   $0x1
 43f:	e8 5a 07 00 00       	call   b9e <printf>
 444:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 447:	e8 66 06 00 00       	call   ab2 <print_free_frame_cnt>
    addr = old_break + 4096;
 44c:	8b 45 e0             	mov    -0x20(%ebp),%eax
 44f:	05 00 10 00 00       	add    $0x1000,%eax
 454:	89 45 e8             	mov    %eax,-0x18(%ebp)
    printf(1, "Writing to 0x%x ...\n", addr);
 457:	83 ec 04             	sub    $0x4,%esp
 45a:	ff 75 e8             	pushl  -0x18(%ebp)
 45d:	68 0a 11 00 00       	push   $0x110a
 462:	6a 01                	push   $0x1
 464:	e8 35 07 00 00       	call   b9e <printf>
 469:	83 c4 10             	add    $0x10,%esp
    *addr = 1;
 46c:	8b 45 e8             	mov    -0x18(%ebp),%eax
 46f:	c6 00 01             	movb   $0x1,(%eax)
    printf(1, "After the write, ");
 472:	83 ec 08             	sub    $0x8,%esp
 475:	68 1f 11 00 00       	push   $0x111f
 47a:	6a 01                	push   $0x1
 47c:	e8 1d 07 00 00       	call   b9e <printf>
 481:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 484:	e8 29 06 00 00       	call   ab2 <print_free_frame_cnt>

    printf(1, "\nBefore the write (in 2nd page), ");
 489:	83 ec 08             	sub    $0x8,%esp
 48c:	68 1c 13 00 00       	push   $0x131c
 491:	6a 01                	push   $0x1
 493:	e8 06 07 00 00       	call   b9e <printf>
 498:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 49b:	e8 12 06 00 00       	call   ab2 <print_free_frame_cnt>
    addr = old_break + 2 * 4096;
 4a0:	8b 45 e0             	mov    -0x20(%ebp),%eax
 4a3:	05 00 20 00 00       	add    $0x2000,%eax
 4a8:	89 45 e8             	mov    %eax,-0x18(%ebp)
    printf(1, "Writing to 0x%x ...\n", addr);
 4ab:	83 ec 04             	sub    $0x4,%esp
 4ae:	ff 75 e8             	pushl  -0x18(%ebp)
 4b1:	68 0a 11 00 00       	push   $0x110a
 4b6:	6a 01                	push   $0x1
 4b8:	e8 e1 06 00 00       	call   b9e <printf>
 4bd:	83 c4 10             	add    $0x10,%esp
    *addr = 1;
 4c0:	8b 45 e8             	mov    -0x18(%ebp),%eax
 4c3:	c6 00 01             	movb   $0x1,(%eax)
    printf(1, "After the write, ");
 4c6:	83 ec 08             	sub    $0x8,%esp
 4c9:	68 1f 11 00 00       	push   $0x111f
 4ce:	6a 01                	push   $0x1
 4d0:	e8 c9 06 00 00       	call   b9e <printf>
 4d5:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 4d8:	e8 d5 05 00 00       	call   ab2 <print_free_frame_cnt>

    cur_break = sbrk(0);
 4dd:	83 ec 0c             	sub    $0xc,%esp
 4e0:	6a 00                	push   $0x0
 4e2:	e8 ab 05 00 00       	call   a92 <sbrk>
 4e7:	83 c4 10             	add    $0x10,%esp
 4ea:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    old_break = cur_break;
 4ed:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 4f0:	89 45 e0             	mov    %eax,-0x20(%ebp)
    printf(1, "\nBefore the sbrk(-1 page), break 0x%x ", cur_break);
 4f3:	83 ec 04             	sub    $0x4,%esp
 4f6:	ff 75 e4             	pushl  -0x1c(%ebp)
 4f9:	68 40 13 00 00       	push   $0x1340
 4fe:	6a 01                	push   $0x1
 500:	e8 99 06 00 00       	call   b9e <printf>
 505:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 508:	e8 a5 05 00 00       	call   ab2 <print_free_frame_cnt>
    size = -4096;
 50d:	c7 45 ec 00 f0 ff ff 	movl   $0xfffff000,-0x14(%ebp)
    printf(1, "Calling sbrk(%d) ...\n", size);
 514:	83 ec 04             	sub    $0x4,%esp
 517:	ff 75 ec             	pushl  -0x14(%ebp)
 51a:	68 a8 11 00 00       	push   $0x11a8
 51f:	6a 01                	push   $0x1
 521:	e8 78 06 00 00       	call   b9e <printf>
 526:	83 c4 10             	add    $0x10,%esp
    sbrk(size);
 529:	83 ec 0c             	sub    $0xc,%esp
 52c:	ff 75 ec             	pushl  -0x14(%ebp)
 52f:	e8 5e 05 00 00       	call   a92 <sbrk>
 534:	83 c4 10             	add    $0x10,%esp
    cur_break = sbrk(0);
 537:	83 ec 0c             	sub    $0xc,%esp
 53a:	6a 00                	push   $0x0
 53c:	e8 51 05 00 00       	call   a92 <sbrk>
 541:	83 c4 10             	add    $0x10,%esp
 544:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    printf(1, "After the sbrk(-1 page), break 0x%x ", cur_break);
 547:	83 ec 04             	sub    $0x4,%esp
 54a:	ff 75 e4             	pushl  -0x1c(%ebp)
 54d:	68 68 13 00 00       	push   $0x1368
 552:	6a 01                	push   $0x1
 554:	e8 45 06 00 00       	call   b9e <printf>
 559:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 55c:	e8 51 05 00 00       	call   ab2 <print_free_frame_cnt>

    cur_break = sbrk(0);
 561:	83 ec 0c             	sub    $0xc,%esp
 564:	6a 00                	push   $0x0
 566:	e8 27 05 00 00       	call   a92 <sbrk>
 56b:	83 c4 10             	add    $0x10,%esp
 56e:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    old_break = cur_break;
 571:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 574:	89 45 e0             	mov    %eax,-0x20(%ebp)
    printf(1, "\nBefore the sbrk(-1 page), break 0x%x ", cur_break);
 577:	83 ec 04             	sub    $0x4,%esp
 57a:	ff 75 e4             	pushl  -0x1c(%ebp)
 57d:	68 40 13 00 00       	push   $0x1340
 582:	6a 01                	push   $0x1
 584:	e8 15 06 00 00       	call   b9e <printf>
 589:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 58c:	e8 21 05 00 00       	call   ab2 <print_free_frame_cnt>
    size = -4096;
 591:	c7 45 ec 00 f0 ff ff 	movl   $0xfffff000,-0x14(%ebp)
    printf(1, "Calling sbrk(%d) ...\n", size);
 598:	83 ec 04             	sub    $0x4,%esp
 59b:	ff 75 ec             	pushl  -0x14(%ebp)
 59e:	68 a8 11 00 00       	push   $0x11a8
 5a3:	6a 01                	push   $0x1
 5a5:	e8 f4 05 00 00       	call   b9e <printf>
 5aa:	83 c4 10             	add    $0x10,%esp
    sbrk(size);
 5ad:	83 ec 0c             	sub    $0xc,%esp
 5b0:	ff 75 ec             	pushl  -0x14(%ebp)
 5b3:	e8 da 04 00 00       	call   a92 <sbrk>
 5b8:	83 c4 10             	add    $0x10,%esp
    cur_break = sbrk(0);
 5bb:	83 ec 0c             	sub    $0xc,%esp
 5be:	6a 00                	push   $0x0
 5c0:	e8 cd 04 00 00       	call   a92 <sbrk>
 5c5:	83 c4 10             	add    $0x10,%esp
 5c8:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    printf(1, "After the sbrk(-1 page), break 0x%x ", cur_break);
 5cb:	83 ec 04             	sub    $0x4,%esp
 5ce:	ff 75 e4             	pushl  -0x1c(%ebp)
 5d1:	68 68 13 00 00       	push   $0x1368
 5d6:	6a 01                	push   $0x1
 5d8:	e8 c1 05 00 00       	call   b9e <printf>
 5dd:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 5e0:	e8 cd 04 00 00       	call   ab2 <print_free_frame_cnt>

    cur_break = sbrk(0);
 5e5:	83 ec 0c             	sub    $0xc,%esp
 5e8:	6a 00                	push   $0x0
 5ea:	e8 a3 04 00 00       	call   a92 <sbrk>
 5ef:	83 c4 10             	add    $0x10,%esp
 5f2:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    old_break = cur_break;
 5f5:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 5f8:	89 45 e0             	mov    %eax,-0x20(%ebp)
    printf(1, "\nBefore the sbrk(-1 page), break 0x%x ", cur_break);
 5fb:	83 ec 04             	sub    $0x4,%esp
 5fe:	ff 75 e4             	pushl  -0x1c(%ebp)
 601:	68 40 13 00 00       	push   $0x1340
 606:	6a 01                	push   $0x1
 608:	e8 91 05 00 00       	call   b9e <printf>
 60d:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 610:	e8 9d 04 00 00       	call   ab2 <print_free_frame_cnt>
    size = -4096;
 615:	c7 45 ec 00 f0 ff ff 	movl   $0xfffff000,-0x14(%ebp)
    printf(1, "Calling sbrk(%d) ...\n", size);
 61c:	83 ec 04             	sub    $0x4,%esp
 61f:	ff 75 ec             	pushl  -0x14(%ebp)
 622:	68 a8 11 00 00       	push   $0x11a8
 627:	6a 01                	push   $0x1
 629:	e8 70 05 00 00       	call   b9e <printf>
 62e:	83 c4 10             	add    $0x10,%esp
    sbrk(size);
 631:	83 ec 0c             	sub    $0xc,%esp
 634:	ff 75 ec             	pushl  -0x14(%ebp)
 637:	e8 56 04 00 00       	call   a92 <sbrk>
 63c:	83 c4 10             	add    $0x10,%esp
    cur_break = sbrk(0);
 63f:	83 ec 0c             	sub    $0xc,%esp
 642:	6a 00                	push   $0x0
 644:	e8 49 04 00 00       	call   a92 <sbrk>
 649:	83 c4 10             	add    $0x10,%esp
 64c:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    printf(1, "After the sbrk(-1 page), break 0x%x ", cur_break);
 64f:	83 ec 04             	sub    $0x4,%esp
 652:	ff 75 e4             	pushl  -0x1c(%ebp)
 655:	68 68 13 00 00       	push   $0x1368
 65a:	6a 01                	push   $0x1
 65c:	e8 3d 05 00 00       	call   b9e <printf>
 661:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 664:	e8 49 04 00 00       	call   ab2 <print_free_frame_cnt>


    printf(1, "\n=========== TEST 5: exceed the heap limit ===========\n", size);
 669:	83 ec 04             	sub    $0x4,%esp
 66c:	ff 75 ec             	pushl  -0x14(%ebp)
 66f:	68 90 13 00 00       	push   $0x1390
 674:	6a 01                	push   $0x1
 676:	e8 23 05 00 00       	call   b9e <printf>
 67b:	83 c4 10             	add    $0x10,%esp
    size = 0x7FFFFFFF;
 67e:	c7 45 ec ff ff ff 7f 	movl   $0x7fffffff,-0x14(%ebp)
    cur_break = sbrk(0);
 685:	83 ec 0c             	sub    $0xc,%esp
 688:	6a 00                	push   $0x0
 68a:	e8 03 04 00 00       	call   a92 <sbrk>
 68f:	83 c4 10             	add    $0x10,%esp
 692:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    printf(1, "Before sbrk(0x%x), break 0x%x ", size, cur_break);
 695:	ff 75 e4             	pushl  -0x1c(%ebp)
 698:	ff 75 ec             	pushl  -0x14(%ebp)
 69b:	68 c8 13 00 00       	push   $0x13c8
 6a0:	6a 01                	push   $0x1
 6a2:	e8 f7 04 00 00       	call   b9e <printf>
 6a7:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 6aa:	e8 03 04 00 00       	call   ab2 <print_free_frame_cnt>
    printf(1, "Calling sbrk(0x%x) ... \n", size);
 6af:	83 ec 04             	sub    $0x4,%esp
 6b2:	ff 75 ec             	pushl  -0x14(%ebp)
 6b5:	68 e7 13 00 00       	push   $0x13e7
 6ba:	6a 01                	push   $0x1
 6bc:	e8 dd 04 00 00       	call   b9e <printf>
 6c1:	83 c4 10             	add    $0x10,%esp
    sbrk(size);
 6c4:	83 ec 0c             	sub    $0xc,%esp
 6c7:	ff 75 ec             	pushl  -0x14(%ebp)
 6ca:	e8 c3 03 00 00       	call   a92 <sbrk>
 6cf:	83 c4 10             	add    $0x10,%esp
    cur_break = sbrk(0);
 6d2:	83 ec 0c             	sub    $0xc,%esp
 6d5:	6a 00                	push   $0x0
 6d7:	e8 b6 03 00 00       	call   a92 <sbrk>
 6dc:	83 c4 10             	add    $0x10,%esp
 6df:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    printf(1, "After sbrk(0x%x), break 0x%x ", size, cur_break);
 6e2:	ff 75 e4             	pushl  -0x1c(%ebp)
 6e5:	ff 75 ec             	pushl  -0x14(%ebp)
 6e8:	68 00 14 00 00       	push   $0x1400
 6ed:	6a 01                	push   $0x1
 6ef:	e8 aa 04 00 00       	call   b9e <printf>
 6f4:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 6f7:	e8 b6 03 00 00       	call   ab2 <print_free_frame_cnt>

    
    printf(1, "\n=========== TEST 6: directly write to an unallocated page ===========\n", addr);
 6fc:	83 ec 04             	sub    $0x4,%esp
 6ff:	ff 75 e8             	pushl  -0x18(%ebp)
 702:	68 20 14 00 00       	push   $0x1420
 707:	6a 01                	push   $0x1
 709:	e8 90 04 00 00       	call   b9e <printf>
 70e:	83 c4 10             	add    $0x10,%esp
    cur_break = sbrk(0);
 711:	83 ec 0c             	sub    $0xc,%esp
 714:	6a 00                	push   $0x0
 716:	e8 77 03 00 00       	call   a92 <sbrk>
 71b:	83 c4 10             	add    $0x10,%esp
 71e:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    printf(1, "Before the write, break 0x%x ", cur_break);
 721:	83 ec 04             	sub    $0x4,%esp
 724:	ff 75 e4             	pushl  -0x1c(%ebp)
 727:	68 ec 10 00 00       	push   $0x10ec
 72c:	6a 01                	push   $0x1
 72e:	e8 6b 04 00 00       	call   b9e <printf>
 733:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt();
 736:	e8 77 03 00 00       	call   ab2 <print_free_frame_cnt>
    addr = cur_break + 4096;
 73b:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 73e:	05 00 10 00 00       	add    $0x1000,%eax
 743:	89 45 e8             	mov    %eax,-0x18(%ebp)
    printf(1, "Writing to 0x%x ...\n", addr);
 746:	83 ec 04             	sub    $0x4,%esp
 749:	ff 75 e8             	pushl  -0x18(%ebp)
 74c:	68 0a 11 00 00       	push   $0x110a
 751:	6a 01                	push   $0x1
 753:	e8 46 04 00 00       	call   b9e <printf>
 758:	83 c4 10             	add    $0x10,%esp
    *addr = 1;
 75b:	8b 45 e8             	mov    -0x18(%ebp),%eax
 75e:	c6 00 01             	movb   $0x1,(%eax)
    printf(1, "After the write, "); // shouldn't reach here
 761:	83 ec 08             	sub    $0x8,%esp
 764:	68 1f 11 00 00       	push   $0x111f
 769:	6a 01                	push   $0x1
 76b:	e8 2e 04 00 00       	call   b9e <printf>
 770:	83 c4 10             	add    $0x10,%esp
    print_free_frame_cnt(); // shouldn't reach here
 773:	e8 3a 03 00 00       	call   ab2 <print_free_frame_cnt>

    printf(1, "\n");
 778:	83 ec 08             	sub    $0x8,%esp
 77b:	68 68 14 00 00       	push   $0x1468
 780:	6a 01                	push   $0x1
 782:	e8 17 04 00 00       	call   b9e <printf>
 787:	83 c4 10             	add    $0x10,%esp
    //=========================
    
    exit();
 78a:	e8 7b 02 00 00       	call   a0a <exit>

0000078f <stosb>:
               "cc");
}

static inline void
stosb(void *addr, int data, int cnt)
{
 78f:	55                   	push   %ebp
 790:	89 e5                	mov    %esp,%ebp
 792:	57                   	push   %edi
 793:	53                   	push   %ebx
  asm volatile("cld; rep stosb" :
 794:	8b 4d 08             	mov    0x8(%ebp),%ecx
 797:	8b 55 10             	mov    0x10(%ebp),%edx
 79a:	8b 45 0c             	mov    0xc(%ebp),%eax
 79d:	89 cb                	mov    %ecx,%ebx
 79f:	89 df                	mov    %ebx,%edi
 7a1:	89 d1                	mov    %edx,%ecx
 7a3:	fc                   	cld    
 7a4:	f3 aa                	rep stos %al,%es:(%edi)
 7a6:	89 ca                	mov    %ecx,%edx
 7a8:	89 fb                	mov    %edi,%ebx
 7aa:	89 5d 08             	mov    %ebx,0x8(%ebp)
 7ad:	89 55 10             	mov    %edx,0x10(%ebp)
               "=D" (addr), "=c" (cnt) :
               "0" (addr), "1" (cnt), "a" (data) :
               "memory", "cc");
}
 7b0:	90                   	nop
 7b1:	5b                   	pop    %ebx
 7b2:	5f                   	pop    %edi
 7b3:	5d                   	pop    %ebp
 7b4:	c3                   	ret    

000007b5 <strcpy>:
#include "user.h"
#include "x86.h"

char*
strcpy(char *s, char *t)
{
 7b5:	f3 0f 1e fb          	endbr32 
 7b9:	55                   	push   %ebp
 7ba:	89 e5                	mov    %esp,%ebp
 7bc:	83 ec 10             	sub    $0x10,%esp
  char *os;

  os = s;
 7bf:	8b 45 08             	mov    0x8(%ebp),%eax
 7c2:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while((*s++ = *t++) != 0)
 7c5:	90                   	nop
 7c6:	8b 55 0c             	mov    0xc(%ebp),%edx
 7c9:	8d 42 01             	lea    0x1(%edx),%eax
 7cc:	89 45 0c             	mov    %eax,0xc(%ebp)
 7cf:	8b 45 08             	mov    0x8(%ebp),%eax
 7d2:	8d 48 01             	lea    0x1(%eax),%ecx
 7d5:	89 4d 08             	mov    %ecx,0x8(%ebp)
 7d8:	0f b6 12             	movzbl (%edx),%edx
 7db:	88 10                	mov    %dl,(%eax)
 7dd:	0f b6 00             	movzbl (%eax),%eax
 7e0:	84 c0                	test   %al,%al
 7e2:	75 e2                	jne    7c6 <strcpy+0x11>
    ;
  return os;
 7e4:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 7e7:	c9                   	leave  
 7e8:	c3                   	ret    

000007e9 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 7e9:	f3 0f 1e fb          	endbr32 
 7ed:	55                   	push   %ebp
 7ee:	89 e5                	mov    %esp,%ebp
  while(*p && *p == *q)
 7f0:	eb 08                	jmp    7fa <strcmp+0x11>
    p++, q++;
 7f2:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 7f6:	83 45 0c 01          	addl   $0x1,0xc(%ebp)
  while(*p && *p == *q)
 7fa:	8b 45 08             	mov    0x8(%ebp),%eax
 7fd:	0f b6 00             	movzbl (%eax),%eax
 800:	84 c0                	test   %al,%al
 802:	74 10                	je     814 <strcmp+0x2b>
 804:	8b 45 08             	mov    0x8(%ebp),%eax
 807:	0f b6 10             	movzbl (%eax),%edx
 80a:	8b 45 0c             	mov    0xc(%ebp),%eax
 80d:	0f b6 00             	movzbl (%eax),%eax
 810:	38 c2                	cmp    %al,%dl
 812:	74 de                	je     7f2 <strcmp+0x9>
  return (uchar)*p - (uchar)*q;
 814:	8b 45 08             	mov    0x8(%ebp),%eax
 817:	0f b6 00             	movzbl (%eax),%eax
 81a:	0f b6 d0             	movzbl %al,%edx
 81d:	8b 45 0c             	mov    0xc(%ebp),%eax
 820:	0f b6 00             	movzbl (%eax),%eax
 823:	0f b6 c0             	movzbl %al,%eax
 826:	29 c2                	sub    %eax,%edx
 828:	89 d0                	mov    %edx,%eax
}
 82a:	5d                   	pop    %ebp
 82b:	c3                   	ret    

0000082c <strlen>:

uint
strlen(char *s)
{
 82c:	f3 0f 1e fb          	endbr32 
 830:	55                   	push   %ebp
 831:	89 e5                	mov    %esp,%ebp
 833:	83 ec 10             	sub    $0x10,%esp
  int n;

  for(n = 0; s[n]; n++)
 836:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
 83d:	eb 04                	jmp    843 <strlen+0x17>
 83f:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
 843:	8b 55 fc             	mov    -0x4(%ebp),%edx
 846:	8b 45 08             	mov    0x8(%ebp),%eax
 849:	01 d0                	add    %edx,%eax
 84b:	0f b6 00             	movzbl (%eax),%eax
 84e:	84 c0                	test   %al,%al
 850:	75 ed                	jne    83f <strlen+0x13>
    ;
  return n;
 852:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 855:	c9                   	leave  
 856:	c3                   	ret    

00000857 <memset>:

void*
memset(void *dst, int c, uint n)
{
 857:	f3 0f 1e fb          	endbr32 
 85b:	55                   	push   %ebp
 85c:	89 e5                	mov    %esp,%ebp
  stosb(dst, c, n);
 85e:	8b 45 10             	mov    0x10(%ebp),%eax
 861:	50                   	push   %eax
 862:	ff 75 0c             	pushl  0xc(%ebp)
 865:	ff 75 08             	pushl  0x8(%ebp)
 868:	e8 22 ff ff ff       	call   78f <stosb>
 86d:	83 c4 0c             	add    $0xc,%esp
  return dst;
 870:	8b 45 08             	mov    0x8(%ebp),%eax
}
 873:	c9                   	leave  
 874:	c3                   	ret    

00000875 <strchr>:

char*
strchr(const char *s, char c)
{
 875:	f3 0f 1e fb          	endbr32 
 879:	55                   	push   %ebp
 87a:	89 e5                	mov    %esp,%ebp
 87c:	83 ec 04             	sub    $0x4,%esp
 87f:	8b 45 0c             	mov    0xc(%ebp),%eax
 882:	88 45 fc             	mov    %al,-0x4(%ebp)
  for(; *s; s++)
 885:	eb 14                	jmp    89b <strchr+0x26>
    if(*s == c)
 887:	8b 45 08             	mov    0x8(%ebp),%eax
 88a:	0f b6 00             	movzbl (%eax),%eax
 88d:	38 45 fc             	cmp    %al,-0x4(%ebp)
 890:	75 05                	jne    897 <strchr+0x22>
      return (char*)s;
 892:	8b 45 08             	mov    0x8(%ebp),%eax
 895:	eb 13                	jmp    8aa <strchr+0x35>
  for(; *s; s++)
 897:	83 45 08 01          	addl   $0x1,0x8(%ebp)
 89b:	8b 45 08             	mov    0x8(%ebp),%eax
 89e:	0f b6 00             	movzbl (%eax),%eax
 8a1:	84 c0                	test   %al,%al
 8a3:	75 e2                	jne    887 <strchr+0x12>
  return 0;
 8a5:	b8 00 00 00 00       	mov    $0x0,%eax
}
 8aa:	c9                   	leave  
 8ab:	c3                   	ret    

000008ac <gets>:

char*
gets(char *buf, int max)
{
 8ac:	f3 0f 1e fb          	endbr32 
 8b0:	55                   	push   %ebp
 8b1:	89 e5                	mov    %esp,%ebp
 8b3:	83 ec 18             	sub    $0x18,%esp
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 8b6:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
 8bd:	eb 42                	jmp    901 <gets+0x55>
    cc = read(0, &c, 1);
 8bf:	83 ec 04             	sub    $0x4,%esp
 8c2:	6a 01                	push   $0x1
 8c4:	8d 45 ef             	lea    -0x11(%ebp),%eax
 8c7:	50                   	push   %eax
 8c8:	6a 00                	push   $0x0
 8ca:	e8 53 01 00 00       	call   a22 <read>
 8cf:	83 c4 10             	add    $0x10,%esp
 8d2:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(cc < 1)
 8d5:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 8d9:	7e 33                	jle    90e <gets+0x62>
      break;
    buf[i++] = c;
 8db:	8b 45 f4             	mov    -0xc(%ebp),%eax
 8de:	8d 50 01             	lea    0x1(%eax),%edx
 8e1:	89 55 f4             	mov    %edx,-0xc(%ebp)
 8e4:	89 c2                	mov    %eax,%edx
 8e6:	8b 45 08             	mov    0x8(%ebp),%eax
 8e9:	01 c2                	add    %eax,%edx
 8eb:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 8ef:	88 02                	mov    %al,(%edx)
    if(c == '\n' || c == '\r')
 8f1:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 8f5:	3c 0a                	cmp    $0xa,%al
 8f7:	74 16                	je     90f <gets+0x63>
 8f9:	0f b6 45 ef          	movzbl -0x11(%ebp),%eax
 8fd:	3c 0d                	cmp    $0xd,%al
 8ff:	74 0e                	je     90f <gets+0x63>
  for(i=0; i+1 < max; ){
 901:	8b 45 f4             	mov    -0xc(%ebp),%eax
 904:	83 c0 01             	add    $0x1,%eax
 907:	39 45 0c             	cmp    %eax,0xc(%ebp)
 90a:	7f b3                	jg     8bf <gets+0x13>
 90c:	eb 01                	jmp    90f <gets+0x63>
      break;
 90e:	90                   	nop
      break;
  }
  buf[i] = '\0';
 90f:	8b 55 f4             	mov    -0xc(%ebp),%edx
 912:	8b 45 08             	mov    0x8(%ebp),%eax
 915:	01 d0                	add    %edx,%eax
 917:	c6 00 00             	movb   $0x0,(%eax)
  return buf;
 91a:	8b 45 08             	mov    0x8(%ebp),%eax
}
 91d:	c9                   	leave  
 91e:	c3                   	ret    

0000091f <stat>:

int
stat(char *n, struct stat *st)
{
 91f:	f3 0f 1e fb          	endbr32 
 923:	55                   	push   %ebp
 924:	89 e5                	mov    %esp,%ebp
 926:	83 ec 18             	sub    $0x18,%esp
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 929:	83 ec 08             	sub    $0x8,%esp
 92c:	6a 00                	push   $0x0
 92e:	ff 75 08             	pushl  0x8(%ebp)
 931:	e8 14 01 00 00       	call   a4a <open>
 936:	83 c4 10             	add    $0x10,%esp
 939:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(fd < 0)
 93c:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 940:	79 07                	jns    949 <stat+0x2a>
    return -1;
 942:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
 947:	eb 25                	jmp    96e <stat+0x4f>
  r = fstat(fd, st);
 949:	83 ec 08             	sub    $0x8,%esp
 94c:	ff 75 0c             	pushl  0xc(%ebp)
 94f:	ff 75 f4             	pushl  -0xc(%ebp)
 952:	e8 0b 01 00 00       	call   a62 <fstat>
 957:	83 c4 10             	add    $0x10,%esp
 95a:	89 45 f0             	mov    %eax,-0x10(%ebp)
  close(fd);
 95d:	83 ec 0c             	sub    $0xc,%esp
 960:	ff 75 f4             	pushl  -0xc(%ebp)
 963:	e8 ca 00 00 00       	call   a32 <close>
 968:	83 c4 10             	add    $0x10,%esp
  return r;
 96b:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
 96e:	c9                   	leave  
 96f:	c3                   	ret    

00000970 <atoi>:

int
atoi(const char *s)
{
 970:	f3 0f 1e fb          	endbr32 
 974:	55                   	push   %ebp
 975:	89 e5                	mov    %esp,%ebp
 977:	83 ec 10             	sub    $0x10,%esp
  int n;

  n = 0;
 97a:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 981:	eb 25                	jmp    9a8 <atoi+0x38>
    n = n*10 + *s++ - '0';
 983:	8b 55 fc             	mov    -0x4(%ebp),%edx
 986:	89 d0                	mov    %edx,%eax
 988:	c1 e0 02             	shl    $0x2,%eax
 98b:	01 d0                	add    %edx,%eax
 98d:	01 c0                	add    %eax,%eax
 98f:	89 c1                	mov    %eax,%ecx
 991:	8b 45 08             	mov    0x8(%ebp),%eax
 994:	8d 50 01             	lea    0x1(%eax),%edx
 997:	89 55 08             	mov    %edx,0x8(%ebp)
 99a:	0f b6 00             	movzbl (%eax),%eax
 99d:	0f be c0             	movsbl %al,%eax
 9a0:	01 c8                	add    %ecx,%eax
 9a2:	83 e8 30             	sub    $0x30,%eax
 9a5:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while('0' <= *s && *s <= '9')
 9a8:	8b 45 08             	mov    0x8(%ebp),%eax
 9ab:	0f b6 00             	movzbl (%eax),%eax
 9ae:	3c 2f                	cmp    $0x2f,%al
 9b0:	7e 0a                	jle    9bc <atoi+0x4c>
 9b2:	8b 45 08             	mov    0x8(%ebp),%eax
 9b5:	0f b6 00             	movzbl (%eax),%eax
 9b8:	3c 39                	cmp    $0x39,%al
 9ba:	7e c7                	jle    983 <atoi+0x13>
  return n;
 9bc:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
 9bf:	c9                   	leave  
 9c0:	c3                   	ret    

000009c1 <memmove>:

void*
memmove(void *vdst, void *vsrc, int n)
{
 9c1:	f3 0f 1e fb          	endbr32 
 9c5:	55                   	push   %ebp
 9c6:	89 e5                	mov    %esp,%ebp
 9c8:	83 ec 10             	sub    $0x10,%esp
  char *dst, *src;
  
  dst = vdst;
 9cb:	8b 45 08             	mov    0x8(%ebp),%eax
 9ce:	89 45 fc             	mov    %eax,-0x4(%ebp)
  src = vsrc;
 9d1:	8b 45 0c             	mov    0xc(%ebp),%eax
 9d4:	89 45 f8             	mov    %eax,-0x8(%ebp)
  while(n-- > 0)
 9d7:	eb 17                	jmp    9f0 <memmove+0x2f>
    *dst++ = *src++;
 9d9:	8b 55 f8             	mov    -0x8(%ebp),%edx
 9dc:	8d 42 01             	lea    0x1(%edx),%eax
 9df:	89 45 f8             	mov    %eax,-0x8(%ebp)
 9e2:	8b 45 fc             	mov    -0x4(%ebp),%eax
 9e5:	8d 48 01             	lea    0x1(%eax),%ecx
 9e8:	89 4d fc             	mov    %ecx,-0x4(%ebp)
 9eb:	0f b6 12             	movzbl (%edx),%edx
 9ee:	88 10                	mov    %dl,(%eax)
  while(n-- > 0)
 9f0:	8b 45 10             	mov    0x10(%ebp),%eax
 9f3:	8d 50 ff             	lea    -0x1(%eax),%edx
 9f6:	89 55 10             	mov    %edx,0x10(%ebp)
 9f9:	85 c0                	test   %eax,%eax
 9fb:	7f dc                	jg     9d9 <memmove+0x18>
  return vdst;
 9fd:	8b 45 08             	mov    0x8(%ebp),%eax
}
 a00:	c9                   	leave  
 a01:	c3                   	ret    

00000a02 <fork>:
  name: \
    movl $SYS_ ## name, %eax; \
    int $T_SYSCALL; \
    ret

SYSCALL(fork)
 a02:	b8 01 00 00 00       	mov    $0x1,%eax
 a07:	cd 40                	int    $0x40
 a09:	c3                   	ret    

00000a0a <exit>:
SYSCALL(exit)
 a0a:	b8 02 00 00 00       	mov    $0x2,%eax
 a0f:	cd 40                	int    $0x40
 a11:	c3                   	ret    

00000a12 <wait>:
SYSCALL(wait)
 a12:	b8 03 00 00 00       	mov    $0x3,%eax
 a17:	cd 40                	int    $0x40
 a19:	c3                   	ret    

00000a1a <pipe>:
SYSCALL(pipe)
 a1a:	b8 04 00 00 00       	mov    $0x4,%eax
 a1f:	cd 40                	int    $0x40
 a21:	c3                   	ret    

00000a22 <read>:
SYSCALL(read)
 a22:	b8 05 00 00 00       	mov    $0x5,%eax
 a27:	cd 40                	int    $0x40
 a29:	c3                   	ret    

00000a2a <write>:
SYSCALL(write)
 a2a:	b8 10 00 00 00       	mov    $0x10,%eax
 a2f:	cd 40                	int    $0x40
 a31:	c3                   	ret    

00000a32 <close>:
SYSCALL(close)
 a32:	b8 15 00 00 00       	mov    $0x15,%eax
 a37:	cd 40                	int    $0x40
 a39:	c3                   	ret    

00000a3a <kill>:
SYSCALL(kill)
 a3a:	b8 06 00 00 00       	mov    $0x6,%eax
 a3f:	cd 40                	int    $0x40
 a41:	c3                   	ret    

00000a42 <exec>:
SYSCALL(exec)
 a42:	b8 07 00 00 00       	mov    $0x7,%eax
 a47:	cd 40                	int    $0x40
 a49:	c3                   	ret    

00000a4a <open>:
SYSCALL(open)
 a4a:	b8 0f 00 00 00       	mov    $0xf,%eax
 a4f:	cd 40                	int    $0x40
 a51:	c3                   	ret    

00000a52 <mknod>:
SYSCALL(mknod)
 a52:	b8 11 00 00 00       	mov    $0x11,%eax
 a57:	cd 40                	int    $0x40
 a59:	c3                   	ret    

00000a5a <unlink>:
SYSCALL(unlink)
 a5a:	b8 12 00 00 00       	mov    $0x12,%eax
 a5f:	cd 40                	int    $0x40
 a61:	c3                   	ret    

00000a62 <fstat>:
SYSCALL(fstat)
 a62:	b8 08 00 00 00       	mov    $0x8,%eax
 a67:	cd 40                	int    $0x40
 a69:	c3                   	ret    

00000a6a <link>:
SYSCALL(link)
 a6a:	b8 13 00 00 00       	mov    $0x13,%eax
 a6f:	cd 40                	int    $0x40
 a71:	c3                   	ret    

00000a72 <mkdir>:
SYSCALL(mkdir)
 a72:	b8 14 00 00 00       	mov    $0x14,%eax
 a77:	cd 40                	int    $0x40
 a79:	c3                   	ret    

00000a7a <chdir>:
SYSCALL(chdir)
 a7a:	b8 09 00 00 00       	mov    $0x9,%eax
 a7f:	cd 40                	int    $0x40
 a81:	c3                   	ret    

00000a82 <dup>:
SYSCALL(dup)
 a82:	b8 0a 00 00 00       	mov    $0xa,%eax
 a87:	cd 40                	int    $0x40
 a89:	c3                   	ret    

00000a8a <getpid>:
SYSCALL(getpid)
 a8a:	b8 0b 00 00 00       	mov    $0xb,%eax
 a8f:	cd 40                	int    $0x40
 a91:	c3                   	ret    

00000a92 <sbrk>:
SYSCALL(sbrk)
 a92:	b8 0c 00 00 00       	mov    $0xc,%eax
 a97:	cd 40                	int    $0x40
 a99:	c3                   	ret    

00000a9a <sleep>:
SYSCALL(sleep)
 a9a:	b8 0d 00 00 00       	mov    $0xd,%eax
 a9f:	cd 40                	int    $0x40
 aa1:	c3                   	ret    

00000aa2 <uptime>:
SYSCALL(uptime)
 aa2:	b8 0e 00 00 00       	mov    $0xe,%eax
 aa7:	cd 40                	int    $0x40
 aa9:	c3                   	ret    

00000aaa <shutdown>:
// CPS3250
SYSCALL(shutdown)
 aaa:	b8 16 00 00 00       	mov    $0x16,%eax
 aaf:	cd 40                	int    $0x40
 ab1:	c3                   	ret    

00000ab2 <print_free_frame_cnt>:
SYSCALL(print_free_frame_cnt)
 ab2:	b8 17 00 00 00       	mov    $0x17,%eax
 ab7:	cd 40                	int    $0x40
 ab9:	c3                   	ret    

00000aba <set_page_allocator>:
 aba:	b8 18 00 00 00       	mov    $0x18,%eax
 abf:	cd 40                	int    $0x40
 ac1:	c3                   	ret    

00000ac2 <putc>:
#include "stat.h"
#include "user.h"

static void
putc(int fd, char c)
{
 ac2:	f3 0f 1e fb          	endbr32 
 ac6:	55                   	push   %ebp
 ac7:	89 e5                	mov    %esp,%ebp
 ac9:	83 ec 18             	sub    $0x18,%esp
 acc:	8b 45 0c             	mov    0xc(%ebp),%eax
 acf:	88 45 f4             	mov    %al,-0xc(%ebp)
  write(fd, &c, 1);
 ad2:	83 ec 04             	sub    $0x4,%esp
 ad5:	6a 01                	push   $0x1
 ad7:	8d 45 f4             	lea    -0xc(%ebp),%eax
 ada:	50                   	push   %eax
 adb:	ff 75 08             	pushl  0x8(%ebp)
 ade:	e8 47 ff ff ff       	call   a2a <write>
 ae3:	83 c4 10             	add    $0x10,%esp
}
 ae6:	90                   	nop
 ae7:	c9                   	leave  
 ae8:	c3                   	ret    

00000ae9 <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 ae9:	f3 0f 1e fb          	endbr32 
 aed:	55                   	push   %ebp
 aee:	89 e5                	mov    %esp,%ebp
 af0:	83 ec 28             	sub    $0x28,%esp
  static char digits[] = "0123456789ABCDEF";
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
 af3:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  if(sgn && xx < 0){
 afa:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
 afe:	74 17                	je     b17 <printint+0x2e>
 b00:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
 b04:	79 11                	jns    b17 <printint+0x2e>
    neg = 1;
 b06:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
    x = -xx;
 b0d:	8b 45 0c             	mov    0xc(%ebp),%eax
 b10:	f7 d8                	neg    %eax
 b12:	89 45 ec             	mov    %eax,-0x14(%ebp)
 b15:	eb 06                	jmp    b1d <printint+0x34>
  } else {
    x = xx;
 b17:	8b 45 0c             	mov    0xc(%ebp),%eax
 b1a:	89 45 ec             	mov    %eax,-0x14(%ebp)
  }

  i = 0;
 b1d:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  do{
    buf[i++] = digits[x % base];
 b24:	8b 4d 10             	mov    0x10(%ebp),%ecx
 b27:	8b 45 ec             	mov    -0x14(%ebp),%eax
 b2a:	ba 00 00 00 00       	mov    $0x0,%edx
 b2f:	f7 f1                	div    %ecx
 b31:	89 d1                	mov    %edx,%ecx
 b33:	8b 45 f4             	mov    -0xc(%ebp),%eax
 b36:	8d 50 01             	lea    0x1(%eax),%edx
 b39:	89 55 f4             	mov    %edx,-0xc(%ebp)
 b3c:	0f b6 91 d8 16 00 00 	movzbl 0x16d8(%ecx),%edx
 b43:	88 54 05 dc          	mov    %dl,-0x24(%ebp,%eax,1)
  }while((x /= base) != 0);
 b47:	8b 4d 10             	mov    0x10(%ebp),%ecx
 b4a:	8b 45 ec             	mov    -0x14(%ebp),%eax
 b4d:	ba 00 00 00 00       	mov    $0x0,%edx
 b52:	f7 f1                	div    %ecx
 b54:	89 45 ec             	mov    %eax,-0x14(%ebp)
 b57:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 b5b:	75 c7                	jne    b24 <printint+0x3b>
  if(neg)
 b5d:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 b61:	74 2d                	je     b90 <printint+0xa7>
    buf[i++] = '-';
 b63:	8b 45 f4             	mov    -0xc(%ebp),%eax
 b66:	8d 50 01             	lea    0x1(%eax),%edx
 b69:	89 55 f4             	mov    %edx,-0xc(%ebp)
 b6c:	c6 44 05 dc 2d       	movb   $0x2d,-0x24(%ebp,%eax,1)

  while(--i >= 0)
 b71:	eb 1d                	jmp    b90 <printint+0xa7>
    putc(fd, buf[i]);
 b73:	8d 55 dc             	lea    -0x24(%ebp),%edx
 b76:	8b 45 f4             	mov    -0xc(%ebp),%eax
 b79:	01 d0                	add    %edx,%eax
 b7b:	0f b6 00             	movzbl (%eax),%eax
 b7e:	0f be c0             	movsbl %al,%eax
 b81:	83 ec 08             	sub    $0x8,%esp
 b84:	50                   	push   %eax
 b85:	ff 75 08             	pushl  0x8(%ebp)
 b88:	e8 35 ff ff ff       	call   ac2 <putc>
 b8d:	83 c4 10             	add    $0x10,%esp
  while(--i >= 0)
 b90:	83 6d f4 01          	subl   $0x1,-0xc(%ebp)
 b94:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 b98:	79 d9                	jns    b73 <printint+0x8a>
}
 b9a:	90                   	nop
 b9b:	90                   	nop
 b9c:	c9                   	leave  
 b9d:	c3                   	ret    

00000b9e <printf>:

// Print to the given fd. Only understands %d, %x, %p, %s.
void
printf(int fd, char *fmt, ...)
{
 b9e:	f3 0f 1e fb          	endbr32 
 ba2:	55                   	push   %ebp
 ba3:	89 e5                	mov    %esp,%ebp
 ba5:	83 ec 28             	sub    $0x28,%esp
  char *s;
  int c, i, state;
  uint *ap;

  state = 0;
 ba8:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  ap = (uint*)(void*)&fmt + 1;
 baf:	8d 45 0c             	lea    0xc(%ebp),%eax
 bb2:	83 c0 04             	add    $0x4,%eax
 bb5:	89 45 e8             	mov    %eax,-0x18(%ebp)
  for(i = 0; fmt[i]; i++){
 bb8:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
 bbf:	e9 59 01 00 00       	jmp    d1d <printf+0x17f>
    c = fmt[i] & 0xff;
 bc4:	8b 55 0c             	mov    0xc(%ebp),%edx
 bc7:	8b 45 f0             	mov    -0x10(%ebp),%eax
 bca:	01 d0                	add    %edx,%eax
 bcc:	0f b6 00             	movzbl (%eax),%eax
 bcf:	0f be c0             	movsbl %al,%eax
 bd2:	25 ff 00 00 00       	and    $0xff,%eax
 bd7:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(state == 0){
 bda:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
 bde:	75 2c                	jne    c0c <printf+0x6e>
      if(c == '%'){
 be0:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 be4:	75 0c                	jne    bf2 <printf+0x54>
        state = '%';
 be6:	c7 45 ec 25 00 00 00 	movl   $0x25,-0x14(%ebp)
 bed:	e9 27 01 00 00       	jmp    d19 <printf+0x17b>
      } else {
        putc(fd, c);
 bf2:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 bf5:	0f be c0             	movsbl %al,%eax
 bf8:	83 ec 08             	sub    $0x8,%esp
 bfb:	50                   	push   %eax
 bfc:	ff 75 08             	pushl  0x8(%ebp)
 bff:	e8 be fe ff ff       	call   ac2 <putc>
 c04:	83 c4 10             	add    $0x10,%esp
 c07:	e9 0d 01 00 00       	jmp    d19 <printf+0x17b>
      }
    } else if(state == '%'){
 c0c:	83 7d ec 25          	cmpl   $0x25,-0x14(%ebp)
 c10:	0f 85 03 01 00 00    	jne    d19 <printf+0x17b>
      if(c == 'd'){
 c16:	83 7d e4 64          	cmpl   $0x64,-0x1c(%ebp)
 c1a:	75 1e                	jne    c3a <printf+0x9c>
        printint(fd, *ap, 10, 1);
 c1c:	8b 45 e8             	mov    -0x18(%ebp),%eax
 c1f:	8b 00                	mov    (%eax),%eax
 c21:	6a 01                	push   $0x1
 c23:	6a 0a                	push   $0xa
 c25:	50                   	push   %eax
 c26:	ff 75 08             	pushl  0x8(%ebp)
 c29:	e8 bb fe ff ff       	call   ae9 <printint>
 c2e:	83 c4 10             	add    $0x10,%esp
        ap++;
 c31:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 c35:	e9 d8 00 00 00       	jmp    d12 <printf+0x174>
      } else if(c == 'x' || c == 'p'){
 c3a:	83 7d e4 78          	cmpl   $0x78,-0x1c(%ebp)
 c3e:	74 06                	je     c46 <printf+0xa8>
 c40:	83 7d e4 70          	cmpl   $0x70,-0x1c(%ebp)
 c44:	75 1e                	jne    c64 <printf+0xc6>
        printint(fd, *ap, 16, 0);
 c46:	8b 45 e8             	mov    -0x18(%ebp),%eax
 c49:	8b 00                	mov    (%eax),%eax
 c4b:	6a 00                	push   $0x0
 c4d:	6a 10                	push   $0x10
 c4f:	50                   	push   %eax
 c50:	ff 75 08             	pushl  0x8(%ebp)
 c53:	e8 91 fe ff ff       	call   ae9 <printint>
 c58:	83 c4 10             	add    $0x10,%esp
        ap++;
 c5b:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 c5f:	e9 ae 00 00 00       	jmp    d12 <printf+0x174>
      } else if(c == 's'){
 c64:	83 7d e4 73          	cmpl   $0x73,-0x1c(%ebp)
 c68:	75 43                	jne    cad <printf+0x10f>
        s = (char*)*ap;
 c6a:	8b 45 e8             	mov    -0x18(%ebp),%eax
 c6d:	8b 00                	mov    (%eax),%eax
 c6f:	89 45 f4             	mov    %eax,-0xc(%ebp)
        ap++;
 c72:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
        if(s == 0)
 c76:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 c7a:	75 25                	jne    ca1 <printf+0x103>
          s = "(null)";
 c7c:	c7 45 f4 6a 14 00 00 	movl   $0x146a,-0xc(%ebp)
        while(*s != 0){
 c83:	eb 1c                	jmp    ca1 <printf+0x103>
          putc(fd, *s);
 c85:	8b 45 f4             	mov    -0xc(%ebp),%eax
 c88:	0f b6 00             	movzbl (%eax),%eax
 c8b:	0f be c0             	movsbl %al,%eax
 c8e:	83 ec 08             	sub    $0x8,%esp
 c91:	50                   	push   %eax
 c92:	ff 75 08             	pushl  0x8(%ebp)
 c95:	e8 28 fe ff ff       	call   ac2 <putc>
 c9a:	83 c4 10             	add    $0x10,%esp
          s++;
 c9d:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
        while(*s != 0){
 ca1:	8b 45 f4             	mov    -0xc(%ebp),%eax
 ca4:	0f b6 00             	movzbl (%eax),%eax
 ca7:	84 c0                	test   %al,%al
 ca9:	75 da                	jne    c85 <printf+0xe7>
 cab:	eb 65                	jmp    d12 <printf+0x174>
        }
      } else if(c == 'c'){
 cad:	83 7d e4 63          	cmpl   $0x63,-0x1c(%ebp)
 cb1:	75 1d                	jne    cd0 <printf+0x132>
        putc(fd, *ap);
 cb3:	8b 45 e8             	mov    -0x18(%ebp),%eax
 cb6:	8b 00                	mov    (%eax),%eax
 cb8:	0f be c0             	movsbl %al,%eax
 cbb:	83 ec 08             	sub    $0x8,%esp
 cbe:	50                   	push   %eax
 cbf:	ff 75 08             	pushl  0x8(%ebp)
 cc2:	e8 fb fd ff ff       	call   ac2 <putc>
 cc7:	83 c4 10             	add    $0x10,%esp
        ap++;
 cca:	83 45 e8 04          	addl   $0x4,-0x18(%ebp)
 cce:	eb 42                	jmp    d12 <printf+0x174>
      } else if(c == '%'){
 cd0:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
 cd4:	75 17                	jne    ced <printf+0x14f>
        putc(fd, c);
 cd6:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 cd9:	0f be c0             	movsbl %al,%eax
 cdc:	83 ec 08             	sub    $0x8,%esp
 cdf:	50                   	push   %eax
 ce0:	ff 75 08             	pushl  0x8(%ebp)
 ce3:	e8 da fd ff ff       	call   ac2 <putc>
 ce8:	83 c4 10             	add    $0x10,%esp
 ceb:	eb 25                	jmp    d12 <printf+0x174>
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 ced:	83 ec 08             	sub    $0x8,%esp
 cf0:	6a 25                	push   $0x25
 cf2:	ff 75 08             	pushl  0x8(%ebp)
 cf5:	e8 c8 fd ff ff       	call   ac2 <putc>
 cfa:	83 c4 10             	add    $0x10,%esp
        putc(fd, c);
 cfd:	8b 45 e4             	mov    -0x1c(%ebp),%eax
 d00:	0f be c0             	movsbl %al,%eax
 d03:	83 ec 08             	sub    $0x8,%esp
 d06:	50                   	push   %eax
 d07:	ff 75 08             	pushl  0x8(%ebp)
 d0a:	e8 b3 fd ff ff       	call   ac2 <putc>
 d0f:	83 c4 10             	add    $0x10,%esp
      }
      state = 0;
 d12:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  for(i = 0; fmt[i]; i++){
 d19:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
 d1d:	8b 55 0c             	mov    0xc(%ebp),%edx
 d20:	8b 45 f0             	mov    -0x10(%ebp),%eax
 d23:	01 d0                	add    %edx,%eax
 d25:	0f b6 00             	movzbl (%eax),%eax
 d28:	84 c0                	test   %al,%al
 d2a:	0f 85 94 fe ff ff    	jne    bc4 <printf+0x26>
    }
  }
}
 d30:	90                   	nop
 d31:	90                   	nop
 d32:	c9                   	leave  
 d33:	c3                   	ret    

00000d34 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 d34:	f3 0f 1e fb          	endbr32 
 d38:	55                   	push   %ebp
 d39:	89 e5                	mov    %esp,%ebp
 d3b:	83 ec 10             	sub    $0x10,%esp
  Header *bp, *p;

  bp = (Header*)ap - 1;
 d3e:	8b 45 08             	mov    0x8(%ebp),%eax
 d41:	83 e8 08             	sub    $0x8,%eax
 d44:	89 45 f8             	mov    %eax,-0x8(%ebp)
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 d47:	a1 f4 16 00 00       	mov    0x16f4,%eax
 d4c:	89 45 fc             	mov    %eax,-0x4(%ebp)
 d4f:	eb 24                	jmp    d75 <free+0x41>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 d51:	8b 45 fc             	mov    -0x4(%ebp),%eax
 d54:	8b 00                	mov    (%eax),%eax
 d56:	39 45 fc             	cmp    %eax,-0x4(%ebp)
 d59:	72 12                	jb     d6d <free+0x39>
 d5b:	8b 45 f8             	mov    -0x8(%ebp),%eax
 d5e:	3b 45 fc             	cmp    -0x4(%ebp),%eax
 d61:	77 24                	ja     d87 <free+0x53>
 d63:	8b 45 fc             	mov    -0x4(%ebp),%eax
 d66:	8b 00                	mov    (%eax),%eax
 d68:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 d6b:	72 1a                	jb     d87 <free+0x53>
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 d6d:	8b 45 fc             	mov    -0x4(%ebp),%eax
 d70:	8b 00                	mov    (%eax),%eax
 d72:	89 45 fc             	mov    %eax,-0x4(%ebp)
 d75:	8b 45 f8             	mov    -0x8(%ebp),%eax
 d78:	3b 45 fc             	cmp    -0x4(%ebp),%eax
 d7b:	76 d4                	jbe    d51 <free+0x1d>
 d7d:	8b 45 fc             	mov    -0x4(%ebp),%eax
 d80:	8b 00                	mov    (%eax),%eax
 d82:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 d85:	73 ca                	jae    d51 <free+0x1d>
      break;
  if(bp + bp->s.size == p->s.ptr){
 d87:	8b 45 f8             	mov    -0x8(%ebp),%eax
 d8a:	8b 40 04             	mov    0x4(%eax),%eax
 d8d:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 d94:	8b 45 f8             	mov    -0x8(%ebp),%eax
 d97:	01 c2                	add    %eax,%edx
 d99:	8b 45 fc             	mov    -0x4(%ebp),%eax
 d9c:	8b 00                	mov    (%eax),%eax
 d9e:	39 c2                	cmp    %eax,%edx
 da0:	75 24                	jne    dc6 <free+0x92>
    bp->s.size += p->s.ptr->s.size;
 da2:	8b 45 f8             	mov    -0x8(%ebp),%eax
 da5:	8b 50 04             	mov    0x4(%eax),%edx
 da8:	8b 45 fc             	mov    -0x4(%ebp),%eax
 dab:	8b 00                	mov    (%eax),%eax
 dad:	8b 40 04             	mov    0x4(%eax),%eax
 db0:	01 c2                	add    %eax,%edx
 db2:	8b 45 f8             	mov    -0x8(%ebp),%eax
 db5:	89 50 04             	mov    %edx,0x4(%eax)
    bp->s.ptr = p->s.ptr->s.ptr;
 db8:	8b 45 fc             	mov    -0x4(%ebp),%eax
 dbb:	8b 00                	mov    (%eax),%eax
 dbd:	8b 10                	mov    (%eax),%edx
 dbf:	8b 45 f8             	mov    -0x8(%ebp),%eax
 dc2:	89 10                	mov    %edx,(%eax)
 dc4:	eb 0a                	jmp    dd0 <free+0x9c>
  } else
    bp->s.ptr = p->s.ptr;
 dc6:	8b 45 fc             	mov    -0x4(%ebp),%eax
 dc9:	8b 10                	mov    (%eax),%edx
 dcb:	8b 45 f8             	mov    -0x8(%ebp),%eax
 dce:	89 10                	mov    %edx,(%eax)
  if(p + p->s.size == bp){
 dd0:	8b 45 fc             	mov    -0x4(%ebp),%eax
 dd3:	8b 40 04             	mov    0x4(%eax),%eax
 dd6:	8d 14 c5 00 00 00 00 	lea    0x0(,%eax,8),%edx
 ddd:	8b 45 fc             	mov    -0x4(%ebp),%eax
 de0:	01 d0                	add    %edx,%eax
 de2:	39 45 f8             	cmp    %eax,-0x8(%ebp)
 de5:	75 20                	jne    e07 <free+0xd3>
    p->s.size += bp->s.size;
 de7:	8b 45 fc             	mov    -0x4(%ebp),%eax
 dea:	8b 50 04             	mov    0x4(%eax),%edx
 ded:	8b 45 f8             	mov    -0x8(%ebp),%eax
 df0:	8b 40 04             	mov    0x4(%eax),%eax
 df3:	01 c2                	add    %eax,%edx
 df5:	8b 45 fc             	mov    -0x4(%ebp),%eax
 df8:	89 50 04             	mov    %edx,0x4(%eax)
    p->s.ptr = bp->s.ptr;
 dfb:	8b 45 f8             	mov    -0x8(%ebp),%eax
 dfe:	8b 10                	mov    (%eax),%edx
 e00:	8b 45 fc             	mov    -0x4(%ebp),%eax
 e03:	89 10                	mov    %edx,(%eax)
 e05:	eb 08                	jmp    e0f <free+0xdb>
  } else
    p->s.ptr = bp;
 e07:	8b 45 fc             	mov    -0x4(%ebp),%eax
 e0a:	8b 55 f8             	mov    -0x8(%ebp),%edx
 e0d:	89 10                	mov    %edx,(%eax)
  freep = p;
 e0f:	8b 45 fc             	mov    -0x4(%ebp),%eax
 e12:	a3 f4 16 00 00       	mov    %eax,0x16f4
}
 e17:	90                   	nop
 e18:	c9                   	leave  
 e19:	c3                   	ret    

00000e1a <morecore>:

static Header*
morecore(uint nu)
{
 e1a:	f3 0f 1e fb          	endbr32 
 e1e:	55                   	push   %ebp
 e1f:	89 e5                	mov    %esp,%ebp
 e21:	83 ec 18             	sub    $0x18,%esp
  char *p;
  Header *hp;

  if(nu < 4096)
 e24:	81 7d 08 ff 0f 00 00 	cmpl   $0xfff,0x8(%ebp)
 e2b:	77 07                	ja     e34 <morecore+0x1a>
    nu = 4096;
 e2d:	c7 45 08 00 10 00 00 	movl   $0x1000,0x8(%ebp)
  p = sbrk(nu * sizeof(Header));
 e34:	8b 45 08             	mov    0x8(%ebp),%eax
 e37:	c1 e0 03             	shl    $0x3,%eax
 e3a:	83 ec 0c             	sub    $0xc,%esp
 e3d:	50                   	push   %eax
 e3e:	e8 4f fc ff ff       	call   a92 <sbrk>
 e43:	83 c4 10             	add    $0x10,%esp
 e46:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(p == (char*)-1)
 e49:	83 7d f4 ff          	cmpl   $0xffffffff,-0xc(%ebp)
 e4d:	75 07                	jne    e56 <morecore+0x3c>
    return 0;
 e4f:	b8 00 00 00 00       	mov    $0x0,%eax
 e54:	eb 26                	jmp    e7c <morecore+0x62>
  hp = (Header*)p;
 e56:	8b 45 f4             	mov    -0xc(%ebp),%eax
 e59:	89 45 f0             	mov    %eax,-0x10(%ebp)
  hp->s.size = nu;
 e5c:	8b 45 f0             	mov    -0x10(%ebp),%eax
 e5f:	8b 55 08             	mov    0x8(%ebp),%edx
 e62:	89 50 04             	mov    %edx,0x4(%eax)
  free((void*)(hp + 1));
 e65:	8b 45 f0             	mov    -0x10(%ebp),%eax
 e68:	83 c0 08             	add    $0x8,%eax
 e6b:	83 ec 0c             	sub    $0xc,%esp
 e6e:	50                   	push   %eax
 e6f:	e8 c0 fe ff ff       	call   d34 <free>
 e74:	83 c4 10             	add    $0x10,%esp
  return freep;
 e77:	a1 f4 16 00 00       	mov    0x16f4,%eax
}
 e7c:	c9                   	leave  
 e7d:	c3                   	ret    

00000e7e <malloc>:

void*
malloc(uint nbytes)
{
 e7e:	f3 0f 1e fb          	endbr32 
 e82:	55                   	push   %ebp
 e83:	89 e5                	mov    %esp,%ebp
 e85:	83 ec 18             	sub    $0x18,%esp
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 e88:	8b 45 08             	mov    0x8(%ebp),%eax
 e8b:	83 c0 07             	add    $0x7,%eax
 e8e:	c1 e8 03             	shr    $0x3,%eax
 e91:	83 c0 01             	add    $0x1,%eax
 e94:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if((prevp = freep) == 0){
 e97:	a1 f4 16 00 00       	mov    0x16f4,%eax
 e9c:	89 45 f0             	mov    %eax,-0x10(%ebp)
 e9f:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
 ea3:	75 23                	jne    ec8 <malloc+0x4a>
    base.s.ptr = freep = prevp = &base;
 ea5:	c7 45 f0 ec 16 00 00 	movl   $0x16ec,-0x10(%ebp)
 eac:	8b 45 f0             	mov    -0x10(%ebp),%eax
 eaf:	a3 f4 16 00 00       	mov    %eax,0x16f4
 eb4:	a1 f4 16 00 00       	mov    0x16f4,%eax
 eb9:	a3 ec 16 00 00       	mov    %eax,0x16ec
    base.s.size = 0;
 ebe:	c7 05 f0 16 00 00 00 	movl   $0x0,0x16f0
 ec5:	00 00 00 
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 ec8:	8b 45 f0             	mov    -0x10(%ebp),%eax
 ecb:	8b 00                	mov    (%eax),%eax
 ecd:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 ed0:	8b 45 f4             	mov    -0xc(%ebp),%eax
 ed3:	8b 40 04             	mov    0x4(%eax),%eax
 ed6:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 ed9:	77 4d                	ja     f28 <malloc+0xaa>
      if(p->s.size == nunits)
 edb:	8b 45 f4             	mov    -0xc(%ebp),%eax
 ede:	8b 40 04             	mov    0x4(%eax),%eax
 ee1:	39 45 ec             	cmp    %eax,-0x14(%ebp)
 ee4:	75 0c                	jne    ef2 <malloc+0x74>
        prevp->s.ptr = p->s.ptr;
 ee6:	8b 45 f4             	mov    -0xc(%ebp),%eax
 ee9:	8b 10                	mov    (%eax),%edx
 eeb:	8b 45 f0             	mov    -0x10(%ebp),%eax
 eee:	89 10                	mov    %edx,(%eax)
 ef0:	eb 26                	jmp    f18 <malloc+0x9a>
      else {
        p->s.size -= nunits;
 ef2:	8b 45 f4             	mov    -0xc(%ebp),%eax
 ef5:	8b 40 04             	mov    0x4(%eax),%eax
 ef8:	2b 45 ec             	sub    -0x14(%ebp),%eax
 efb:	89 c2                	mov    %eax,%edx
 efd:	8b 45 f4             	mov    -0xc(%ebp),%eax
 f00:	89 50 04             	mov    %edx,0x4(%eax)
        p += p->s.size;
 f03:	8b 45 f4             	mov    -0xc(%ebp),%eax
 f06:	8b 40 04             	mov    0x4(%eax),%eax
 f09:	c1 e0 03             	shl    $0x3,%eax
 f0c:	01 45 f4             	add    %eax,-0xc(%ebp)
        p->s.size = nunits;
 f0f:	8b 45 f4             	mov    -0xc(%ebp),%eax
 f12:	8b 55 ec             	mov    -0x14(%ebp),%edx
 f15:	89 50 04             	mov    %edx,0x4(%eax)
      }
      freep = prevp;
 f18:	8b 45 f0             	mov    -0x10(%ebp),%eax
 f1b:	a3 f4 16 00 00       	mov    %eax,0x16f4
      return (void*)(p + 1);
 f20:	8b 45 f4             	mov    -0xc(%ebp),%eax
 f23:	83 c0 08             	add    $0x8,%eax
 f26:	eb 3b                	jmp    f63 <malloc+0xe5>
    }
    if(p == freep)
 f28:	a1 f4 16 00 00       	mov    0x16f4,%eax
 f2d:	39 45 f4             	cmp    %eax,-0xc(%ebp)
 f30:	75 1e                	jne    f50 <malloc+0xd2>
      if((p = morecore(nunits)) == 0)
 f32:	83 ec 0c             	sub    $0xc,%esp
 f35:	ff 75 ec             	pushl  -0x14(%ebp)
 f38:	e8 dd fe ff ff       	call   e1a <morecore>
 f3d:	83 c4 10             	add    $0x10,%esp
 f40:	89 45 f4             	mov    %eax,-0xc(%ebp)
 f43:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
 f47:	75 07                	jne    f50 <malloc+0xd2>
        return 0;
 f49:	b8 00 00 00 00       	mov    $0x0,%eax
 f4e:	eb 13                	jmp    f63 <malloc+0xe5>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 f50:	8b 45 f4             	mov    -0xc(%ebp),%eax
 f53:	89 45 f0             	mov    %eax,-0x10(%ebp)
 f56:	8b 45 f4             	mov    -0xc(%ebp),%eax
 f59:	8b 00                	mov    (%eax),%eax
 f5b:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(p->s.size >= nunits){
 f5e:	e9 6d ff ff ff       	jmp    ed0 <malloc+0x52>
  }
}
 f63:	c9                   	leave  
 f64:	c3                   	ret    
