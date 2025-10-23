
kernel:     file format elf32-i386


Disassembly of section .text:

80100000 <multiboot_header>:
80100000:	02 b0 ad 1b 00 00    	add    0x1bad(%eax),%dh
80100006:	00 00                	add    %al,(%eax)
80100008:	fe 4f 52             	decb   0x52(%edi)
8010000b:	e4                   	.byte 0xe4

8010000c <entry>:

# Entering xv6 on boot processor, with paging off.
.globl entry
entry:
  # Turn on page size extension for 4Mbyte pages
  movl    %cr4, %eax
8010000c:	0f 20 e0             	mov    %cr4,%eax
  orl     $(CR4_PSE), %eax
8010000f:	83 c8 10             	or     $0x10,%eax
  movl    %eax, %cr4
80100012:	0f 22 e0             	mov    %eax,%cr4
  # Set page directory
  movl    $(V2P_WO(entrypgdir)), %eax
80100015:	b8 00 b0 10 00       	mov    $0x10b000,%eax
  movl    %eax, %cr3
8010001a:	0f 22 d8             	mov    %eax,%cr3
  # Turn on paging.
  movl    %cr0, %eax
8010001d:	0f 20 c0             	mov    %cr0,%eax
  orl     $(CR0_PG|CR0_WP), %eax
80100020:	0d 00 00 01 80       	or     $0x80010000,%eax
  movl    %eax, %cr0
80100025:	0f 22 c0             	mov    %eax,%cr0

  # Set up the stack pointer.
  movl $(stack + KSTACKSIZE), %esp
80100028:	bc 80 d6 10 80       	mov    $0x8010d680,%esp

  # Jump to main(), and switch to executing at
  # high addresses. The indirect call is needed because
  # the assembler produces a PC-relative instruction
  # for a direct jump.
  mov $main, %eax
8010002d:	b8 0e 3a 10 80       	mov    $0x80103a0e,%eax
  jmp *%eax
80100032:	ff e0                	jmp    *%eax

80100034 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
80100034:	f3 0f 1e fb          	endbr32 
80100038:	55                   	push   %ebp
80100039:	89 e5                	mov    %esp,%ebp
8010003b:	83 ec 18             	sub    $0x18,%esp
  struct buf *b;

  initlock(&bcache.lock, "bcache");
8010003e:	83 ec 08             	sub    $0x8,%esp
80100041:	68 5c 8a 10 80       	push   $0x80108a5c
80100046:	68 80 d6 10 80       	push   $0x8010d680
8010004b:	e8 32 52 00 00       	call   80105282 <initlock>
80100050:	83 c4 10             	add    $0x10,%esp

//PAGEBREAK!
  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
80100053:	c7 05 90 15 11 80 84 	movl   $0x80111584,0x80111590
8010005a:	15 11 80 
  bcache.head.next = &bcache.head;
8010005d:	c7 05 94 15 11 80 84 	movl   $0x80111584,0x80111594
80100064:	15 11 80 
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
80100067:	c7 45 f4 b4 d6 10 80 	movl   $0x8010d6b4,-0xc(%ebp)
8010006e:	eb 3a                	jmp    801000aa <binit+0x76>
    b->next = bcache.head.next;
80100070:	8b 15 94 15 11 80    	mov    0x80111594,%edx
80100076:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100079:	89 50 10             	mov    %edx,0x10(%eax)
    b->prev = &bcache.head;
8010007c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010007f:	c7 40 0c 84 15 11 80 	movl   $0x80111584,0xc(%eax)
    b->dev = -1;
80100086:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100089:	c7 40 04 ff ff ff ff 	movl   $0xffffffff,0x4(%eax)
    bcache.head.next->prev = b;
80100090:	a1 94 15 11 80       	mov    0x80111594,%eax
80100095:	8b 55 f4             	mov    -0xc(%ebp),%edx
80100098:	89 50 0c             	mov    %edx,0xc(%eax)
    bcache.head.next = b;
8010009b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010009e:	a3 94 15 11 80       	mov    %eax,0x80111594
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
801000a3:	81 45 f4 18 02 00 00 	addl   $0x218,-0xc(%ebp)
801000aa:	b8 84 15 11 80       	mov    $0x80111584,%eax
801000af:	39 45 f4             	cmp    %eax,-0xc(%ebp)
801000b2:	72 bc                	jb     80100070 <binit+0x3c>
  }
}
801000b4:	90                   	nop
801000b5:	90                   	nop
801000b6:	c9                   	leave  
801000b7:	c3                   	ret    

801000b8 <bget>:
// Look through buffer cache for block on device dev.
// If not found, allocate a buffer.
// In either case, return B_BUSY buffer.
static struct buf*
bget(uint dev, uint blockno)
{
801000b8:	f3 0f 1e fb          	endbr32 
801000bc:	55                   	push   %ebp
801000bd:	89 e5                	mov    %esp,%ebp
801000bf:	83 ec 18             	sub    $0x18,%esp
  struct buf *b;

  acquire(&bcache.lock);
801000c2:	83 ec 0c             	sub    $0xc,%esp
801000c5:	68 80 d6 10 80       	push   $0x8010d680
801000ca:	e8 d9 51 00 00       	call   801052a8 <acquire>
801000cf:	83 c4 10             	add    $0x10,%esp

 loop:
  // Is the block already cached?
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
801000d2:	a1 94 15 11 80       	mov    0x80111594,%eax
801000d7:	89 45 f4             	mov    %eax,-0xc(%ebp)
801000da:	eb 67                	jmp    80100143 <bget+0x8b>
    if(b->dev == dev && b->blockno == blockno){
801000dc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801000df:	8b 40 04             	mov    0x4(%eax),%eax
801000e2:	39 45 08             	cmp    %eax,0x8(%ebp)
801000e5:	75 53                	jne    8010013a <bget+0x82>
801000e7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801000ea:	8b 40 08             	mov    0x8(%eax),%eax
801000ed:	39 45 0c             	cmp    %eax,0xc(%ebp)
801000f0:	75 48                	jne    8010013a <bget+0x82>
      if(!(b->flags & B_BUSY)){
801000f2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801000f5:	8b 00                	mov    (%eax),%eax
801000f7:	83 e0 01             	and    $0x1,%eax
801000fa:	85 c0                	test   %eax,%eax
801000fc:	75 27                	jne    80100125 <bget+0x6d>
        b->flags |= B_BUSY;
801000fe:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100101:	8b 00                	mov    (%eax),%eax
80100103:	83 c8 01             	or     $0x1,%eax
80100106:	89 c2                	mov    %eax,%edx
80100108:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010010b:	89 10                	mov    %edx,(%eax)
        release(&bcache.lock);
8010010d:	83 ec 0c             	sub    $0xc,%esp
80100110:	68 80 d6 10 80       	push   $0x8010d680
80100115:	e8 f9 51 00 00       	call   80105313 <release>
8010011a:	83 c4 10             	add    $0x10,%esp
        return b;
8010011d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100120:	e9 98 00 00 00       	jmp    801001bd <bget+0x105>
      }
      sleep(b, &bcache.lock);
80100125:	83 ec 08             	sub    $0x8,%esp
80100128:	68 80 d6 10 80       	push   $0x8010d680
8010012d:	ff 75 f4             	pushl  -0xc(%ebp)
80100130:	e8 60 4e 00 00       	call   80104f95 <sleep>
80100135:	83 c4 10             	add    $0x10,%esp
      goto loop;
80100138:	eb 98                	jmp    801000d2 <bget+0x1a>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
8010013a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010013d:	8b 40 10             	mov    0x10(%eax),%eax
80100140:	89 45 f4             	mov    %eax,-0xc(%ebp)
80100143:	81 7d f4 84 15 11 80 	cmpl   $0x80111584,-0xc(%ebp)
8010014a:	75 90                	jne    801000dc <bget+0x24>
  }

  // Not cached; recycle some non-busy and clean buffer.
  // "clean" because B_DIRTY and !B_BUSY means log.c
  // hasn't yet committed the changes to the buffer.
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
8010014c:	a1 90 15 11 80       	mov    0x80111590,%eax
80100151:	89 45 f4             	mov    %eax,-0xc(%ebp)
80100154:	eb 51                	jmp    801001a7 <bget+0xef>
    if((b->flags & B_BUSY) == 0 && (b->flags & B_DIRTY) == 0){
80100156:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100159:	8b 00                	mov    (%eax),%eax
8010015b:	83 e0 01             	and    $0x1,%eax
8010015e:	85 c0                	test   %eax,%eax
80100160:	75 3c                	jne    8010019e <bget+0xe6>
80100162:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100165:	8b 00                	mov    (%eax),%eax
80100167:	83 e0 04             	and    $0x4,%eax
8010016a:	85 c0                	test   %eax,%eax
8010016c:	75 30                	jne    8010019e <bget+0xe6>
      b->dev = dev;
8010016e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100171:	8b 55 08             	mov    0x8(%ebp),%edx
80100174:	89 50 04             	mov    %edx,0x4(%eax)
      b->blockno = blockno;
80100177:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010017a:	8b 55 0c             	mov    0xc(%ebp),%edx
8010017d:	89 50 08             	mov    %edx,0x8(%eax)
      b->flags = B_BUSY;
80100180:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100183:	c7 00 01 00 00 00    	movl   $0x1,(%eax)
      release(&bcache.lock);
80100189:	83 ec 0c             	sub    $0xc,%esp
8010018c:	68 80 d6 10 80       	push   $0x8010d680
80100191:	e8 7d 51 00 00       	call   80105313 <release>
80100196:	83 c4 10             	add    $0x10,%esp
      return b;
80100199:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010019c:	eb 1f                	jmp    801001bd <bget+0x105>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
8010019e:	8b 45 f4             	mov    -0xc(%ebp),%eax
801001a1:	8b 40 0c             	mov    0xc(%eax),%eax
801001a4:	89 45 f4             	mov    %eax,-0xc(%ebp)
801001a7:	81 7d f4 84 15 11 80 	cmpl   $0x80111584,-0xc(%ebp)
801001ae:	75 a6                	jne    80100156 <bget+0x9e>
    }
  }
  panic("bget: no buffers");
801001b0:	83 ec 0c             	sub    $0xc,%esp
801001b3:	68 63 8a 10 80       	push   $0x80108a63
801001b8:	e8 da 03 00 00       	call   80100597 <panic>
}
801001bd:	c9                   	leave  
801001be:	c3                   	ret    

801001bf <bread>:

// Return a B_BUSY buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
801001bf:	f3 0f 1e fb          	endbr32 
801001c3:	55                   	push   %ebp
801001c4:	89 e5                	mov    %esp,%ebp
801001c6:	83 ec 18             	sub    $0x18,%esp
  struct buf *b;

  b = bget(dev, blockno);
801001c9:	83 ec 08             	sub    $0x8,%esp
801001cc:	ff 75 0c             	pushl  0xc(%ebp)
801001cf:	ff 75 08             	pushl  0x8(%ebp)
801001d2:	e8 e1 fe ff ff       	call   801000b8 <bget>
801001d7:	83 c4 10             	add    $0x10,%esp
801001da:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(!(b->flags & B_VALID)) {
801001dd:	8b 45 f4             	mov    -0xc(%ebp),%eax
801001e0:	8b 00                	mov    (%eax),%eax
801001e2:	83 e0 02             	and    $0x2,%eax
801001e5:	85 c0                	test   %eax,%eax
801001e7:	75 0e                	jne    801001f7 <bread+0x38>
    iderw(b);
801001e9:	83 ec 0c             	sub    $0xc,%esp
801001ec:	ff 75 f4             	pushl  -0xc(%ebp)
801001ef:	e8 05 28 00 00       	call   801029f9 <iderw>
801001f4:	83 c4 10             	add    $0x10,%esp
  }
  return b;
801001f7:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
801001fa:	c9                   	leave  
801001fb:	c3                   	ret    

801001fc <bwrite>:

// Write b's contents to disk.  Must be B_BUSY.
void
bwrite(struct buf *b)
{
801001fc:	f3 0f 1e fb          	endbr32 
80100200:	55                   	push   %ebp
80100201:	89 e5                	mov    %esp,%ebp
80100203:	83 ec 08             	sub    $0x8,%esp
  if((b->flags & B_BUSY) == 0)
80100206:	8b 45 08             	mov    0x8(%ebp),%eax
80100209:	8b 00                	mov    (%eax),%eax
8010020b:	83 e0 01             	and    $0x1,%eax
8010020e:	85 c0                	test   %eax,%eax
80100210:	75 0d                	jne    8010021f <bwrite+0x23>
    panic("bwrite");
80100212:	83 ec 0c             	sub    $0xc,%esp
80100215:	68 74 8a 10 80       	push   $0x80108a74
8010021a:	e8 78 03 00 00       	call   80100597 <panic>
  b->flags |= B_DIRTY;
8010021f:	8b 45 08             	mov    0x8(%ebp),%eax
80100222:	8b 00                	mov    (%eax),%eax
80100224:	83 c8 04             	or     $0x4,%eax
80100227:	89 c2                	mov    %eax,%edx
80100229:	8b 45 08             	mov    0x8(%ebp),%eax
8010022c:	89 10                	mov    %edx,(%eax)
  iderw(b);
8010022e:	83 ec 0c             	sub    $0xc,%esp
80100231:	ff 75 08             	pushl  0x8(%ebp)
80100234:	e8 c0 27 00 00       	call   801029f9 <iderw>
80100239:	83 c4 10             	add    $0x10,%esp
}
8010023c:	90                   	nop
8010023d:	c9                   	leave  
8010023e:	c3                   	ret    

8010023f <brelse>:

// Release a B_BUSY buffer.
// Move to the head of the MRU list.
void
brelse(struct buf *b)
{
8010023f:	f3 0f 1e fb          	endbr32 
80100243:	55                   	push   %ebp
80100244:	89 e5                	mov    %esp,%ebp
80100246:	83 ec 08             	sub    $0x8,%esp
  if((b->flags & B_BUSY) == 0)
80100249:	8b 45 08             	mov    0x8(%ebp),%eax
8010024c:	8b 00                	mov    (%eax),%eax
8010024e:	83 e0 01             	and    $0x1,%eax
80100251:	85 c0                	test   %eax,%eax
80100253:	75 0d                	jne    80100262 <brelse+0x23>
    panic("brelse");
80100255:	83 ec 0c             	sub    $0xc,%esp
80100258:	68 7b 8a 10 80       	push   $0x80108a7b
8010025d:	e8 35 03 00 00       	call   80100597 <panic>

  acquire(&bcache.lock);
80100262:	83 ec 0c             	sub    $0xc,%esp
80100265:	68 80 d6 10 80       	push   $0x8010d680
8010026a:	e8 39 50 00 00       	call   801052a8 <acquire>
8010026f:	83 c4 10             	add    $0x10,%esp

  b->next->prev = b->prev;
80100272:	8b 45 08             	mov    0x8(%ebp),%eax
80100275:	8b 40 10             	mov    0x10(%eax),%eax
80100278:	8b 55 08             	mov    0x8(%ebp),%edx
8010027b:	8b 52 0c             	mov    0xc(%edx),%edx
8010027e:	89 50 0c             	mov    %edx,0xc(%eax)
  b->prev->next = b->next;
80100281:	8b 45 08             	mov    0x8(%ebp),%eax
80100284:	8b 40 0c             	mov    0xc(%eax),%eax
80100287:	8b 55 08             	mov    0x8(%ebp),%edx
8010028a:	8b 52 10             	mov    0x10(%edx),%edx
8010028d:	89 50 10             	mov    %edx,0x10(%eax)
  b->next = bcache.head.next;
80100290:	8b 15 94 15 11 80    	mov    0x80111594,%edx
80100296:	8b 45 08             	mov    0x8(%ebp),%eax
80100299:	89 50 10             	mov    %edx,0x10(%eax)
  b->prev = &bcache.head;
8010029c:	8b 45 08             	mov    0x8(%ebp),%eax
8010029f:	c7 40 0c 84 15 11 80 	movl   $0x80111584,0xc(%eax)
  bcache.head.next->prev = b;
801002a6:	a1 94 15 11 80       	mov    0x80111594,%eax
801002ab:	8b 55 08             	mov    0x8(%ebp),%edx
801002ae:	89 50 0c             	mov    %edx,0xc(%eax)
  bcache.head.next = b;
801002b1:	8b 45 08             	mov    0x8(%ebp),%eax
801002b4:	a3 94 15 11 80       	mov    %eax,0x80111594

  b->flags &= ~B_BUSY;
801002b9:	8b 45 08             	mov    0x8(%ebp),%eax
801002bc:	8b 00                	mov    (%eax),%eax
801002be:	83 e0 fe             	and    $0xfffffffe,%eax
801002c1:	89 c2                	mov    %eax,%edx
801002c3:	8b 45 08             	mov    0x8(%ebp),%eax
801002c6:	89 10                	mov    %edx,(%eax)
  wakeup(b);
801002c8:	83 ec 0c             	sub    $0xc,%esp
801002cb:	ff 75 08             	pushl  0x8(%ebp)
801002ce:	e8 b6 4d 00 00       	call   80105089 <wakeup>
801002d3:	83 c4 10             	add    $0x10,%esp

  release(&bcache.lock);
801002d6:	83 ec 0c             	sub    $0xc,%esp
801002d9:	68 80 d6 10 80       	push   $0x8010d680
801002de:	e8 30 50 00 00       	call   80105313 <release>
801002e3:	83 c4 10             	add    $0x10,%esp
}
801002e6:	90                   	nop
801002e7:	c9                   	leave  
801002e8:	c3                   	ret    

801002e9 <inb>:
// Routines to let C code use special x86 instructions.

static inline uchar
inb(ushort port)
{
801002e9:	55                   	push   %ebp
801002ea:	89 e5                	mov    %esp,%ebp
801002ec:	83 ec 14             	sub    $0x14,%esp
801002ef:	8b 45 08             	mov    0x8(%ebp),%eax
801002f2:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  uchar data;

  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
801002f6:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
801002fa:	89 c2                	mov    %eax,%edx
801002fc:	ec                   	in     (%dx),%al
801002fd:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80100300:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
80100304:	c9                   	leave  
80100305:	c3                   	ret    

80100306 <outb>:
               "memory", "cc");
}

static inline void
outb(ushort port, uchar data)
{
80100306:	55                   	push   %ebp
80100307:	89 e5                	mov    %esp,%ebp
80100309:	83 ec 08             	sub    $0x8,%esp
8010030c:	8b 45 08             	mov    0x8(%ebp),%eax
8010030f:	8b 55 0c             	mov    0xc(%ebp),%edx
80100312:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
80100316:	89 d0                	mov    %edx,%eax
80100318:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
8010031b:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
8010031f:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
80100323:	ee                   	out    %al,(%dx)
}
80100324:	90                   	nop
80100325:	c9                   	leave  
80100326:	c3                   	ret    

80100327 <cli>:
  asm volatile("movw %0, %%gs" : : "r" (v));
}

static inline void
cli(void)
{
80100327:	55                   	push   %ebp
80100328:	89 e5                	mov    %esp,%ebp
  asm volatile("cli");
8010032a:	fa                   	cli    
}
8010032b:	90                   	nop
8010032c:	5d                   	pop    %ebp
8010032d:	c3                   	ret    

8010032e <printint>:
  int locking;
} cons;

static void
printint(int xx, int base, int sign)
{
8010032e:	f3 0f 1e fb          	endbr32 
80100332:	55                   	push   %ebp
80100333:	89 e5                	mov    %esp,%ebp
80100335:	83 ec 28             	sub    $0x28,%esp
  static char digits[] = "0123456789abcdef";
  char buf[16];
  int i;
  uint x;

  if(sign && (sign = xx < 0))
80100338:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
8010033c:	74 1c                	je     8010035a <printint+0x2c>
8010033e:	8b 45 08             	mov    0x8(%ebp),%eax
80100341:	c1 e8 1f             	shr    $0x1f,%eax
80100344:	0f b6 c0             	movzbl %al,%eax
80100347:	89 45 10             	mov    %eax,0x10(%ebp)
8010034a:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
8010034e:	74 0a                	je     8010035a <printint+0x2c>
    x = -xx;
80100350:	8b 45 08             	mov    0x8(%ebp),%eax
80100353:	f7 d8                	neg    %eax
80100355:	89 45 f0             	mov    %eax,-0x10(%ebp)
80100358:	eb 06                	jmp    80100360 <printint+0x32>
  else
    x = xx;
8010035a:	8b 45 08             	mov    0x8(%ebp),%eax
8010035d:	89 45 f0             	mov    %eax,-0x10(%ebp)

  i = 0;
80100360:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  do{
    buf[i++] = digits[x % base];
80100367:	8b 4d 0c             	mov    0xc(%ebp),%ecx
8010036a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010036d:	ba 00 00 00 00       	mov    $0x0,%edx
80100372:	f7 f1                	div    %ecx
80100374:	89 d1                	mov    %edx,%ecx
80100376:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100379:	8d 50 01             	lea    0x1(%eax),%edx
8010037c:	89 55 f4             	mov    %edx,-0xc(%ebp)
8010037f:	0f b6 91 04 a0 10 80 	movzbl -0x7fef5ffc(%ecx),%edx
80100386:	88 54 05 e0          	mov    %dl,-0x20(%ebp,%eax,1)
  }while((x /= base) != 0);
8010038a:	8b 4d 0c             	mov    0xc(%ebp),%ecx
8010038d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80100390:	ba 00 00 00 00       	mov    $0x0,%edx
80100395:	f7 f1                	div    %ecx
80100397:	89 45 f0             	mov    %eax,-0x10(%ebp)
8010039a:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
8010039e:	75 c7                	jne    80100367 <printint+0x39>

  if(sign)
801003a0:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
801003a4:	74 2a                	je     801003d0 <printint+0xa2>
    buf[i++] = '-';
801003a6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801003a9:	8d 50 01             	lea    0x1(%eax),%edx
801003ac:	89 55 f4             	mov    %edx,-0xc(%ebp)
801003af:	c6 44 05 e0 2d       	movb   $0x2d,-0x20(%ebp,%eax,1)

  while(--i >= 0)
801003b4:	eb 1a                	jmp    801003d0 <printint+0xa2>
    consputc(buf[i]);
801003b6:	8d 55 e0             	lea    -0x20(%ebp),%edx
801003b9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801003bc:	01 d0                	add    %edx,%eax
801003be:	0f b6 00             	movzbl (%eax),%eax
801003c1:	0f be c0             	movsbl %al,%eax
801003c4:	83 ec 0c             	sub    $0xc,%esp
801003c7:	50                   	push   %eax
801003c8:	e8 06 04 00 00       	call   801007d3 <consputc>
801003cd:	83 c4 10             	add    $0x10,%esp
  while(--i >= 0)
801003d0:	83 6d f4 01          	subl   $0x1,-0xc(%ebp)
801003d4:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801003d8:	79 dc                	jns    801003b6 <printint+0x88>
}
801003da:	90                   	nop
801003db:	90                   	nop
801003dc:	c9                   	leave  
801003dd:	c3                   	ret    

801003de <cprintf>:
//PAGEBREAK: 50

// Print to the console. only understands %d, %x, %p, %s.
void
cprintf(char *fmt, ...)
{
801003de:	f3 0f 1e fb          	endbr32 
801003e2:	55                   	push   %ebp
801003e3:	89 e5                	mov    %esp,%ebp
801003e5:	83 ec 28             	sub    $0x28,%esp
  int i, c, locking;
  uint *argp;
  char *s;

  locking = cons.locking;
801003e8:	a1 14 c6 10 80       	mov    0x8010c614,%eax
801003ed:	89 45 e8             	mov    %eax,-0x18(%ebp)
  if(locking)
801003f0:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
801003f4:	74 10                	je     80100406 <cprintf+0x28>
    acquire(&cons.lock);
801003f6:	83 ec 0c             	sub    $0xc,%esp
801003f9:	68 e0 c5 10 80       	push   $0x8010c5e0
801003fe:	e8 a5 4e 00 00       	call   801052a8 <acquire>
80100403:	83 c4 10             	add    $0x10,%esp

  if (fmt == 0)
80100406:	8b 45 08             	mov    0x8(%ebp),%eax
80100409:	85 c0                	test   %eax,%eax
8010040b:	75 0d                	jne    8010041a <cprintf+0x3c>
    panic("null fmt");
8010040d:	83 ec 0c             	sub    $0xc,%esp
80100410:	68 82 8a 10 80       	push   $0x80108a82
80100415:	e8 7d 01 00 00       	call   80100597 <panic>

  argp = (uint*)(void*)(&fmt + 1);
8010041a:	8d 45 0c             	lea    0xc(%ebp),%eax
8010041d:	89 45 f0             	mov    %eax,-0x10(%ebp)
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
80100420:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80100427:	e9 2f 01 00 00       	jmp    8010055b <cprintf+0x17d>
    if(c != '%'){
8010042c:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
80100430:	74 13                	je     80100445 <cprintf+0x67>
      consputc(c);
80100432:	83 ec 0c             	sub    $0xc,%esp
80100435:	ff 75 e4             	pushl  -0x1c(%ebp)
80100438:	e8 96 03 00 00       	call   801007d3 <consputc>
8010043d:	83 c4 10             	add    $0x10,%esp
      continue;
80100440:	e9 12 01 00 00       	jmp    80100557 <cprintf+0x179>
    }
    c = fmt[++i] & 0xff;
80100445:	8b 55 08             	mov    0x8(%ebp),%edx
80100448:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010044c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010044f:	01 d0                	add    %edx,%eax
80100451:	0f b6 00             	movzbl (%eax),%eax
80100454:	0f be c0             	movsbl %al,%eax
80100457:	25 ff 00 00 00       	and    $0xff,%eax
8010045c:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if(c == 0)
8010045f:	83 7d e4 00          	cmpl   $0x0,-0x1c(%ebp)
80100463:	0f 84 14 01 00 00    	je     8010057d <cprintf+0x19f>
      break;
    switch(c){
80100469:	83 7d e4 78          	cmpl   $0x78,-0x1c(%ebp)
8010046d:	74 5e                	je     801004cd <cprintf+0xef>
8010046f:	83 7d e4 78          	cmpl   $0x78,-0x1c(%ebp)
80100473:	0f 8f c2 00 00 00    	jg     8010053b <cprintf+0x15d>
80100479:	83 7d e4 73          	cmpl   $0x73,-0x1c(%ebp)
8010047d:	74 6b                	je     801004ea <cprintf+0x10c>
8010047f:	83 7d e4 73          	cmpl   $0x73,-0x1c(%ebp)
80100483:	0f 8f b2 00 00 00    	jg     8010053b <cprintf+0x15d>
80100489:	83 7d e4 70          	cmpl   $0x70,-0x1c(%ebp)
8010048d:	74 3e                	je     801004cd <cprintf+0xef>
8010048f:	83 7d e4 70          	cmpl   $0x70,-0x1c(%ebp)
80100493:	0f 8f a2 00 00 00    	jg     8010053b <cprintf+0x15d>
80100499:	83 7d e4 25          	cmpl   $0x25,-0x1c(%ebp)
8010049d:	0f 84 89 00 00 00    	je     8010052c <cprintf+0x14e>
801004a3:	83 7d e4 64          	cmpl   $0x64,-0x1c(%ebp)
801004a7:	0f 85 8e 00 00 00    	jne    8010053b <cprintf+0x15d>
    case 'd':
      printint(*argp++, 10, 1);
801004ad:	8b 45 f0             	mov    -0x10(%ebp),%eax
801004b0:	8d 50 04             	lea    0x4(%eax),%edx
801004b3:	89 55 f0             	mov    %edx,-0x10(%ebp)
801004b6:	8b 00                	mov    (%eax),%eax
801004b8:	83 ec 04             	sub    $0x4,%esp
801004bb:	6a 01                	push   $0x1
801004bd:	6a 0a                	push   $0xa
801004bf:	50                   	push   %eax
801004c0:	e8 69 fe ff ff       	call   8010032e <printint>
801004c5:	83 c4 10             	add    $0x10,%esp
      break;
801004c8:	e9 8a 00 00 00       	jmp    80100557 <cprintf+0x179>
    case 'x':
    case 'p':
      printint(*argp++, 16, 0);
801004cd:	8b 45 f0             	mov    -0x10(%ebp),%eax
801004d0:	8d 50 04             	lea    0x4(%eax),%edx
801004d3:	89 55 f0             	mov    %edx,-0x10(%ebp)
801004d6:	8b 00                	mov    (%eax),%eax
801004d8:	83 ec 04             	sub    $0x4,%esp
801004db:	6a 00                	push   $0x0
801004dd:	6a 10                	push   $0x10
801004df:	50                   	push   %eax
801004e0:	e8 49 fe ff ff       	call   8010032e <printint>
801004e5:	83 c4 10             	add    $0x10,%esp
      break;
801004e8:	eb 6d                	jmp    80100557 <cprintf+0x179>
    case 's':
      if((s = (char*)*argp++) == 0)
801004ea:	8b 45 f0             	mov    -0x10(%ebp),%eax
801004ed:	8d 50 04             	lea    0x4(%eax),%edx
801004f0:	89 55 f0             	mov    %edx,-0x10(%ebp)
801004f3:	8b 00                	mov    (%eax),%eax
801004f5:	89 45 ec             	mov    %eax,-0x14(%ebp)
801004f8:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
801004fc:	75 22                	jne    80100520 <cprintf+0x142>
        s = "(null)";
801004fe:	c7 45 ec 8b 8a 10 80 	movl   $0x80108a8b,-0x14(%ebp)
      for(; *s; s++)
80100505:	eb 19                	jmp    80100520 <cprintf+0x142>
        consputc(*s);
80100507:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010050a:	0f b6 00             	movzbl (%eax),%eax
8010050d:	0f be c0             	movsbl %al,%eax
80100510:	83 ec 0c             	sub    $0xc,%esp
80100513:	50                   	push   %eax
80100514:	e8 ba 02 00 00       	call   801007d3 <consputc>
80100519:	83 c4 10             	add    $0x10,%esp
      for(; *s; s++)
8010051c:	83 45 ec 01          	addl   $0x1,-0x14(%ebp)
80100520:	8b 45 ec             	mov    -0x14(%ebp),%eax
80100523:	0f b6 00             	movzbl (%eax),%eax
80100526:	84 c0                	test   %al,%al
80100528:	75 dd                	jne    80100507 <cprintf+0x129>
      break;
8010052a:	eb 2b                	jmp    80100557 <cprintf+0x179>
    case '%':
      consputc('%');
8010052c:	83 ec 0c             	sub    $0xc,%esp
8010052f:	6a 25                	push   $0x25
80100531:	e8 9d 02 00 00       	call   801007d3 <consputc>
80100536:	83 c4 10             	add    $0x10,%esp
      break;
80100539:	eb 1c                	jmp    80100557 <cprintf+0x179>
    default:
      // Print unknown % sequence to draw attention.
      consputc('%');
8010053b:	83 ec 0c             	sub    $0xc,%esp
8010053e:	6a 25                	push   $0x25
80100540:	e8 8e 02 00 00       	call   801007d3 <consputc>
80100545:	83 c4 10             	add    $0x10,%esp
      consputc(c);
80100548:	83 ec 0c             	sub    $0xc,%esp
8010054b:	ff 75 e4             	pushl  -0x1c(%ebp)
8010054e:	e8 80 02 00 00       	call   801007d3 <consputc>
80100553:	83 c4 10             	add    $0x10,%esp
      break;
80100556:	90                   	nop
  for(i = 0; (c = fmt[i] & 0xff) != 0; i++){
80100557:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010055b:	8b 55 08             	mov    0x8(%ebp),%edx
8010055e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100561:	01 d0                	add    %edx,%eax
80100563:	0f b6 00             	movzbl (%eax),%eax
80100566:	0f be c0             	movsbl %al,%eax
80100569:	25 ff 00 00 00       	and    $0xff,%eax
8010056e:	89 45 e4             	mov    %eax,-0x1c(%ebp)
80100571:	83 7d e4 00          	cmpl   $0x0,-0x1c(%ebp)
80100575:	0f 85 b1 fe ff ff    	jne    8010042c <cprintf+0x4e>
8010057b:	eb 01                	jmp    8010057e <cprintf+0x1a0>
      break;
8010057d:	90                   	nop
    }
  }

  if(locking)
8010057e:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
80100582:	74 10                	je     80100594 <cprintf+0x1b6>
    release(&cons.lock);
80100584:	83 ec 0c             	sub    $0xc,%esp
80100587:	68 e0 c5 10 80       	push   $0x8010c5e0
8010058c:	e8 82 4d 00 00       	call   80105313 <release>
80100591:	83 c4 10             	add    $0x10,%esp
}
80100594:	90                   	nop
80100595:	c9                   	leave  
80100596:	c3                   	ret    

80100597 <panic>:

void
panic(char *s)
{
80100597:	f3 0f 1e fb          	endbr32 
8010059b:	55                   	push   %ebp
8010059c:	89 e5                	mov    %esp,%ebp
8010059e:	83 ec 38             	sub    $0x38,%esp
  int i;
  uint pcs[10];
  
  cli();
801005a1:	e8 81 fd ff ff       	call   80100327 <cli>
  cons.locking = 0;
801005a6:	c7 05 14 c6 10 80 00 	movl   $0x0,0x8010c614
801005ad:	00 00 00 
  cprintf("cpu%d: panic: ", cpu->id);
801005b0:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
801005b6:	0f b6 00             	movzbl (%eax),%eax
801005b9:	0f b6 c0             	movzbl %al,%eax
801005bc:	83 ec 08             	sub    $0x8,%esp
801005bf:	50                   	push   %eax
801005c0:	68 92 8a 10 80       	push   $0x80108a92
801005c5:	e8 14 fe ff ff       	call   801003de <cprintf>
801005ca:	83 c4 10             	add    $0x10,%esp
  cprintf(s);
801005cd:	8b 45 08             	mov    0x8(%ebp),%eax
801005d0:	83 ec 0c             	sub    $0xc,%esp
801005d3:	50                   	push   %eax
801005d4:	e8 05 fe ff ff       	call   801003de <cprintf>
801005d9:	83 c4 10             	add    $0x10,%esp
  cprintf("\n");
801005dc:	83 ec 0c             	sub    $0xc,%esp
801005df:	68 a1 8a 10 80       	push   $0x80108aa1
801005e4:	e8 f5 fd ff ff       	call   801003de <cprintf>
801005e9:	83 c4 10             	add    $0x10,%esp
  getcallerpcs(&s, pcs);
801005ec:	83 ec 08             	sub    $0x8,%esp
801005ef:	8d 45 cc             	lea    -0x34(%ebp),%eax
801005f2:	50                   	push   %eax
801005f3:	8d 45 08             	lea    0x8(%ebp),%eax
801005f6:	50                   	push   %eax
801005f7:	e8 6d 4d 00 00       	call   80105369 <getcallerpcs>
801005fc:	83 c4 10             	add    $0x10,%esp
  for(i=0; i<10; i++)
801005ff:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80100606:	eb 1c                	jmp    80100624 <panic+0x8d>
    cprintf(" %p", pcs[i]);
80100608:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010060b:	8b 44 85 cc          	mov    -0x34(%ebp,%eax,4),%eax
8010060f:	83 ec 08             	sub    $0x8,%esp
80100612:	50                   	push   %eax
80100613:	68 a3 8a 10 80       	push   $0x80108aa3
80100618:	e8 c1 fd ff ff       	call   801003de <cprintf>
8010061d:	83 c4 10             	add    $0x10,%esp
  for(i=0; i<10; i++)
80100620:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80100624:	83 7d f4 09          	cmpl   $0x9,-0xc(%ebp)
80100628:	7e de                	jle    80100608 <panic+0x71>
  panicked = 1; // freeze other CPU
8010062a:	c7 05 c0 c5 10 80 01 	movl   $0x1,0x8010c5c0
80100631:	00 00 00 
  for(;;)
80100634:	eb fe                	jmp    80100634 <panic+0x9d>

80100636 <cgaputc>:
#define CRTPORT 0x3d4
static ushort *crt = (ushort*)P2V(0xb8000);  // CGA memory

static void
cgaputc(int c)
{
80100636:	f3 0f 1e fb          	endbr32 
8010063a:	55                   	push   %ebp
8010063b:	89 e5                	mov    %esp,%ebp
8010063d:	53                   	push   %ebx
8010063e:	83 ec 14             	sub    $0x14,%esp
  int pos;
  
  // Cursor position: col + 80*row.
  outb(CRTPORT, 14);
80100641:	6a 0e                	push   $0xe
80100643:	68 d4 03 00 00       	push   $0x3d4
80100648:	e8 b9 fc ff ff       	call   80100306 <outb>
8010064d:	83 c4 08             	add    $0x8,%esp
  pos = inb(CRTPORT+1) << 8;
80100650:	68 d5 03 00 00       	push   $0x3d5
80100655:	e8 8f fc ff ff       	call   801002e9 <inb>
8010065a:	83 c4 04             	add    $0x4,%esp
8010065d:	0f b6 c0             	movzbl %al,%eax
80100660:	c1 e0 08             	shl    $0x8,%eax
80100663:	89 45 f4             	mov    %eax,-0xc(%ebp)
  outb(CRTPORT, 15);
80100666:	6a 0f                	push   $0xf
80100668:	68 d4 03 00 00       	push   $0x3d4
8010066d:	e8 94 fc ff ff       	call   80100306 <outb>
80100672:	83 c4 08             	add    $0x8,%esp
  pos |= inb(CRTPORT+1);
80100675:	68 d5 03 00 00       	push   $0x3d5
8010067a:	e8 6a fc ff ff       	call   801002e9 <inb>
8010067f:	83 c4 04             	add    $0x4,%esp
80100682:	0f b6 c0             	movzbl %al,%eax
80100685:	09 45 f4             	or     %eax,-0xc(%ebp)

  if(c == '\n')
80100688:	83 7d 08 0a          	cmpl   $0xa,0x8(%ebp)
8010068c:	75 30                	jne    801006be <cgaputc+0x88>
    pos += 80 - pos%80;
8010068e:	8b 4d f4             	mov    -0xc(%ebp),%ecx
80100691:	ba 67 66 66 66       	mov    $0x66666667,%edx
80100696:	89 c8                	mov    %ecx,%eax
80100698:	f7 ea                	imul   %edx
8010069a:	c1 fa 05             	sar    $0x5,%edx
8010069d:	89 c8                	mov    %ecx,%eax
8010069f:	c1 f8 1f             	sar    $0x1f,%eax
801006a2:	29 c2                	sub    %eax,%edx
801006a4:	89 d0                	mov    %edx,%eax
801006a6:	c1 e0 02             	shl    $0x2,%eax
801006a9:	01 d0                	add    %edx,%eax
801006ab:	c1 e0 04             	shl    $0x4,%eax
801006ae:	29 c1                	sub    %eax,%ecx
801006b0:	89 ca                	mov    %ecx,%edx
801006b2:	b8 50 00 00 00       	mov    $0x50,%eax
801006b7:	29 d0                	sub    %edx,%eax
801006b9:	01 45 f4             	add    %eax,-0xc(%ebp)
801006bc:	eb 38                	jmp    801006f6 <cgaputc+0xc0>
  else if(c == BACKSPACE){
801006be:	81 7d 08 00 01 00 00 	cmpl   $0x100,0x8(%ebp)
801006c5:	75 0c                	jne    801006d3 <cgaputc+0x9d>
    if(pos > 0) --pos;
801006c7:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801006cb:	7e 29                	jle    801006f6 <cgaputc+0xc0>
801006cd:	83 6d f4 01          	subl   $0x1,-0xc(%ebp)
801006d1:	eb 23                	jmp    801006f6 <cgaputc+0xc0>
  } else
    crt[pos++] = (c&0xff) | 0x0700;  // black on white
801006d3:	8b 45 08             	mov    0x8(%ebp),%eax
801006d6:	0f b6 c0             	movzbl %al,%eax
801006d9:	80 cc 07             	or     $0x7,%ah
801006dc:	89 c3                	mov    %eax,%ebx
801006de:	8b 0d 00 a0 10 80    	mov    0x8010a000,%ecx
801006e4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801006e7:	8d 50 01             	lea    0x1(%eax),%edx
801006ea:	89 55 f4             	mov    %edx,-0xc(%ebp)
801006ed:	01 c0                	add    %eax,%eax
801006ef:	01 c8                	add    %ecx,%eax
801006f1:	89 da                	mov    %ebx,%edx
801006f3:	66 89 10             	mov    %dx,(%eax)

  if(pos < 0 || pos > 25*80)
801006f6:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801006fa:	78 09                	js     80100705 <cgaputc+0xcf>
801006fc:	81 7d f4 d0 07 00 00 	cmpl   $0x7d0,-0xc(%ebp)
80100703:	7e 0d                	jle    80100712 <cgaputc+0xdc>
    panic("pos under/overflow");
80100705:	83 ec 0c             	sub    $0xc,%esp
80100708:	68 a7 8a 10 80       	push   $0x80108aa7
8010070d:	e8 85 fe ff ff       	call   80100597 <panic>
  
  if((pos/80) >= 24){  // Scroll up.
80100712:	81 7d f4 7f 07 00 00 	cmpl   $0x77f,-0xc(%ebp)
80100719:	7e 4c                	jle    80100767 <cgaputc+0x131>
    memmove(crt, crt+80, sizeof(crt[0])*23*80);
8010071b:	a1 00 a0 10 80       	mov    0x8010a000,%eax
80100720:	8d 90 a0 00 00 00    	lea    0xa0(%eax),%edx
80100726:	a1 00 a0 10 80       	mov    0x8010a000,%eax
8010072b:	83 ec 04             	sub    $0x4,%esp
8010072e:	68 60 0e 00 00       	push   $0xe60
80100733:	52                   	push   %edx
80100734:	50                   	push   %eax
80100735:	e8 b1 4e 00 00       	call   801055eb <memmove>
8010073a:	83 c4 10             	add    $0x10,%esp
    pos -= 80;
8010073d:	83 6d f4 50          	subl   $0x50,-0xc(%ebp)
    memset(crt+pos, 0, sizeof(crt[0])*(24*80 - pos));
80100741:	b8 80 07 00 00       	mov    $0x780,%eax
80100746:	2b 45 f4             	sub    -0xc(%ebp),%eax
80100749:	8d 14 00             	lea    (%eax,%eax,1),%edx
8010074c:	a1 00 a0 10 80       	mov    0x8010a000,%eax
80100751:	8b 4d f4             	mov    -0xc(%ebp),%ecx
80100754:	01 c9                	add    %ecx,%ecx
80100756:	01 c8                	add    %ecx,%eax
80100758:	83 ec 04             	sub    $0x4,%esp
8010075b:	52                   	push   %edx
8010075c:	6a 00                	push   $0x0
8010075e:	50                   	push   %eax
8010075f:	e8 c0 4d 00 00       	call   80105524 <memset>
80100764:	83 c4 10             	add    $0x10,%esp
  }
  
  outb(CRTPORT, 14);
80100767:	83 ec 08             	sub    $0x8,%esp
8010076a:	6a 0e                	push   $0xe
8010076c:	68 d4 03 00 00       	push   $0x3d4
80100771:	e8 90 fb ff ff       	call   80100306 <outb>
80100776:	83 c4 10             	add    $0x10,%esp
  outb(CRTPORT+1, pos>>8);
80100779:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010077c:	c1 f8 08             	sar    $0x8,%eax
8010077f:	0f b6 c0             	movzbl %al,%eax
80100782:	83 ec 08             	sub    $0x8,%esp
80100785:	50                   	push   %eax
80100786:	68 d5 03 00 00       	push   $0x3d5
8010078b:	e8 76 fb ff ff       	call   80100306 <outb>
80100790:	83 c4 10             	add    $0x10,%esp
  outb(CRTPORT, 15);
80100793:	83 ec 08             	sub    $0x8,%esp
80100796:	6a 0f                	push   $0xf
80100798:	68 d4 03 00 00       	push   $0x3d4
8010079d:	e8 64 fb ff ff       	call   80100306 <outb>
801007a2:	83 c4 10             	add    $0x10,%esp
  outb(CRTPORT+1, pos);
801007a5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801007a8:	0f b6 c0             	movzbl %al,%eax
801007ab:	83 ec 08             	sub    $0x8,%esp
801007ae:	50                   	push   %eax
801007af:	68 d5 03 00 00       	push   $0x3d5
801007b4:	e8 4d fb ff ff       	call   80100306 <outb>
801007b9:	83 c4 10             	add    $0x10,%esp
  crt[pos] = ' ' | 0x0700;
801007bc:	a1 00 a0 10 80       	mov    0x8010a000,%eax
801007c1:	8b 55 f4             	mov    -0xc(%ebp),%edx
801007c4:	01 d2                	add    %edx,%edx
801007c6:	01 d0                	add    %edx,%eax
801007c8:	66 c7 00 20 07       	movw   $0x720,(%eax)
}
801007cd:	90                   	nop
801007ce:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801007d1:	c9                   	leave  
801007d2:	c3                   	ret    

801007d3 <consputc>:

void
consputc(int c)
{
801007d3:	f3 0f 1e fb          	endbr32 
801007d7:	55                   	push   %ebp
801007d8:	89 e5                	mov    %esp,%ebp
801007da:	83 ec 08             	sub    $0x8,%esp
  if(panicked){
801007dd:	a1 c0 c5 10 80       	mov    0x8010c5c0,%eax
801007e2:	85 c0                	test   %eax,%eax
801007e4:	74 07                	je     801007ed <consputc+0x1a>
    cli();
801007e6:	e8 3c fb ff ff       	call   80100327 <cli>
    for(;;)
801007eb:	eb fe                	jmp    801007eb <consputc+0x18>
      ;
  }

  if(c == BACKSPACE){
801007ed:	81 7d 08 00 01 00 00 	cmpl   $0x100,0x8(%ebp)
801007f4:	75 29                	jne    8010081f <consputc+0x4c>
    uartputc('\b'); uartputc(' '); uartputc('\b');
801007f6:	83 ec 0c             	sub    $0xc,%esp
801007f9:	6a 08                	push   $0x8
801007fb:	e8 9b 68 00 00       	call   8010709b <uartputc>
80100800:	83 c4 10             	add    $0x10,%esp
80100803:	83 ec 0c             	sub    $0xc,%esp
80100806:	6a 20                	push   $0x20
80100808:	e8 8e 68 00 00       	call   8010709b <uartputc>
8010080d:	83 c4 10             	add    $0x10,%esp
80100810:	83 ec 0c             	sub    $0xc,%esp
80100813:	6a 08                	push   $0x8
80100815:	e8 81 68 00 00       	call   8010709b <uartputc>
8010081a:	83 c4 10             	add    $0x10,%esp
8010081d:	eb 0e                	jmp    8010082d <consputc+0x5a>
  } else
    uartputc(c);
8010081f:	83 ec 0c             	sub    $0xc,%esp
80100822:	ff 75 08             	pushl  0x8(%ebp)
80100825:	e8 71 68 00 00       	call   8010709b <uartputc>
8010082a:	83 c4 10             	add    $0x10,%esp
  cgaputc(c);
8010082d:	83 ec 0c             	sub    $0xc,%esp
80100830:	ff 75 08             	pushl  0x8(%ebp)
80100833:	e8 fe fd ff ff       	call   80100636 <cgaputc>
80100838:	83 c4 10             	add    $0x10,%esp
}
8010083b:	90                   	nop
8010083c:	c9                   	leave  
8010083d:	c3                   	ret    

8010083e <consoleintr>:

#define C(x)  ((x)-'@')  // Control-x

void
consoleintr(int (*getc)(void))
{
8010083e:	f3 0f 1e fb          	endbr32 
80100842:	55                   	push   %ebp
80100843:	89 e5                	mov    %esp,%ebp
80100845:	83 ec 18             	sub    $0x18,%esp
  int c, doprocdump = 0;
80100848:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)

  acquire(&cons.lock);
8010084f:	83 ec 0c             	sub    $0xc,%esp
80100852:	68 e0 c5 10 80       	push   $0x8010c5e0
80100857:	e8 4c 4a 00 00       	call   801052a8 <acquire>
8010085c:	83 c4 10             	add    $0x10,%esp
  while((c = getc()) >= 0){
8010085f:	e9 52 01 00 00       	jmp    801009b6 <consoleintr+0x178>
    switch(c){
80100864:	83 7d f0 7f          	cmpl   $0x7f,-0x10(%ebp)
80100868:	0f 84 81 00 00 00    	je     801008ef <consoleintr+0xb1>
8010086e:	83 7d f0 7f          	cmpl   $0x7f,-0x10(%ebp)
80100872:	0f 8f ac 00 00 00    	jg     80100924 <consoleintr+0xe6>
80100878:	83 7d f0 15          	cmpl   $0x15,-0x10(%ebp)
8010087c:	74 43                	je     801008c1 <consoleintr+0x83>
8010087e:	83 7d f0 15          	cmpl   $0x15,-0x10(%ebp)
80100882:	0f 8f 9c 00 00 00    	jg     80100924 <consoleintr+0xe6>
80100888:	83 7d f0 08          	cmpl   $0x8,-0x10(%ebp)
8010088c:	74 61                	je     801008ef <consoleintr+0xb1>
8010088e:	83 7d f0 10          	cmpl   $0x10,-0x10(%ebp)
80100892:	0f 85 8c 00 00 00    	jne    80100924 <consoleintr+0xe6>
    case C('P'):  // Process listing.
      doprocdump = 1;   // procdump() locks cons.lock indirectly; invoke later
80100898:	c7 45 f4 01 00 00 00 	movl   $0x1,-0xc(%ebp)
      break;
8010089f:	e9 12 01 00 00       	jmp    801009b6 <consoleintr+0x178>
    case C('U'):  // Kill line.
      while(input.e != input.w &&
            input.buf[(input.e-1) % INPUT_BUF] != '\n'){
        input.e--;
801008a4:	a1 28 18 11 80       	mov    0x80111828,%eax
801008a9:	83 e8 01             	sub    $0x1,%eax
801008ac:	a3 28 18 11 80       	mov    %eax,0x80111828
        consputc(BACKSPACE);
801008b1:	83 ec 0c             	sub    $0xc,%esp
801008b4:	68 00 01 00 00       	push   $0x100
801008b9:	e8 15 ff ff ff       	call   801007d3 <consputc>
801008be:	83 c4 10             	add    $0x10,%esp
      while(input.e != input.w &&
801008c1:	8b 15 28 18 11 80    	mov    0x80111828,%edx
801008c7:	a1 24 18 11 80       	mov    0x80111824,%eax
801008cc:	39 c2                	cmp    %eax,%edx
801008ce:	0f 84 e2 00 00 00    	je     801009b6 <consoleintr+0x178>
            input.buf[(input.e-1) % INPUT_BUF] != '\n'){
801008d4:	a1 28 18 11 80       	mov    0x80111828,%eax
801008d9:	83 e8 01             	sub    $0x1,%eax
801008dc:	83 e0 7f             	and    $0x7f,%eax
801008df:	0f b6 80 a0 17 11 80 	movzbl -0x7feee860(%eax),%eax
      while(input.e != input.w &&
801008e6:	3c 0a                	cmp    $0xa,%al
801008e8:	75 ba                	jne    801008a4 <consoleintr+0x66>
      }
      break;
801008ea:	e9 c7 00 00 00       	jmp    801009b6 <consoleintr+0x178>
    case C('H'): case '\x7f':  // Backspace
      if(input.e != input.w){
801008ef:	8b 15 28 18 11 80    	mov    0x80111828,%edx
801008f5:	a1 24 18 11 80       	mov    0x80111824,%eax
801008fa:	39 c2                	cmp    %eax,%edx
801008fc:	0f 84 b4 00 00 00    	je     801009b6 <consoleintr+0x178>
        input.e--;
80100902:	a1 28 18 11 80       	mov    0x80111828,%eax
80100907:	83 e8 01             	sub    $0x1,%eax
8010090a:	a3 28 18 11 80       	mov    %eax,0x80111828
        consputc(BACKSPACE);
8010090f:	83 ec 0c             	sub    $0xc,%esp
80100912:	68 00 01 00 00       	push   $0x100
80100917:	e8 b7 fe ff ff       	call   801007d3 <consputc>
8010091c:	83 c4 10             	add    $0x10,%esp
      }
      break;
8010091f:	e9 92 00 00 00       	jmp    801009b6 <consoleintr+0x178>
    default:
      if(c != 0 && input.e-input.r < INPUT_BUF){
80100924:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80100928:	0f 84 87 00 00 00    	je     801009b5 <consoleintr+0x177>
8010092e:	8b 15 28 18 11 80    	mov    0x80111828,%edx
80100934:	a1 20 18 11 80       	mov    0x80111820,%eax
80100939:	29 c2                	sub    %eax,%edx
8010093b:	89 d0                	mov    %edx,%eax
8010093d:	83 f8 7f             	cmp    $0x7f,%eax
80100940:	77 73                	ja     801009b5 <consoleintr+0x177>
        c = (c == '\r') ? '\n' : c;
80100942:	83 7d f0 0d          	cmpl   $0xd,-0x10(%ebp)
80100946:	74 05                	je     8010094d <consoleintr+0x10f>
80100948:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010094b:	eb 05                	jmp    80100952 <consoleintr+0x114>
8010094d:	b8 0a 00 00 00       	mov    $0xa,%eax
80100952:	89 45 f0             	mov    %eax,-0x10(%ebp)
        input.buf[input.e++ % INPUT_BUF] = c;
80100955:	a1 28 18 11 80       	mov    0x80111828,%eax
8010095a:	8d 50 01             	lea    0x1(%eax),%edx
8010095d:	89 15 28 18 11 80    	mov    %edx,0x80111828
80100963:	83 e0 7f             	and    $0x7f,%eax
80100966:	8b 55 f0             	mov    -0x10(%ebp),%edx
80100969:	88 90 a0 17 11 80    	mov    %dl,-0x7feee860(%eax)
        consputc(c);
8010096f:	83 ec 0c             	sub    $0xc,%esp
80100972:	ff 75 f0             	pushl  -0x10(%ebp)
80100975:	e8 59 fe ff ff       	call   801007d3 <consputc>
8010097a:	83 c4 10             	add    $0x10,%esp
        if(c == '\n' || c == C('D') || input.e == input.r+INPUT_BUF){
8010097d:	83 7d f0 0a          	cmpl   $0xa,-0x10(%ebp)
80100981:	74 18                	je     8010099b <consoleintr+0x15d>
80100983:	83 7d f0 04          	cmpl   $0x4,-0x10(%ebp)
80100987:	74 12                	je     8010099b <consoleintr+0x15d>
80100989:	a1 28 18 11 80       	mov    0x80111828,%eax
8010098e:	8b 15 20 18 11 80    	mov    0x80111820,%edx
80100994:	83 ea 80             	sub    $0xffffff80,%edx
80100997:	39 d0                	cmp    %edx,%eax
80100999:	75 1a                	jne    801009b5 <consoleintr+0x177>
          input.w = input.e;
8010099b:	a1 28 18 11 80       	mov    0x80111828,%eax
801009a0:	a3 24 18 11 80       	mov    %eax,0x80111824
          wakeup(&input.r);
801009a5:	83 ec 0c             	sub    $0xc,%esp
801009a8:	68 20 18 11 80       	push   $0x80111820
801009ad:	e8 d7 46 00 00       	call   80105089 <wakeup>
801009b2:	83 c4 10             	add    $0x10,%esp
        }
      }
      break;
801009b5:	90                   	nop
  while((c = getc()) >= 0){
801009b6:	8b 45 08             	mov    0x8(%ebp),%eax
801009b9:	ff d0                	call   *%eax
801009bb:	89 45 f0             	mov    %eax,-0x10(%ebp)
801009be:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801009c2:	0f 89 9c fe ff ff    	jns    80100864 <consoleintr+0x26>
    }
  }
  release(&cons.lock);
801009c8:	83 ec 0c             	sub    $0xc,%esp
801009cb:	68 e0 c5 10 80       	push   $0x8010c5e0
801009d0:	e8 3e 49 00 00       	call   80105313 <release>
801009d5:	83 c4 10             	add    $0x10,%esp
  if(doprocdump) {
801009d8:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801009dc:	74 05                	je     801009e3 <consoleintr+0x1a5>
    procdump();  // now call procdump() wo. cons.lock held
801009de:	e8 69 47 00 00       	call   8010514c <procdump>
  }
}
801009e3:	90                   	nop
801009e4:	c9                   	leave  
801009e5:	c3                   	ret    

801009e6 <consoleread>:

int
consoleread(struct inode *ip, char *dst, int n)
{
801009e6:	f3 0f 1e fb          	endbr32 
801009ea:	55                   	push   %ebp
801009eb:	89 e5                	mov    %esp,%ebp
801009ed:	83 ec 18             	sub    $0x18,%esp
  uint target;
  int c;

  iunlock(ip);
801009f0:	83 ec 0c             	sub    $0xc,%esp
801009f3:	ff 75 08             	pushl  0x8(%ebp)
801009f6:	e8 78 11 00 00       	call   80101b73 <iunlock>
801009fb:	83 c4 10             	add    $0x10,%esp
  target = n;
801009fe:	8b 45 10             	mov    0x10(%ebp),%eax
80100a01:	89 45 f4             	mov    %eax,-0xc(%ebp)
  acquire(&cons.lock);
80100a04:	83 ec 0c             	sub    $0xc,%esp
80100a07:	68 e0 c5 10 80       	push   $0x8010c5e0
80100a0c:	e8 97 48 00 00       	call   801052a8 <acquire>
80100a11:	83 c4 10             	add    $0x10,%esp
  while(n > 0){
80100a14:	e9 ac 00 00 00       	jmp    80100ac5 <consoleread+0xdf>
    while(input.r == input.w){
      if(proc->killed){
80100a19:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80100a1f:	8b 40 24             	mov    0x24(%eax),%eax
80100a22:	85 c0                	test   %eax,%eax
80100a24:	74 28                	je     80100a4e <consoleread+0x68>
        release(&cons.lock);
80100a26:	83 ec 0c             	sub    $0xc,%esp
80100a29:	68 e0 c5 10 80       	push   $0x8010c5e0
80100a2e:	e8 e0 48 00 00       	call   80105313 <release>
80100a33:	83 c4 10             	add    $0x10,%esp
        ilock(ip);
80100a36:	83 ec 0c             	sub    $0xc,%esp
80100a39:	ff 75 08             	pushl  0x8(%ebp)
80100a3c:	e8 d0 0f 00 00       	call   80101a11 <ilock>
80100a41:	83 c4 10             	add    $0x10,%esp
        return -1;
80100a44:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80100a49:	e9 ab 00 00 00       	jmp    80100af9 <consoleread+0x113>
      }
      sleep(&input.r, &cons.lock);
80100a4e:	83 ec 08             	sub    $0x8,%esp
80100a51:	68 e0 c5 10 80       	push   $0x8010c5e0
80100a56:	68 20 18 11 80       	push   $0x80111820
80100a5b:	e8 35 45 00 00       	call   80104f95 <sleep>
80100a60:	83 c4 10             	add    $0x10,%esp
    while(input.r == input.w){
80100a63:	8b 15 20 18 11 80    	mov    0x80111820,%edx
80100a69:	a1 24 18 11 80       	mov    0x80111824,%eax
80100a6e:	39 c2                	cmp    %eax,%edx
80100a70:	74 a7                	je     80100a19 <consoleread+0x33>
    }
    c = input.buf[input.r++ % INPUT_BUF];
80100a72:	a1 20 18 11 80       	mov    0x80111820,%eax
80100a77:	8d 50 01             	lea    0x1(%eax),%edx
80100a7a:	89 15 20 18 11 80    	mov    %edx,0x80111820
80100a80:	83 e0 7f             	and    $0x7f,%eax
80100a83:	0f b6 80 a0 17 11 80 	movzbl -0x7feee860(%eax),%eax
80100a8a:	0f be c0             	movsbl %al,%eax
80100a8d:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(c == C('D')){  // EOF
80100a90:	83 7d f0 04          	cmpl   $0x4,-0x10(%ebp)
80100a94:	75 17                	jne    80100aad <consoleread+0xc7>
      if(n < target){
80100a96:	8b 45 10             	mov    0x10(%ebp),%eax
80100a99:	39 45 f4             	cmp    %eax,-0xc(%ebp)
80100a9c:	76 2f                	jbe    80100acd <consoleread+0xe7>
        // Save ^D for next time, to make sure
        // caller gets a 0-byte result.
        input.r--;
80100a9e:	a1 20 18 11 80       	mov    0x80111820,%eax
80100aa3:	83 e8 01             	sub    $0x1,%eax
80100aa6:	a3 20 18 11 80       	mov    %eax,0x80111820
      }
      break;
80100aab:	eb 20                	jmp    80100acd <consoleread+0xe7>
    }
    *dst++ = c;
80100aad:	8b 45 0c             	mov    0xc(%ebp),%eax
80100ab0:	8d 50 01             	lea    0x1(%eax),%edx
80100ab3:	89 55 0c             	mov    %edx,0xc(%ebp)
80100ab6:	8b 55 f0             	mov    -0x10(%ebp),%edx
80100ab9:	88 10                	mov    %dl,(%eax)
    --n;
80100abb:	83 6d 10 01          	subl   $0x1,0x10(%ebp)
    if(c == '\n')
80100abf:	83 7d f0 0a          	cmpl   $0xa,-0x10(%ebp)
80100ac3:	74 0b                	je     80100ad0 <consoleread+0xea>
  while(n > 0){
80100ac5:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80100ac9:	7f 98                	jg     80100a63 <consoleread+0x7d>
80100acb:	eb 04                	jmp    80100ad1 <consoleread+0xeb>
      break;
80100acd:	90                   	nop
80100ace:	eb 01                	jmp    80100ad1 <consoleread+0xeb>
      break;
80100ad0:	90                   	nop
  }
  release(&cons.lock);
80100ad1:	83 ec 0c             	sub    $0xc,%esp
80100ad4:	68 e0 c5 10 80       	push   $0x8010c5e0
80100ad9:	e8 35 48 00 00       	call   80105313 <release>
80100ade:	83 c4 10             	add    $0x10,%esp
  ilock(ip);
80100ae1:	83 ec 0c             	sub    $0xc,%esp
80100ae4:	ff 75 08             	pushl  0x8(%ebp)
80100ae7:	e8 25 0f 00 00       	call   80101a11 <ilock>
80100aec:	83 c4 10             	add    $0x10,%esp

  return target - n;
80100aef:	8b 45 10             	mov    0x10(%ebp),%eax
80100af2:	8b 55 f4             	mov    -0xc(%ebp),%edx
80100af5:	29 c2                	sub    %eax,%edx
80100af7:	89 d0                	mov    %edx,%eax
}
80100af9:	c9                   	leave  
80100afa:	c3                   	ret    

80100afb <consolewrite>:

int
consolewrite(struct inode *ip, char *buf, int n)
{
80100afb:	f3 0f 1e fb          	endbr32 
80100aff:	55                   	push   %ebp
80100b00:	89 e5                	mov    %esp,%ebp
80100b02:	83 ec 18             	sub    $0x18,%esp
  int i;

  iunlock(ip);
80100b05:	83 ec 0c             	sub    $0xc,%esp
80100b08:	ff 75 08             	pushl  0x8(%ebp)
80100b0b:	e8 63 10 00 00       	call   80101b73 <iunlock>
80100b10:	83 c4 10             	add    $0x10,%esp
  acquire(&cons.lock);
80100b13:	83 ec 0c             	sub    $0xc,%esp
80100b16:	68 e0 c5 10 80       	push   $0x8010c5e0
80100b1b:	e8 88 47 00 00       	call   801052a8 <acquire>
80100b20:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < n; i++)
80100b23:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80100b2a:	eb 21                	jmp    80100b4d <consolewrite+0x52>
    consputc(buf[i] & 0xff);
80100b2c:	8b 55 f4             	mov    -0xc(%ebp),%edx
80100b2f:	8b 45 0c             	mov    0xc(%ebp),%eax
80100b32:	01 d0                	add    %edx,%eax
80100b34:	0f b6 00             	movzbl (%eax),%eax
80100b37:	0f be c0             	movsbl %al,%eax
80100b3a:	0f b6 c0             	movzbl %al,%eax
80100b3d:	83 ec 0c             	sub    $0xc,%esp
80100b40:	50                   	push   %eax
80100b41:	e8 8d fc ff ff       	call   801007d3 <consputc>
80100b46:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < n; i++)
80100b49:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80100b4d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100b50:	3b 45 10             	cmp    0x10(%ebp),%eax
80100b53:	7c d7                	jl     80100b2c <consolewrite+0x31>
  release(&cons.lock);
80100b55:	83 ec 0c             	sub    $0xc,%esp
80100b58:	68 e0 c5 10 80       	push   $0x8010c5e0
80100b5d:	e8 b1 47 00 00       	call   80105313 <release>
80100b62:	83 c4 10             	add    $0x10,%esp
  ilock(ip);
80100b65:	83 ec 0c             	sub    $0xc,%esp
80100b68:	ff 75 08             	pushl  0x8(%ebp)
80100b6b:	e8 a1 0e 00 00       	call   80101a11 <ilock>
80100b70:	83 c4 10             	add    $0x10,%esp

  return n;
80100b73:	8b 45 10             	mov    0x10(%ebp),%eax
}
80100b76:	c9                   	leave  
80100b77:	c3                   	ret    

80100b78 <consoleinit>:

void
consoleinit(void)
{
80100b78:	f3 0f 1e fb          	endbr32 
80100b7c:	55                   	push   %ebp
80100b7d:	89 e5                	mov    %esp,%ebp
80100b7f:	83 ec 08             	sub    $0x8,%esp
  initlock(&cons.lock, "console");
80100b82:	83 ec 08             	sub    $0x8,%esp
80100b85:	68 ba 8a 10 80       	push   $0x80108aba
80100b8a:	68 e0 c5 10 80       	push   $0x8010c5e0
80100b8f:	e8 ee 46 00 00       	call   80105282 <initlock>
80100b94:	83 c4 10             	add    $0x10,%esp

  devsw[CONSOLE].write = consolewrite;
80100b97:	c7 05 ec 21 11 80 fb 	movl   $0x80100afb,0x801121ec
80100b9e:	0a 10 80 
  devsw[CONSOLE].read = consoleread;
80100ba1:	c7 05 e8 21 11 80 e6 	movl   $0x801009e6,0x801121e8
80100ba8:	09 10 80 
  cons.locking = 1;
80100bab:	c7 05 14 c6 10 80 01 	movl   $0x1,0x8010c614
80100bb2:	00 00 00 

  picenable(IRQ_KBD);
80100bb5:	83 ec 0c             	sub    $0xc,%esp
80100bb8:	6a 01                	push   $0x1
80100bba:	e8 34 35 00 00       	call   801040f3 <picenable>
80100bbf:	83 c4 10             	add    $0x10,%esp
  ioapicenable(IRQ_KBD, 0);
80100bc2:	83 ec 08             	sub    $0x8,%esp
80100bc5:	6a 00                	push   $0x0
80100bc7:	6a 01                	push   $0x1
80100bc9:	e8 08 20 00 00       	call   80102bd6 <ioapicenable>
80100bce:	83 c4 10             	add    $0x10,%esp
}
80100bd1:	90                   	nop
80100bd2:	c9                   	leave  
80100bd3:	c3                   	ret    

80100bd4 <exec>:
#include "x86.h"
#include "elf.h"

int
exec(char *path, char **argv)
{
80100bd4:	f3 0f 1e fb          	endbr32 
80100bd8:	55                   	push   %ebp
80100bd9:	89 e5                	mov    %esp,%ebp
80100bdb:	81 ec 18 01 00 00    	sub    $0x118,%esp
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pde_t *pgdir, *oldpgdir;

  begin_op();
80100be1:	e8 d1 2a 00 00       	call   801036b7 <begin_op>
  if((ip = namei(path)) == 0){
80100be6:	83 ec 0c             	sub    $0xc,%esp
80100be9:	ff 75 08             	pushl  0x8(%ebp)
80100bec:	e8 09 1a 00 00       	call   801025fa <namei>
80100bf1:	83 c4 10             	add    $0x10,%esp
80100bf4:	89 45 d8             	mov    %eax,-0x28(%ebp)
80100bf7:	83 7d d8 00          	cmpl   $0x0,-0x28(%ebp)
80100bfb:	75 0f                	jne    80100c0c <exec+0x38>
    end_op();
80100bfd:	e8 45 2b 00 00       	call   80103747 <end_op>
    return -1;
80100c02:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80100c07:	e9 ce 03 00 00       	jmp    80100fda <exec+0x406>
  }
  ilock(ip);
80100c0c:	83 ec 0c             	sub    $0xc,%esp
80100c0f:	ff 75 d8             	pushl  -0x28(%ebp)
80100c12:	e8 fa 0d 00 00       	call   80101a11 <ilock>
80100c17:	83 c4 10             	add    $0x10,%esp
  pgdir = 0;
80100c1a:	c7 45 d4 00 00 00 00 	movl   $0x0,-0x2c(%ebp)

  // Check ELF header
  if(readi(ip, (char*)&elf, 0, sizeof(elf)) < sizeof(elf))
80100c21:	6a 34                	push   $0x34
80100c23:	6a 00                	push   $0x0
80100c25:	8d 85 0c ff ff ff    	lea    -0xf4(%ebp),%eax
80100c2b:	50                   	push   %eax
80100c2c:	ff 75 d8             	pushl  -0x28(%ebp)
80100c2f:	e8 62 13 00 00       	call   80101f96 <readi>
80100c34:	83 c4 10             	add    $0x10,%esp
80100c37:	83 f8 33             	cmp    $0x33,%eax
80100c3a:	0f 86 49 03 00 00    	jbe    80100f89 <exec+0x3b5>
    goto bad;
  if(elf.magic != ELF_MAGIC)
80100c40:	8b 85 0c ff ff ff    	mov    -0xf4(%ebp),%eax
80100c46:	3d 7f 45 4c 46       	cmp    $0x464c457f,%eax
80100c4b:	0f 85 3b 03 00 00    	jne    80100f8c <exec+0x3b8>
    goto bad;

  if((pgdir = setupkvm()) == 0)
80100c51:	e8 b2 75 00 00       	call   80108208 <setupkvm>
80100c56:	89 45 d4             	mov    %eax,-0x2c(%ebp)
80100c59:	83 7d d4 00          	cmpl   $0x0,-0x2c(%ebp)
80100c5d:	0f 84 2c 03 00 00    	je     80100f8f <exec+0x3bb>
    goto bad;

  // Load program into memory.
  sz = 0;
80100c63:	c7 45 e0 00 00 00 00 	movl   $0x0,-0x20(%ebp)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
80100c6a:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
80100c71:	8b 85 28 ff ff ff    	mov    -0xd8(%ebp),%eax
80100c77:	89 45 e8             	mov    %eax,-0x18(%ebp)
80100c7a:	e9 ab 00 00 00       	jmp    80100d2a <exec+0x156>
    if(readi(ip, (char*)&ph, off, sizeof(ph)) != sizeof(ph))
80100c7f:	8b 45 e8             	mov    -0x18(%ebp),%eax
80100c82:	6a 20                	push   $0x20
80100c84:	50                   	push   %eax
80100c85:	8d 85 ec fe ff ff    	lea    -0x114(%ebp),%eax
80100c8b:	50                   	push   %eax
80100c8c:	ff 75 d8             	pushl  -0x28(%ebp)
80100c8f:	e8 02 13 00 00       	call   80101f96 <readi>
80100c94:	83 c4 10             	add    $0x10,%esp
80100c97:	83 f8 20             	cmp    $0x20,%eax
80100c9a:	0f 85 f2 02 00 00    	jne    80100f92 <exec+0x3be>
      goto bad;
    if(ph.type != ELF_PROG_LOAD)
80100ca0:	8b 85 ec fe ff ff    	mov    -0x114(%ebp),%eax
80100ca6:	83 f8 01             	cmp    $0x1,%eax
80100ca9:	75 71                	jne    80100d1c <exec+0x148>
      continue;
    if(ph.memsz < ph.filesz)
80100cab:	8b 95 00 ff ff ff    	mov    -0x100(%ebp),%edx
80100cb1:	8b 85 fc fe ff ff    	mov    -0x104(%ebp),%eax
80100cb7:	39 c2                	cmp    %eax,%edx
80100cb9:	0f 82 d6 02 00 00    	jb     80100f95 <exec+0x3c1>
      goto bad;
    if((sz = allocuvm(pgdir, sz, ph.vaddr + ph.memsz)) == 0)
80100cbf:	8b 95 f4 fe ff ff    	mov    -0x10c(%ebp),%edx
80100cc5:	8b 85 00 ff ff ff    	mov    -0x100(%ebp),%eax
80100ccb:	01 d0                	add    %edx,%eax
80100ccd:	83 ec 04             	sub    $0x4,%esp
80100cd0:	50                   	push   %eax
80100cd1:	ff 75 e0             	pushl  -0x20(%ebp)
80100cd4:	ff 75 d4             	pushl  -0x2c(%ebp)
80100cd7:	e8 ec 78 00 00       	call   801085c8 <allocuvm>
80100cdc:	83 c4 10             	add    $0x10,%esp
80100cdf:	89 45 e0             	mov    %eax,-0x20(%ebp)
80100ce2:	83 7d e0 00          	cmpl   $0x0,-0x20(%ebp)
80100ce6:	0f 84 ac 02 00 00    	je     80100f98 <exec+0x3c4>
      goto bad;
    if(loaduvm(pgdir, (char*)ph.vaddr, ip, ph.off, ph.filesz) < 0)
80100cec:	8b 95 fc fe ff ff    	mov    -0x104(%ebp),%edx
80100cf2:	8b 85 f0 fe ff ff    	mov    -0x110(%ebp),%eax
80100cf8:	8b 8d f4 fe ff ff    	mov    -0x10c(%ebp),%ecx
80100cfe:	83 ec 0c             	sub    $0xc,%esp
80100d01:	52                   	push   %edx
80100d02:	50                   	push   %eax
80100d03:	ff 75 d8             	pushl  -0x28(%ebp)
80100d06:	51                   	push   %ecx
80100d07:	ff 75 d4             	pushl  -0x2c(%ebp)
80100d0a:	e8 de 77 00 00       	call   801084ed <loaduvm>
80100d0f:	83 c4 20             	add    $0x20,%esp
80100d12:	85 c0                	test   %eax,%eax
80100d14:	0f 88 81 02 00 00    	js     80100f9b <exec+0x3c7>
80100d1a:	eb 01                	jmp    80100d1d <exec+0x149>
      continue;
80100d1c:	90                   	nop
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
80100d1d:	83 45 ec 01          	addl   $0x1,-0x14(%ebp)
80100d21:	8b 45 e8             	mov    -0x18(%ebp),%eax
80100d24:	83 c0 20             	add    $0x20,%eax
80100d27:	89 45 e8             	mov    %eax,-0x18(%ebp)
80100d2a:	0f b7 85 38 ff ff ff 	movzwl -0xc8(%ebp),%eax
80100d31:	0f b7 c0             	movzwl %ax,%eax
80100d34:	39 45 ec             	cmp    %eax,-0x14(%ebp)
80100d37:	0f 8c 42 ff ff ff    	jl     80100c7f <exec+0xab>
      goto bad;
  }
  iunlockput(ip);
80100d3d:	83 ec 0c             	sub    $0xc,%esp
80100d40:	ff 75 d8             	pushl  -0x28(%ebp)
80100d43:	e8 95 0f 00 00       	call   80101cdd <iunlockput>
80100d48:	83 c4 10             	add    $0x10,%esp
  end_op();
80100d4b:	e8 f7 29 00 00       	call   80103747 <end_op>
  ip = 0;
80100d50:	c7 45 d8 00 00 00 00 	movl   $0x0,-0x28(%ebp)

  // Allocate two pages at the next page boundary.
  // Make the first inaccessible.  Use the second as the user stack.
  sz = PGROUNDUP(sz);
80100d57:	8b 45 e0             	mov    -0x20(%ebp),%eax
80100d5a:	05 ff 0f 00 00       	add    $0xfff,%eax
80100d5f:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80100d64:	89 45 e0             	mov    %eax,-0x20(%ebp)
  if((sz = allocuvm(pgdir, sz, sz + 2*PGSIZE)) == 0)
80100d67:	8b 45 e0             	mov    -0x20(%ebp),%eax
80100d6a:	05 00 20 00 00       	add    $0x2000,%eax
80100d6f:	83 ec 04             	sub    $0x4,%esp
80100d72:	50                   	push   %eax
80100d73:	ff 75 e0             	pushl  -0x20(%ebp)
80100d76:	ff 75 d4             	pushl  -0x2c(%ebp)
80100d79:	e8 4a 78 00 00       	call   801085c8 <allocuvm>
80100d7e:	83 c4 10             	add    $0x10,%esp
80100d81:	89 45 e0             	mov    %eax,-0x20(%ebp)
80100d84:	83 7d e0 00          	cmpl   $0x0,-0x20(%ebp)
80100d88:	0f 84 10 02 00 00    	je     80100f9e <exec+0x3ca>
    goto bad;
  clearpteu(pgdir, (char*)(sz - 2*PGSIZE));
80100d8e:	8b 45 e0             	mov    -0x20(%ebp),%eax
80100d91:	2d 00 20 00 00       	sub    $0x2000,%eax
80100d96:	83 ec 08             	sub    $0x8,%esp
80100d99:	50                   	push   %eax
80100d9a:	ff 75 d4             	pushl  -0x2c(%ebp)
80100d9d:	e8 56 7a 00 00       	call   801087f8 <clearpteu>
80100da2:	83 c4 10             	add    $0x10,%esp
  sp = sz;
80100da5:	8b 45 e0             	mov    -0x20(%ebp),%eax
80100da8:	89 45 dc             	mov    %eax,-0x24(%ebp)

  // Push argument strings, prepare rest of stack in ustack.
  for(argc = 0; argv[argc]; argc++) {
80100dab:	c7 45 e4 00 00 00 00 	movl   $0x0,-0x1c(%ebp)
80100db2:	e9 96 00 00 00       	jmp    80100e4d <exec+0x279>
    if(argc >= MAXARG)
80100db7:	83 7d e4 1f          	cmpl   $0x1f,-0x1c(%ebp)
80100dbb:	0f 87 e0 01 00 00    	ja     80100fa1 <exec+0x3cd>
      goto bad;
    sp = (sp - (strlen(argv[argc]) + 1)) & ~3;
80100dc1:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100dc4:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80100dcb:	8b 45 0c             	mov    0xc(%ebp),%eax
80100dce:	01 d0                	add    %edx,%eax
80100dd0:	8b 00                	mov    (%eax),%eax
80100dd2:	83 ec 0c             	sub    $0xc,%esp
80100dd5:	50                   	push   %eax
80100dd6:	e8 b2 49 00 00       	call   8010578d <strlen>
80100ddb:	83 c4 10             	add    $0x10,%esp
80100dde:	89 c2                	mov    %eax,%edx
80100de0:	8b 45 dc             	mov    -0x24(%ebp),%eax
80100de3:	29 d0                	sub    %edx,%eax
80100de5:	83 e8 01             	sub    $0x1,%eax
80100de8:	83 e0 fc             	and    $0xfffffffc,%eax
80100deb:	89 45 dc             	mov    %eax,-0x24(%ebp)
    if(copyout(pgdir, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
80100dee:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100df1:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80100df8:	8b 45 0c             	mov    0xc(%ebp),%eax
80100dfb:	01 d0                	add    %edx,%eax
80100dfd:	8b 00                	mov    (%eax),%eax
80100dff:	83 ec 0c             	sub    $0xc,%esp
80100e02:	50                   	push   %eax
80100e03:	e8 85 49 00 00       	call   8010578d <strlen>
80100e08:	83 c4 10             	add    $0x10,%esp
80100e0b:	83 c0 01             	add    $0x1,%eax
80100e0e:	89 c1                	mov    %eax,%ecx
80100e10:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100e13:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80100e1a:	8b 45 0c             	mov    0xc(%ebp),%eax
80100e1d:	01 d0                	add    %edx,%eax
80100e1f:	8b 00                	mov    (%eax),%eax
80100e21:	51                   	push   %ecx
80100e22:	50                   	push   %eax
80100e23:	ff 75 dc             	pushl  -0x24(%ebp)
80100e26:	ff 75 d4             	pushl  -0x2c(%ebp)
80100e29:	e8 8c 7b 00 00       	call   801089ba <copyout>
80100e2e:	83 c4 10             	add    $0x10,%esp
80100e31:	85 c0                	test   %eax,%eax
80100e33:	0f 88 6b 01 00 00    	js     80100fa4 <exec+0x3d0>
      goto bad;
    ustack[3+argc] = sp;
80100e39:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100e3c:	8d 50 03             	lea    0x3(%eax),%edx
80100e3f:	8b 45 dc             	mov    -0x24(%ebp),%eax
80100e42:	89 84 95 40 ff ff ff 	mov    %eax,-0xc0(%ebp,%edx,4)
  for(argc = 0; argv[argc]; argc++) {
80100e49:	83 45 e4 01          	addl   $0x1,-0x1c(%ebp)
80100e4d:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100e50:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80100e57:	8b 45 0c             	mov    0xc(%ebp),%eax
80100e5a:	01 d0                	add    %edx,%eax
80100e5c:	8b 00                	mov    (%eax),%eax
80100e5e:	85 c0                	test   %eax,%eax
80100e60:	0f 85 51 ff ff ff    	jne    80100db7 <exec+0x1e3>
  }
  ustack[3+argc] = 0;
80100e66:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100e69:	83 c0 03             	add    $0x3,%eax
80100e6c:	c7 84 85 40 ff ff ff 	movl   $0x0,-0xc0(%ebp,%eax,4)
80100e73:	00 00 00 00 

  ustack[0] = 0xffffffff;  // fake return PC
80100e77:	c7 85 40 ff ff ff ff 	movl   $0xffffffff,-0xc0(%ebp)
80100e7e:	ff ff ff 
  ustack[1] = argc;
80100e81:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100e84:	89 85 44 ff ff ff    	mov    %eax,-0xbc(%ebp)
  ustack[2] = sp - (argc+1)*4;  // argv pointer
80100e8a:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100e8d:	83 c0 01             	add    $0x1,%eax
80100e90:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80100e97:	8b 45 dc             	mov    -0x24(%ebp),%eax
80100e9a:	29 d0                	sub    %edx,%eax
80100e9c:	89 85 48 ff ff ff    	mov    %eax,-0xb8(%ebp)

  sp -= (3+argc+1) * 4;
80100ea2:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100ea5:	83 c0 04             	add    $0x4,%eax
80100ea8:	c1 e0 02             	shl    $0x2,%eax
80100eab:	29 45 dc             	sub    %eax,-0x24(%ebp)
  if(copyout(pgdir, sp, ustack, (3+argc+1)*4) < 0)
80100eae:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80100eb1:	83 c0 04             	add    $0x4,%eax
80100eb4:	c1 e0 02             	shl    $0x2,%eax
80100eb7:	50                   	push   %eax
80100eb8:	8d 85 40 ff ff ff    	lea    -0xc0(%ebp),%eax
80100ebe:	50                   	push   %eax
80100ebf:	ff 75 dc             	pushl  -0x24(%ebp)
80100ec2:	ff 75 d4             	pushl  -0x2c(%ebp)
80100ec5:	e8 f0 7a 00 00       	call   801089ba <copyout>
80100eca:	83 c4 10             	add    $0x10,%esp
80100ecd:	85 c0                	test   %eax,%eax
80100ecf:	0f 88 d2 00 00 00    	js     80100fa7 <exec+0x3d3>
    goto bad;

  // Save program name for debugging.
  for(last=s=path; *s; s++)
80100ed5:	8b 45 08             	mov    0x8(%ebp),%eax
80100ed8:	89 45 f4             	mov    %eax,-0xc(%ebp)
80100edb:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100ede:	89 45 f0             	mov    %eax,-0x10(%ebp)
80100ee1:	eb 17                	jmp    80100efa <exec+0x326>
    if(*s == '/')
80100ee3:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100ee6:	0f b6 00             	movzbl (%eax),%eax
80100ee9:	3c 2f                	cmp    $0x2f,%al
80100eeb:	75 09                	jne    80100ef6 <exec+0x322>
      last = s+1;
80100eed:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100ef0:	83 c0 01             	add    $0x1,%eax
80100ef3:	89 45 f0             	mov    %eax,-0x10(%ebp)
  for(last=s=path; *s; s++)
80100ef6:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80100efa:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100efd:	0f b6 00             	movzbl (%eax),%eax
80100f00:	84 c0                	test   %al,%al
80100f02:	75 df                	jne    80100ee3 <exec+0x30f>
  safestrcpy(proc->name, last, sizeof(proc->name));
80100f04:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80100f0a:	83 c0 6c             	add    $0x6c,%eax
80100f0d:	83 ec 04             	sub    $0x4,%esp
80100f10:	6a 10                	push   $0x10
80100f12:	ff 75 f0             	pushl  -0x10(%ebp)
80100f15:	50                   	push   %eax
80100f16:	e8 24 48 00 00       	call   8010573f <safestrcpy>
80100f1b:	83 c4 10             	add    $0x10,%esp

  // Commit to the user image.
  oldpgdir = proc->pgdir;
80100f1e:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80100f24:	8b 40 04             	mov    0x4(%eax),%eax
80100f27:	89 45 d0             	mov    %eax,-0x30(%ebp)
  proc->pgdir = pgdir;
80100f2a:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80100f30:	8b 55 d4             	mov    -0x2c(%ebp),%edx
80100f33:	89 50 04             	mov    %edx,0x4(%eax)
  proc->sz = sz;
80100f36:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80100f3c:	8b 55 e0             	mov    -0x20(%ebp),%edx
80100f3f:	89 10                	mov    %edx,(%eax)
  proc->tf->eip = elf.entry;  // main
80100f41:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80100f47:	8b 40 18             	mov    0x18(%eax),%eax
80100f4a:	8b 95 24 ff ff ff    	mov    -0xdc(%ebp),%edx
80100f50:	89 50 38             	mov    %edx,0x38(%eax)
  proc->tf->esp = sp;
80100f53:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80100f59:	8b 40 18             	mov    0x18(%eax),%eax
80100f5c:	8b 55 dc             	mov    -0x24(%ebp),%edx
80100f5f:	89 50 44             	mov    %edx,0x44(%eax)
  switchuvm(proc);
80100f62:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80100f68:	83 ec 0c             	sub    $0xc,%esp
80100f6b:	50                   	push   %eax
80100f6c:	e8 8a 73 00 00       	call   801082fb <switchuvm>
80100f71:	83 c4 10             	add    $0x10,%esp
  freevm(oldpgdir);
80100f74:	83 ec 0c             	sub    $0xc,%esp
80100f77:	ff 75 d0             	pushl  -0x30(%ebp)
80100f7a:	e8 d5 77 00 00       	call   80108754 <freevm>
80100f7f:	83 c4 10             	add    $0x10,%esp
  return 0;
80100f82:	b8 00 00 00 00       	mov    $0x0,%eax
80100f87:	eb 51                	jmp    80100fda <exec+0x406>
    goto bad;
80100f89:	90                   	nop
80100f8a:	eb 1c                	jmp    80100fa8 <exec+0x3d4>
    goto bad;
80100f8c:	90                   	nop
80100f8d:	eb 19                	jmp    80100fa8 <exec+0x3d4>
    goto bad;
80100f8f:	90                   	nop
80100f90:	eb 16                	jmp    80100fa8 <exec+0x3d4>
      goto bad;
80100f92:	90                   	nop
80100f93:	eb 13                	jmp    80100fa8 <exec+0x3d4>
      goto bad;
80100f95:	90                   	nop
80100f96:	eb 10                	jmp    80100fa8 <exec+0x3d4>
      goto bad;
80100f98:	90                   	nop
80100f99:	eb 0d                	jmp    80100fa8 <exec+0x3d4>
      goto bad;
80100f9b:	90                   	nop
80100f9c:	eb 0a                	jmp    80100fa8 <exec+0x3d4>
    goto bad;
80100f9e:	90                   	nop
80100f9f:	eb 07                	jmp    80100fa8 <exec+0x3d4>
      goto bad;
80100fa1:	90                   	nop
80100fa2:	eb 04                	jmp    80100fa8 <exec+0x3d4>
      goto bad;
80100fa4:	90                   	nop
80100fa5:	eb 01                	jmp    80100fa8 <exec+0x3d4>
    goto bad;
80100fa7:	90                   	nop

 bad:
  if(pgdir)
80100fa8:	83 7d d4 00          	cmpl   $0x0,-0x2c(%ebp)
80100fac:	74 0e                	je     80100fbc <exec+0x3e8>
    freevm(pgdir);
80100fae:	83 ec 0c             	sub    $0xc,%esp
80100fb1:	ff 75 d4             	pushl  -0x2c(%ebp)
80100fb4:	e8 9b 77 00 00       	call   80108754 <freevm>
80100fb9:	83 c4 10             	add    $0x10,%esp
  if(ip){
80100fbc:	83 7d d8 00          	cmpl   $0x0,-0x28(%ebp)
80100fc0:	74 13                	je     80100fd5 <exec+0x401>
    iunlockput(ip);
80100fc2:	83 ec 0c             	sub    $0xc,%esp
80100fc5:	ff 75 d8             	pushl  -0x28(%ebp)
80100fc8:	e8 10 0d 00 00       	call   80101cdd <iunlockput>
80100fcd:	83 c4 10             	add    $0x10,%esp
    end_op();
80100fd0:	e8 72 27 00 00       	call   80103747 <end_op>
  }
  return -1;
80100fd5:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80100fda:	c9                   	leave  
80100fdb:	c3                   	ret    

80100fdc <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
80100fdc:	f3 0f 1e fb          	endbr32 
80100fe0:	55                   	push   %ebp
80100fe1:	89 e5                	mov    %esp,%ebp
80100fe3:	83 ec 08             	sub    $0x8,%esp
  initlock(&ftable.lock, "ftable");
80100fe6:	83 ec 08             	sub    $0x8,%esp
80100fe9:	68 c2 8a 10 80       	push   $0x80108ac2
80100fee:	68 40 18 11 80       	push   $0x80111840
80100ff3:	e8 8a 42 00 00       	call   80105282 <initlock>
80100ff8:	83 c4 10             	add    $0x10,%esp
}
80100ffb:	90                   	nop
80100ffc:	c9                   	leave  
80100ffd:	c3                   	ret    

80100ffe <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
80100ffe:	f3 0f 1e fb          	endbr32 
80101002:	55                   	push   %ebp
80101003:	89 e5                	mov    %esp,%ebp
80101005:	83 ec 18             	sub    $0x18,%esp
  struct file *f;

  acquire(&ftable.lock);
80101008:	83 ec 0c             	sub    $0xc,%esp
8010100b:	68 40 18 11 80       	push   $0x80111840
80101010:	e8 93 42 00 00       	call   801052a8 <acquire>
80101015:	83 c4 10             	add    $0x10,%esp
  for(f = ftable.file; f < ftable.file + NFILE; f++){
80101018:	c7 45 f4 74 18 11 80 	movl   $0x80111874,-0xc(%ebp)
8010101f:	eb 2d                	jmp    8010104e <filealloc+0x50>
    if(f->ref == 0){
80101021:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101024:	8b 40 04             	mov    0x4(%eax),%eax
80101027:	85 c0                	test   %eax,%eax
80101029:	75 1f                	jne    8010104a <filealloc+0x4c>
      f->ref = 1;
8010102b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010102e:	c7 40 04 01 00 00 00 	movl   $0x1,0x4(%eax)
      release(&ftable.lock);
80101035:	83 ec 0c             	sub    $0xc,%esp
80101038:	68 40 18 11 80       	push   $0x80111840
8010103d:	e8 d1 42 00 00       	call   80105313 <release>
80101042:	83 c4 10             	add    $0x10,%esp
      return f;
80101045:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101048:	eb 23                	jmp    8010106d <filealloc+0x6f>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
8010104a:	83 45 f4 18          	addl   $0x18,-0xc(%ebp)
8010104e:	b8 d4 21 11 80       	mov    $0x801121d4,%eax
80101053:	39 45 f4             	cmp    %eax,-0xc(%ebp)
80101056:	72 c9                	jb     80101021 <filealloc+0x23>
    }
  }
  release(&ftable.lock);
80101058:	83 ec 0c             	sub    $0xc,%esp
8010105b:	68 40 18 11 80       	push   $0x80111840
80101060:	e8 ae 42 00 00       	call   80105313 <release>
80101065:	83 c4 10             	add    $0x10,%esp
  return 0;
80101068:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010106d:	c9                   	leave  
8010106e:	c3                   	ret    

8010106f <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
8010106f:	f3 0f 1e fb          	endbr32 
80101073:	55                   	push   %ebp
80101074:	89 e5                	mov    %esp,%ebp
80101076:	83 ec 08             	sub    $0x8,%esp
  acquire(&ftable.lock);
80101079:	83 ec 0c             	sub    $0xc,%esp
8010107c:	68 40 18 11 80       	push   $0x80111840
80101081:	e8 22 42 00 00       	call   801052a8 <acquire>
80101086:	83 c4 10             	add    $0x10,%esp
  if(f->ref < 1)
80101089:	8b 45 08             	mov    0x8(%ebp),%eax
8010108c:	8b 40 04             	mov    0x4(%eax),%eax
8010108f:	85 c0                	test   %eax,%eax
80101091:	7f 0d                	jg     801010a0 <filedup+0x31>
    panic("filedup");
80101093:	83 ec 0c             	sub    $0xc,%esp
80101096:	68 c9 8a 10 80       	push   $0x80108ac9
8010109b:	e8 f7 f4 ff ff       	call   80100597 <panic>
  f->ref++;
801010a0:	8b 45 08             	mov    0x8(%ebp),%eax
801010a3:	8b 40 04             	mov    0x4(%eax),%eax
801010a6:	8d 50 01             	lea    0x1(%eax),%edx
801010a9:	8b 45 08             	mov    0x8(%ebp),%eax
801010ac:	89 50 04             	mov    %edx,0x4(%eax)
  release(&ftable.lock);
801010af:	83 ec 0c             	sub    $0xc,%esp
801010b2:	68 40 18 11 80       	push   $0x80111840
801010b7:	e8 57 42 00 00       	call   80105313 <release>
801010bc:	83 c4 10             	add    $0x10,%esp
  return f;
801010bf:	8b 45 08             	mov    0x8(%ebp),%eax
}
801010c2:	c9                   	leave  
801010c3:	c3                   	ret    

801010c4 <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
801010c4:	f3 0f 1e fb          	endbr32 
801010c8:	55                   	push   %ebp
801010c9:	89 e5                	mov    %esp,%ebp
801010cb:	83 ec 28             	sub    $0x28,%esp
  struct file ff;

  acquire(&ftable.lock);
801010ce:	83 ec 0c             	sub    $0xc,%esp
801010d1:	68 40 18 11 80       	push   $0x80111840
801010d6:	e8 cd 41 00 00       	call   801052a8 <acquire>
801010db:	83 c4 10             	add    $0x10,%esp
  if(f->ref < 1)
801010de:	8b 45 08             	mov    0x8(%ebp),%eax
801010e1:	8b 40 04             	mov    0x4(%eax),%eax
801010e4:	85 c0                	test   %eax,%eax
801010e6:	7f 0d                	jg     801010f5 <fileclose+0x31>
    panic("fileclose");
801010e8:	83 ec 0c             	sub    $0xc,%esp
801010eb:	68 d1 8a 10 80       	push   $0x80108ad1
801010f0:	e8 a2 f4 ff ff       	call   80100597 <panic>
  if(--f->ref > 0){
801010f5:	8b 45 08             	mov    0x8(%ebp),%eax
801010f8:	8b 40 04             	mov    0x4(%eax),%eax
801010fb:	8d 50 ff             	lea    -0x1(%eax),%edx
801010fe:	8b 45 08             	mov    0x8(%ebp),%eax
80101101:	89 50 04             	mov    %edx,0x4(%eax)
80101104:	8b 45 08             	mov    0x8(%ebp),%eax
80101107:	8b 40 04             	mov    0x4(%eax),%eax
8010110a:	85 c0                	test   %eax,%eax
8010110c:	7e 15                	jle    80101123 <fileclose+0x5f>
    release(&ftable.lock);
8010110e:	83 ec 0c             	sub    $0xc,%esp
80101111:	68 40 18 11 80       	push   $0x80111840
80101116:	e8 f8 41 00 00       	call   80105313 <release>
8010111b:	83 c4 10             	add    $0x10,%esp
8010111e:	e9 8b 00 00 00       	jmp    801011ae <fileclose+0xea>
    return;
  }
  ff = *f;
80101123:	8b 45 08             	mov    0x8(%ebp),%eax
80101126:	8b 10                	mov    (%eax),%edx
80101128:	89 55 e0             	mov    %edx,-0x20(%ebp)
8010112b:	8b 50 04             	mov    0x4(%eax),%edx
8010112e:	89 55 e4             	mov    %edx,-0x1c(%ebp)
80101131:	8b 50 08             	mov    0x8(%eax),%edx
80101134:	89 55 e8             	mov    %edx,-0x18(%ebp)
80101137:	8b 50 0c             	mov    0xc(%eax),%edx
8010113a:	89 55 ec             	mov    %edx,-0x14(%ebp)
8010113d:	8b 50 10             	mov    0x10(%eax),%edx
80101140:	89 55 f0             	mov    %edx,-0x10(%ebp)
80101143:	8b 40 14             	mov    0x14(%eax),%eax
80101146:	89 45 f4             	mov    %eax,-0xc(%ebp)
  f->ref = 0;
80101149:	8b 45 08             	mov    0x8(%ebp),%eax
8010114c:	c7 40 04 00 00 00 00 	movl   $0x0,0x4(%eax)
  f->type = FD_NONE;
80101153:	8b 45 08             	mov    0x8(%ebp),%eax
80101156:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  release(&ftable.lock);
8010115c:	83 ec 0c             	sub    $0xc,%esp
8010115f:	68 40 18 11 80       	push   $0x80111840
80101164:	e8 aa 41 00 00       	call   80105313 <release>
80101169:	83 c4 10             	add    $0x10,%esp
  
  if(ff.type == FD_PIPE)
8010116c:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010116f:	83 f8 01             	cmp    $0x1,%eax
80101172:	75 19                	jne    8010118d <fileclose+0xc9>
    pipeclose(ff.pipe, ff.writable);
80101174:	0f b6 45 e9          	movzbl -0x17(%ebp),%eax
80101178:	0f be d0             	movsbl %al,%edx
8010117b:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010117e:	83 ec 08             	sub    $0x8,%esp
80101181:	52                   	push   %edx
80101182:	50                   	push   %eax
80101183:	e8 df 31 00 00       	call   80104367 <pipeclose>
80101188:	83 c4 10             	add    $0x10,%esp
8010118b:	eb 21                	jmp    801011ae <fileclose+0xea>
  else if(ff.type == FD_INODE){
8010118d:	8b 45 e0             	mov    -0x20(%ebp),%eax
80101190:	83 f8 02             	cmp    $0x2,%eax
80101193:	75 19                	jne    801011ae <fileclose+0xea>
    begin_op();
80101195:	e8 1d 25 00 00       	call   801036b7 <begin_op>
    iput(ff.ip);
8010119a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010119d:	83 ec 0c             	sub    $0xc,%esp
801011a0:	50                   	push   %eax
801011a1:	e8 43 0a 00 00       	call   80101be9 <iput>
801011a6:	83 c4 10             	add    $0x10,%esp
    end_op();
801011a9:	e8 99 25 00 00       	call   80103747 <end_op>
  }
}
801011ae:	c9                   	leave  
801011af:	c3                   	ret    

801011b0 <filestat>:

// Get metadata about file f.
int
filestat(struct file *f, struct stat *st)
{
801011b0:	f3 0f 1e fb          	endbr32 
801011b4:	55                   	push   %ebp
801011b5:	89 e5                	mov    %esp,%ebp
801011b7:	83 ec 08             	sub    $0x8,%esp
  if(f->type == FD_INODE){
801011ba:	8b 45 08             	mov    0x8(%ebp),%eax
801011bd:	8b 00                	mov    (%eax),%eax
801011bf:	83 f8 02             	cmp    $0x2,%eax
801011c2:	75 40                	jne    80101204 <filestat+0x54>
    ilock(f->ip);
801011c4:	8b 45 08             	mov    0x8(%ebp),%eax
801011c7:	8b 40 10             	mov    0x10(%eax),%eax
801011ca:	83 ec 0c             	sub    $0xc,%esp
801011cd:	50                   	push   %eax
801011ce:	e8 3e 08 00 00       	call   80101a11 <ilock>
801011d3:	83 c4 10             	add    $0x10,%esp
    stati(f->ip, st);
801011d6:	8b 45 08             	mov    0x8(%ebp),%eax
801011d9:	8b 40 10             	mov    0x10(%eax),%eax
801011dc:	83 ec 08             	sub    $0x8,%esp
801011df:	ff 75 0c             	pushl  0xc(%ebp)
801011e2:	50                   	push   %eax
801011e3:	e8 64 0d 00 00       	call   80101f4c <stati>
801011e8:	83 c4 10             	add    $0x10,%esp
    iunlock(f->ip);
801011eb:	8b 45 08             	mov    0x8(%ebp),%eax
801011ee:	8b 40 10             	mov    0x10(%eax),%eax
801011f1:	83 ec 0c             	sub    $0xc,%esp
801011f4:	50                   	push   %eax
801011f5:	e8 79 09 00 00       	call   80101b73 <iunlock>
801011fa:	83 c4 10             	add    $0x10,%esp
    return 0;
801011fd:	b8 00 00 00 00       	mov    $0x0,%eax
80101202:	eb 05                	jmp    80101209 <filestat+0x59>
  }
  return -1;
80101204:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80101209:	c9                   	leave  
8010120a:	c3                   	ret    

8010120b <fileread>:

// Read from file f.
int
fileread(struct file *f, char *addr, int n)
{
8010120b:	f3 0f 1e fb          	endbr32 
8010120f:	55                   	push   %ebp
80101210:	89 e5                	mov    %esp,%ebp
80101212:	83 ec 18             	sub    $0x18,%esp
  int r;

  if(f->readable == 0)
80101215:	8b 45 08             	mov    0x8(%ebp),%eax
80101218:	0f b6 40 08          	movzbl 0x8(%eax),%eax
8010121c:	84 c0                	test   %al,%al
8010121e:	75 0a                	jne    8010122a <fileread+0x1f>
    return -1;
80101220:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80101225:	e9 9b 00 00 00       	jmp    801012c5 <fileread+0xba>
  if(f->type == FD_PIPE)
8010122a:	8b 45 08             	mov    0x8(%ebp),%eax
8010122d:	8b 00                	mov    (%eax),%eax
8010122f:	83 f8 01             	cmp    $0x1,%eax
80101232:	75 1a                	jne    8010124e <fileread+0x43>
    return piperead(f->pipe, addr, n);
80101234:	8b 45 08             	mov    0x8(%ebp),%eax
80101237:	8b 40 0c             	mov    0xc(%eax),%eax
8010123a:	83 ec 04             	sub    $0x4,%esp
8010123d:	ff 75 10             	pushl  0x10(%ebp)
80101240:	ff 75 0c             	pushl  0xc(%ebp)
80101243:	50                   	push   %eax
80101244:	e8 d4 32 00 00       	call   8010451d <piperead>
80101249:	83 c4 10             	add    $0x10,%esp
8010124c:	eb 77                	jmp    801012c5 <fileread+0xba>
  if(f->type == FD_INODE){
8010124e:	8b 45 08             	mov    0x8(%ebp),%eax
80101251:	8b 00                	mov    (%eax),%eax
80101253:	83 f8 02             	cmp    $0x2,%eax
80101256:	75 60                	jne    801012b8 <fileread+0xad>
    ilock(f->ip);
80101258:	8b 45 08             	mov    0x8(%ebp),%eax
8010125b:	8b 40 10             	mov    0x10(%eax),%eax
8010125e:	83 ec 0c             	sub    $0xc,%esp
80101261:	50                   	push   %eax
80101262:	e8 aa 07 00 00       	call   80101a11 <ilock>
80101267:	83 c4 10             	add    $0x10,%esp
    if((r = readi(f->ip, addr, f->off, n)) > 0)
8010126a:	8b 4d 10             	mov    0x10(%ebp),%ecx
8010126d:	8b 45 08             	mov    0x8(%ebp),%eax
80101270:	8b 50 14             	mov    0x14(%eax),%edx
80101273:	8b 45 08             	mov    0x8(%ebp),%eax
80101276:	8b 40 10             	mov    0x10(%eax),%eax
80101279:	51                   	push   %ecx
8010127a:	52                   	push   %edx
8010127b:	ff 75 0c             	pushl  0xc(%ebp)
8010127e:	50                   	push   %eax
8010127f:	e8 12 0d 00 00       	call   80101f96 <readi>
80101284:	83 c4 10             	add    $0x10,%esp
80101287:	89 45 f4             	mov    %eax,-0xc(%ebp)
8010128a:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010128e:	7e 11                	jle    801012a1 <fileread+0x96>
      f->off += r;
80101290:	8b 45 08             	mov    0x8(%ebp),%eax
80101293:	8b 50 14             	mov    0x14(%eax),%edx
80101296:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101299:	01 c2                	add    %eax,%edx
8010129b:	8b 45 08             	mov    0x8(%ebp),%eax
8010129e:	89 50 14             	mov    %edx,0x14(%eax)
    iunlock(f->ip);
801012a1:	8b 45 08             	mov    0x8(%ebp),%eax
801012a4:	8b 40 10             	mov    0x10(%eax),%eax
801012a7:	83 ec 0c             	sub    $0xc,%esp
801012aa:	50                   	push   %eax
801012ab:	e8 c3 08 00 00       	call   80101b73 <iunlock>
801012b0:	83 c4 10             	add    $0x10,%esp
    return r;
801012b3:	8b 45 f4             	mov    -0xc(%ebp),%eax
801012b6:	eb 0d                	jmp    801012c5 <fileread+0xba>
  }
  panic("fileread");
801012b8:	83 ec 0c             	sub    $0xc,%esp
801012bb:	68 db 8a 10 80       	push   $0x80108adb
801012c0:	e8 d2 f2 ff ff       	call   80100597 <panic>
}
801012c5:	c9                   	leave  
801012c6:	c3                   	ret    

801012c7 <filewrite>:

//PAGEBREAK!
// Write to file f.
int
filewrite(struct file *f, char *addr, int n)
{
801012c7:	f3 0f 1e fb          	endbr32 
801012cb:	55                   	push   %ebp
801012cc:	89 e5                	mov    %esp,%ebp
801012ce:	53                   	push   %ebx
801012cf:	83 ec 14             	sub    $0x14,%esp
  int r;

  if(f->writable == 0)
801012d2:	8b 45 08             	mov    0x8(%ebp),%eax
801012d5:	0f b6 40 09          	movzbl 0x9(%eax),%eax
801012d9:	84 c0                	test   %al,%al
801012db:	75 0a                	jne    801012e7 <filewrite+0x20>
    return -1;
801012dd:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801012e2:	e9 1b 01 00 00       	jmp    80101402 <filewrite+0x13b>
  if(f->type == FD_PIPE)
801012e7:	8b 45 08             	mov    0x8(%ebp),%eax
801012ea:	8b 00                	mov    (%eax),%eax
801012ec:	83 f8 01             	cmp    $0x1,%eax
801012ef:	75 1d                	jne    8010130e <filewrite+0x47>
    return pipewrite(f->pipe, addr, n);
801012f1:	8b 45 08             	mov    0x8(%ebp),%eax
801012f4:	8b 40 0c             	mov    0xc(%eax),%eax
801012f7:	83 ec 04             	sub    $0x4,%esp
801012fa:	ff 75 10             	pushl  0x10(%ebp)
801012fd:	ff 75 0c             	pushl  0xc(%ebp)
80101300:	50                   	push   %eax
80101301:	e8 10 31 00 00       	call   80104416 <pipewrite>
80101306:	83 c4 10             	add    $0x10,%esp
80101309:	e9 f4 00 00 00       	jmp    80101402 <filewrite+0x13b>
  if(f->type == FD_INODE){
8010130e:	8b 45 08             	mov    0x8(%ebp),%eax
80101311:	8b 00                	mov    (%eax),%eax
80101313:	83 f8 02             	cmp    $0x2,%eax
80101316:	0f 85 d9 00 00 00    	jne    801013f5 <filewrite+0x12e>
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    // this really belongs lower down, since writei()
    // might be writing a device like the console.
    int max = ((LOGSIZE-1-1-2) / 2) * 512;
8010131c:	c7 45 ec 00 1a 00 00 	movl   $0x1a00,-0x14(%ebp)
    int i = 0;
80101323:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
    while(i < n){
8010132a:	e9 a3 00 00 00       	jmp    801013d2 <filewrite+0x10b>
      int n1 = n - i;
8010132f:	8b 45 10             	mov    0x10(%ebp),%eax
80101332:	2b 45 f4             	sub    -0xc(%ebp),%eax
80101335:	89 45 f0             	mov    %eax,-0x10(%ebp)
      if(n1 > max)
80101338:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010133b:	3b 45 ec             	cmp    -0x14(%ebp),%eax
8010133e:	7e 06                	jle    80101346 <filewrite+0x7f>
        n1 = max;
80101340:	8b 45 ec             	mov    -0x14(%ebp),%eax
80101343:	89 45 f0             	mov    %eax,-0x10(%ebp)

      begin_op();
80101346:	e8 6c 23 00 00       	call   801036b7 <begin_op>
      ilock(f->ip);
8010134b:	8b 45 08             	mov    0x8(%ebp),%eax
8010134e:	8b 40 10             	mov    0x10(%eax),%eax
80101351:	83 ec 0c             	sub    $0xc,%esp
80101354:	50                   	push   %eax
80101355:	e8 b7 06 00 00       	call   80101a11 <ilock>
8010135a:	83 c4 10             	add    $0x10,%esp
      if ((r = writei(f->ip, addr + i, f->off, n1)) > 0)
8010135d:	8b 4d f0             	mov    -0x10(%ebp),%ecx
80101360:	8b 45 08             	mov    0x8(%ebp),%eax
80101363:	8b 50 14             	mov    0x14(%eax),%edx
80101366:	8b 5d f4             	mov    -0xc(%ebp),%ebx
80101369:	8b 45 0c             	mov    0xc(%ebp),%eax
8010136c:	01 c3                	add    %eax,%ebx
8010136e:	8b 45 08             	mov    0x8(%ebp),%eax
80101371:	8b 40 10             	mov    0x10(%eax),%eax
80101374:	51                   	push   %ecx
80101375:	52                   	push   %edx
80101376:	53                   	push   %ebx
80101377:	50                   	push   %eax
80101378:	e8 72 0d 00 00       	call   801020ef <writei>
8010137d:	83 c4 10             	add    $0x10,%esp
80101380:	89 45 e8             	mov    %eax,-0x18(%ebp)
80101383:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
80101387:	7e 11                	jle    8010139a <filewrite+0xd3>
        f->off += r;
80101389:	8b 45 08             	mov    0x8(%ebp),%eax
8010138c:	8b 50 14             	mov    0x14(%eax),%edx
8010138f:	8b 45 e8             	mov    -0x18(%ebp),%eax
80101392:	01 c2                	add    %eax,%edx
80101394:	8b 45 08             	mov    0x8(%ebp),%eax
80101397:	89 50 14             	mov    %edx,0x14(%eax)
      iunlock(f->ip);
8010139a:	8b 45 08             	mov    0x8(%ebp),%eax
8010139d:	8b 40 10             	mov    0x10(%eax),%eax
801013a0:	83 ec 0c             	sub    $0xc,%esp
801013a3:	50                   	push   %eax
801013a4:	e8 ca 07 00 00       	call   80101b73 <iunlock>
801013a9:	83 c4 10             	add    $0x10,%esp
      end_op();
801013ac:	e8 96 23 00 00       	call   80103747 <end_op>

      if(r < 0)
801013b1:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
801013b5:	78 29                	js     801013e0 <filewrite+0x119>
        break;
      if(r != n1)
801013b7:	8b 45 e8             	mov    -0x18(%ebp),%eax
801013ba:	3b 45 f0             	cmp    -0x10(%ebp),%eax
801013bd:	74 0d                	je     801013cc <filewrite+0x105>
        panic("short filewrite");
801013bf:	83 ec 0c             	sub    $0xc,%esp
801013c2:	68 e4 8a 10 80       	push   $0x80108ae4
801013c7:	e8 cb f1 ff ff       	call   80100597 <panic>
      i += r;
801013cc:	8b 45 e8             	mov    -0x18(%ebp),%eax
801013cf:	01 45 f4             	add    %eax,-0xc(%ebp)
    while(i < n){
801013d2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801013d5:	3b 45 10             	cmp    0x10(%ebp),%eax
801013d8:	0f 8c 51 ff ff ff    	jl     8010132f <filewrite+0x68>
801013de:	eb 01                	jmp    801013e1 <filewrite+0x11a>
        break;
801013e0:	90                   	nop
    }
    return i == n ? n : -1;
801013e1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801013e4:	3b 45 10             	cmp    0x10(%ebp),%eax
801013e7:	75 05                	jne    801013ee <filewrite+0x127>
801013e9:	8b 45 10             	mov    0x10(%ebp),%eax
801013ec:	eb 14                	jmp    80101402 <filewrite+0x13b>
801013ee:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801013f3:	eb 0d                	jmp    80101402 <filewrite+0x13b>
  }
  panic("filewrite");
801013f5:	83 ec 0c             	sub    $0xc,%esp
801013f8:	68 f4 8a 10 80       	push   $0x80108af4
801013fd:	e8 95 f1 ff ff       	call   80100597 <panic>
}
80101402:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80101405:	c9                   	leave  
80101406:	c3                   	ret    

80101407 <readsb>:
struct superblock sb;   // there should be one per dev, but we run with one dev

// Read the super block.
void
readsb(int dev, struct superblock *sb)
{
80101407:	f3 0f 1e fb          	endbr32 
8010140b:	55                   	push   %ebp
8010140c:	89 e5                	mov    %esp,%ebp
8010140e:	83 ec 18             	sub    $0x18,%esp
  struct buf *bp;
  
  bp = bread(dev, 1);
80101411:	8b 45 08             	mov    0x8(%ebp),%eax
80101414:	83 ec 08             	sub    $0x8,%esp
80101417:	6a 01                	push   $0x1
80101419:	50                   	push   %eax
8010141a:	e8 a0 ed ff ff       	call   801001bf <bread>
8010141f:	83 c4 10             	add    $0x10,%esp
80101422:	89 45 f4             	mov    %eax,-0xc(%ebp)
  memmove(sb, bp->data, sizeof(*sb));
80101425:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101428:	83 c0 18             	add    $0x18,%eax
8010142b:	83 ec 04             	sub    $0x4,%esp
8010142e:	6a 1c                	push   $0x1c
80101430:	50                   	push   %eax
80101431:	ff 75 0c             	pushl  0xc(%ebp)
80101434:	e8 b2 41 00 00       	call   801055eb <memmove>
80101439:	83 c4 10             	add    $0x10,%esp
  brelse(bp);
8010143c:	83 ec 0c             	sub    $0xc,%esp
8010143f:	ff 75 f4             	pushl  -0xc(%ebp)
80101442:	e8 f8 ed ff ff       	call   8010023f <brelse>
80101447:	83 c4 10             	add    $0x10,%esp
}
8010144a:	90                   	nop
8010144b:	c9                   	leave  
8010144c:	c3                   	ret    

8010144d <bzero>:

// Zero a block.
static void
bzero(int dev, int bno)
{
8010144d:	f3 0f 1e fb          	endbr32 
80101451:	55                   	push   %ebp
80101452:	89 e5                	mov    %esp,%ebp
80101454:	83 ec 18             	sub    $0x18,%esp
  struct buf *bp;
  
  bp = bread(dev, bno);
80101457:	8b 55 0c             	mov    0xc(%ebp),%edx
8010145a:	8b 45 08             	mov    0x8(%ebp),%eax
8010145d:	83 ec 08             	sub    $0x8,%esp
80101460:	52                   	push   %edx
80101461:	50                   	push   %eax
80101462:	e8 58 ed ff ff       	call   801001bf <bread>
80101467:	83 c4 10             	add    $0x10,%esp
8010146a:	89 45 f4             	mov    %eax,-0xc(%ebp)
  memset(bp->data, 0, BSIZE);
8010146d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101470:	83 c0 18             	add    $0x18,%eax
80101473:	83 ec 04             	sub    $0x4,%esp
80101476:	68 00 02 00 00       	push   $0x200
8010147b:	6a 00                	push   $0x0
8010147d:	50                   	push   %eax
8010147e:	e8 a1 40 00 00       	call   80105524 <memset>
80101483:	83 c4 10             	add    $0x10,%esp
  log_write(bp);
80101486:	83 ec 0c             	sub    $0xc,%esp
80101489:	ff 75 f4             	pushl  -0xc(%ebp)
8010148c:	e8 6f 24 00 00       	call   80103900 <log_write>
80101491:	83 c4 10             	add    $0x10,%esp
  brelse(bp);
80101494:	83 ec 0c             	sub    $0xc,%esp
80101497:	ff 75 f4             	pushl  -0xc(%ebp)
8010149a:	e8 a0 ed ff ff       	call   8010023f <brelse>
8010149f:	83 c4 10             	add    $0x10,%esp
}
801014a2:	90                   	nop
801014a3:	c9                   	leave  
801014a4:	c3                   	ret    

801014a5 <balloc>:
// Blocks. 

// Allocate a zeroed disk block.
static uint
balloc(uint dev)
{
801014a5:	f3 0f 1e fb          	endbr32 
801014a9:	55                   	push   %ebp
801014aa:	89 e5                	mov    %esp,%ebp
801014ac:	83 ec 18             	sub    $0x18,%esp
  int b, bi, m;
  struct buf *bp;

  bp = 0;
801014af:	c7 45 ec 00 00 00 00 	movl   $0x0,-0x14(%ebp)
  for(b = 0; b < sb.size; b += BPB){
801014b6:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801014bd:	e9 13 01 00 00       	jmp    801015d5 <balloc+0x130>
    bp = bread(dev, BBLOCK(b, sb));
801014c2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801014c5:	8d 90 ff 0f 00 00    	lea    0xfff(%eax),%edx
801014cb:	85 c0                	test   %eax,%eax
801014cd:	0f 48 c2             	cmovs  %edx,%eax
801014d0:	c1 f8 0c             	sar    $0xc,%eax
801014d3:	89 c2                	mov    %eax,%edx
801014d5:	a1 58 22 11 80       	mov    0x80112258,%eax
801014da:	01 d0                	add    %edx,%eax
801014dc:	83 ec 08             	sub    $0x8,%esp
801014df:	50                   	push   %eax
801014e0:	ff 75 08             	pushl  0x8(%ebp)
801014e3:	e8 d7 ec ff ff       	call   801001bf <bread>
801014e8:	83 c4 10             	add    $0x10,%esp
801014eb:	89 45 ec             	mov    %eax,-0x14(%ebp)
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
801014ee:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
801014f5:	e9 a6 00 00 00       	jmp    801015a0 <balloc+0xfb>
      m = 1 << (bi % 8);
801014fa:	8b 45 f0             	mov    -0x10(%ebp),%eax
801014fd:	99                   	cltd   
801014fe:	c1 ea 1d             	shr    $0x1d,%edx
80101501:	01 d0                	add    %edx,%eax
80101503:	83 e0 07             	and    $0x7,%eax
80101506:	29 d0                	sub    %edx,%eax
80101508:	ba 01 00 00 00       	mov    $0x1,%edx
8010150d:	89 c1                	mov    %eax,%ecx
8010150f:	d3 e2                	shl    %cl,%edx
80101511:	89 d0                	mov    %edx,%eax
80101513:	89 45 e8             	mov    %eax,-0x18(%ebp)
      if((bp->data[bi/8] & m) == 0){  // Is block free?
80101516:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101519:	8d 50 07             	lea    0x7(%eax),%edx
8010151c:	85 c0                	test   %eax,%eax
8010151e:	0f 48 c2             	cmovs  %edx,%eax
80101521:	c1 f8 03             	sar    $0x3,%eax
80101524:	89 c2                	mov    %eax,%edx
80101526:	8b 45 ec             	mov    -0x14(%ebp),%eax
80101529:	0f b6 44 10 18       	movzbl 0x18(%eax,%edx,1),%eax
8010152e:	0f b6 c0             	movzbl %al,%eax
80101531:	23 45 e8             	and    -0x18(%ebp),%eax
80101534:	85 c0                	test   %eax,%eax
80101536:	75 64                	jne    8010159c <balloc+0xf7>
        bp->data[bi/8] |= m;  // Mark block in use.
80101538:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010153b:	8d 50 07             	lea    0x7(%eax),%edx
8010153e:	85 c0                	test   %eax,%eax
80101540:	0f 48 c2             	cmovs  %edx,%eax
80101543:	c1 f8 03             	sar    $0x3,%eax
80101546:	8b 55 ec             	mov    -0x14(%ebp),%edx
80101549:	0f b6 54 02 18       	movzbl 0x18(%edx,%eax,1),%edx
8010154e:	89 d1                	mov    %edx,%ecx
80101550:	8b 55 e8             	mov    -0x18(%ebp),%edx
80101553:	09 ca                	or     %ecx,%edx
80101555:	89 d1                	mov    %edx,%ecx
80101557:	8b 55 ec             	mov    -0x14(%ebp),%edx
8010155a:	88 4c 02 18          	mov    %cl,0x18(%edx,%eax,1)
        log_write(bp);
8010155e:	83 ec 0c             	sub    $0xc,%esp
80101561:	ff 75 ec             	pushl  -0x14(%ebp)
80101564:	e8 97 23 00 00       	call   80103900 <log_write>
80101569:	83 c4 10             	add    $0x10,%esp
        brelse(bp);
8010156c:	83 ec 0c             	sub    $0xc,%esp
8010156f:	ff 75 ec             	pushl  -0x14(%ebp)
80101572:	e8 c8 ec ff ff       	call   8010023f <brelse>
80101577:	83 c4 10             	add    $0x10,%esp
        bzero(dev, b + bi);
8010157a:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010157d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101580:	01 c2                	add    %eax,%edx
80101582:	8b 45 08             	mov    0x8(%ebp),%eax
80101585:	83 ec 08             	sub    $0x8,%esp
80101588:	52                   	push   %edx
80101589:	50                   	push   %eax
8010158a:	e8 be fe ff ff       	call   8010144d <bzero>
8010158f:	83 c4 10             	add    $0x10,%esp
        return b + bi;
80101592:	8b 55 f4             	mov    -0xc(%ebp),%edx
80101595:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101598:	01 d0                	add    %edx,%eax
8010159a:	eb 57                	jmp    801015f3 <balloc+0x14e>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
8010159c:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
801015a0:	81 7d f0 ff 0f 00 00 	cmpl   $0xfff,-0x10(%ebp)
801015a7:	7f 17                	jg     801015c0 <balloc+0x11b>
801015a9:	8b 55 f4             	mov    -0xc(%ebp),%edx
801015ac:	8b 45 f0             	mov    -0x10(%ebp),%eax
801015af:	01 d0                	add    %edx,%eax
801015b1:	89 c2                	mov    %eax,%edx
801015b3:	a1 40 22 11 80       	mov    0x80112240,%eax
801015b8:	39 c2                	cmp    %eax,%edx
801015ba:	0f 82 3a ff ff ff    	jb     801014fa <balloc+0x55>
      }
    }
    brelse(bp);
801015c0:	83 ec 0c             	sub    $0xc,%esp
801015c3:	ff 75 ec             	pushl  -0x14(%ebp)
801015c6:	e8 74 ec ff ff       	call   8010023f <brelse>
801015cb:	83 c4 10             	add    $0x10,%esp
  for(b = 0; b < sb.size; b += BPB){
801015ce:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
801015d5:	8b 15 40 22 11 80    	mov    0x80112240,%edx
801015db:	8b 45 f4             	mov    -0xc(%ebp),%eax
801015de:	39 c2                	cmp    %eax,%edx
801015e0:	0f 87 dc fe ff ff    	ja     801014c2 <balloc+0x1d>
  }
  panic("balloc: out of blocks");
801015e6:	83 ec 0c             	sub    $0xc,%esp
801015e9:	68 00 8b 10 80       	push   $0x80108b00
801015ee:	e8 a4 ef ff ff       	call   80100597 <panic>
}
801015f3:	c9                   	leave  
801015f4:	c3                   	ret    

801015f5 <bfree>:

// Free a disk block.
static void
bfree(int dev, uint b)
{
801015f5:	f3 0f 1e fb          	endbr32 
801015f9:	55                   	push   %ebp
801015fa:	89 e5                	mov    %esp,%ebp
801015fc:	83 ec 18             	sub    $0x18,%esp
  struct buf *bp;
  int bi, m;

  readsb(dev, &sb);
801015ff:	83 ec 08             	sub    $0x8,%esp
80101602:	68 40 22 11 80       	push   $0x80112240
80101607:	ff 75 08             	pushl  0x8(%ebp)
8010160a:	e8 f8 fd ff ff       	call   80101407 <readsb>
8010160f:	83 c4 10             	add    $0x10,%esp
  bp = bread(dev, BBLOCK(b, sb));
80101612:	8b 45 0c             	mov    0xc(%ebp),%eax
80101615:	c1 e8 0c             	shr    $0xc,%eax
80101618:	89 c2                	mov    %eax,%edx
8010161a:	a1 58 22 11 80       	mov    0x80112258,%eax
8010161f:	01 c2                	add    %eax,%edx
80101621:	8b 45 08             	mov    0x8(%ebp),%eax
80101624:	83 ec 08             	sub    $0x8,%esp
80101627:	52                   	push   %edx
80101628:	50                   	push   %eax
80101629:	e8 91 eb ff ff       	call   801001bf <bread>
8010162e:	83 c4 10             	add    $0x10,%esp
80101631:	89 45 f4             	mov    %eax,-0xc(%ebp)
  bi = b % BPB;
80101634:	8b 45 0c             	mov    0xc(%ebp),%eax
80101637:	25 ff 0f 00 00       	and    $0xfff,%eax
8010163c:	89 45 f0             	mov    %eax,-0x10(%ebp)
  m = 1 << (bi % 8);
8010163f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101642:	99                   	cltd   
80101643:	c1 ea 1d             	shr    $0x1d,%edx
80101646:	01 d0                	add    %edx,%eax
80101648:	83 e0 07             	and    $0x7,%eax
8010164b:	29 d0                	sub    %edx,%eax
8010164d:	ba 01 00 00 00       	mov    $0x1,%edx
80101652:	89 c1                	mov    %eax,%ecx
80101654:	d3 e2                	shl    %cl,%edx
80101656:	89 d0                	mov    %edx,%eax
80101658:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if((bp->data[bi/8] & m) == 0)
8010165b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010165e:	8d 50 07             	lea    0x7(%eax),%edx
80101661:	85 c0                	test   %eax,%eax
80101663:	0f 48 c2             	cmovs  %edx,%eax
80101666:	c1 f8 03             	sar    $0x3,%eax
80101669:	89 c2                	mov    %eax,%edx
8010166b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010166e:	0f b6 44 10 18       	movzbl 0x18(%eax,%edx,1),%eax
80101673:	0f b6 c0             	movzbl %al,%eax
80101676:	23 45 ec             	and    -0x14(%ebp),%eax
80101679:	85 c0                	test   %eax,%eax
8010167b:	75 0d                	jne    8010168a <bfree+0x95>
    panic("freeing free block");
8010167d:	83 ec 0c             	sub    $0xc,%esp
80101680:	68 16 8b 10 80       	push   $0x80108b16
80101685:	e8 0d ef ff ff       	call   80100597 <panic>
  bp->data[bi/8] &= ~m;
8010168a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010168d:	8d 50 07             	lea    0x7(%eax),%edx
80101690:	85 c0                	test   %eax,%eax
80101692:	0f 48 c2             	cmovs  %edx,%eax
80101695:	c1 f8 03             	sar    $0x3,%eax
80101698:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010169b:	0f b6 54 02 18       	movzbl 0x18(%edx,%eax,1),%edx
801016a0:	89 d1                	mov    %edx,%ecx
801016a2:	8b 55 ec             	mov    -0x14(%ebp),%edx
801016a5:	f7 d2                	not    %edx
801016a7:	21 ca                	and    %ecx,%edx
801016a9:	89 d1                	mov    %edx,%ecx
801016ab:	8b 55 f4             	mov    -0xc(%ebp),%edx
801016ae:	88 4c 02 18          	mov    %cl,0x18(%edx,%eax,1)
  log_write(bp);
801016b2:	83 ec 0c             	sub    $0xc,%esp
801016b5:	ff 75 f4             	pushl  -0xc(%ebp)
801016b8:	e8 43 22 00 00       	call   80103900 <log_write>
801016bd:	83 c4 10             	add    $0x10,%esp
  brelse(bp);
801016c0:	83 ec 0c             	sub    $0xc,%esp
801016c3:	ff 75 f4             	pushl  -0xc(%ebp)
801016c6:	e8 74 eb ff ff       	call   8010023f <brelse>
801016cb:	83 c4 10             	add    $0x10,%esp
}
801016ce:	90                   	nop
801016cf:	c9                   	leave  
801016d0:	c3                   	ret    

801016d1 <iinit>:
  struct inode inode[NINODE];
} icache;

void
iinit(int dev)
{
801016d1:	f3 0f 1e fb          	endbr32 
801016d5:	55                   	push   %ebp
801016d6:	89 e5                	mov    %esp,%ebp
801016d8:	57                   	push   %edi
801016d9:	56                   	push   %esi
801016da:	53                   	push   %ebx
801016db:	83 ec 1c             	sub    $0x1c,%esp
  initlock(&icache.lock, "icache");
801016de:	83 ec 08             	sub    $0x8,%esp
801016e1:	68 29 8b 10 80       	push   $0x80108b29
801016e6:	68 60 22 11 80       	push   $0x80112260
801016eb:	e8 92 3b 00 00       	call   80105282 <initlock>
801016f0:	83 c4 10             	add    $0x10,%esp
  readsb(dev, &sb);
801016f3:	83 ec 08             	sub    $0x8,%esp
801016f6:	68 40 22 11 80       	push   $0x80112240
801016fb:	ff 75 08             	pushl  0x8(%ebp)
801016fe:	e8 04 fd ff ff       	call   80101407 <readsb>
80101703:	83 c4 10             	add    $0x10,%esp
  cprintf("sb: size %d nblocks %d ninodes %d nlog %d logstart %d inodestart %d bmap start %d\n", sb.size,
80101706:	a1 58 22 11 80       	mov    0x80112258,%eax
8010170b:	89 45 e4             	mov    %eax,-0x1c(%ebp)
8010170e:	8b 3d 54 22 11 80    	mov    0x80112254,%edi
80101714:	8b 35 50 22 11 80    	mov    0x80112250,%esi
8010171a:	8b 1d 4c 22 11 80    	mov    0x8011224c,%ebx
80101720:	8b 0d 48 22 11 80    	mov    0x80112248,%ecx
80101726:	8b 15 44 22 11 80    	mov    0x80112244,%edx
8010172c:	a1 40 22 11 80       	mov    0x80112240,%eax
80101731:	ff 75 e4             	pushl  -0x1c(%ebp)
80101734:	57                   	push   %edi
80101735:	56                   	push   %esi
80101736:	53                   	push   %ebx
80101737:	51                   	push   %ecx
80101738:	52                   	push   %edx
80101739:	50                   	push   %eax
8010173a:	68 30 8b 10 80       	push   $0x80108b30
8010173f:	e8 9a ec ff ff       	call   801003de <cprintf>
80101744:	83 c4 20             	add    $0x20,%esp
          sb.nblocks, sb.ninodes, sb.nlog, sb.logstart, sb.inodestart, sb.bmapstart);
}
80101747:	90                   	nop
80101748:	8d 65 f4             	lea    -0xc(%ebp),%esp
8010174b:	5b                   	pop    %ebx
8010174c:	5e                   	pop    %esi
8010174d:	5f                   	pop    %edi
8010174e:	5d                   	pop    %ebp
8010174f:	c3                   	ret    

80101750 <ialloc>:
//PAGEBREAK!
// Allocate a new inode with the given type on device dev.
// A free inode has a type of zero.
struct inode*
ialloc(uint dev, short type)
{
80101750:	f3 0f 1e fb          	endbr32 
80101754:	55                   	push   %ebp
80101755:	89 e5                	mov    %esp,%ebp
80101757:	83 ec 28             	sub    $0x28,%esp
8010175a:	8b 45 0c             	mov    0xc(%ebp),%eax
8010175d:	66 89 45 e4          	mov    %ax,-0x1c(%ebp)
  int inum;
  struct buf *bp;
  struct dinode *dip;

  for(inum = 1; inum < sb.ninodes; inum++){
80101761:	c7 45 f4 01 00 00 00 	movl   $0x1,-0xc(%ebp)
80101768:	e9 9e 00 00 00       	jmp    8010180b <ialloc+0xbb>
    bp = bread(dev, IBLOCK(inum, sb));
8010176d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101770:	c1 e8 03             	shr    $0x3,%eax
80101773:	89 c2                	mov    %eax,%edx
80101775:	a1 54 22 11 80       	mov    0x80112254,%eax
8010177a:	01 d0                	add    %edx,%eax
8010177c:	83 ec 08             	sub    $0x8,%esp
8010177f:	50                   	push   %eax
80101780:	ff 75 08             	pushl  0x8(%ebp)
80101783:	e8 37 ea ff ff       	call   801001bf <bread>
80101788:	83 c4 10             	add    $0x10,%esp
8010178b:	89 45 f0             	mov    %eax,-0x10(%ebp)
    dip = (struct dinode*)bp->data + inum%IPB;
8010178e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101791:	8d 50 18             	lea    0x18(%eax),%edx
80101794:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101797:	83 e0 07             	and    $0x7,%eax
8010179a:	c1 e0 06             	shl    $0x6,%eax
8010179d:	01 d0                	add    %edx,%eax
8010179f:	89 45 ec             	mov    %eax,-0x14(%ebp)
    if(dip->type == 0){  // a free inode
801017a2:	8b 45 ec             	mov    -0x14(%ebp),%eax
801017a5:	0f b7 00             	movzwl (%eax),%eax
801017a8:	66 85 c0             	test   %ax,%ax
801017ab:	75 4c                	jne    801017f9 <ialloc+0xa9>
      memset(dip, 0, sizeof(*dip));
801017ad:	83 ec 04             	sub    $0x4,%esp
801017b0:	6a 40                	push   $0x40
801017b2:	6a 00                	push   $0x0
801017b4:	ff 75 ec             	pushl  -0x14(%ebp)
801017b7:	e8 68 3d 00 00       	call   80105524 <memset>
801017bc:	83 c4 10             	add    $0x10,%esp
      dip->type = type;
801017bf:	8b 45 ec             	mov    -0x14(%ebp),%eax
801017c2:	0f b7 55 e4          	movzwl -0x1c(%ebp),%edx
801017c6:	66 89 10             	mov    %dx,(%eax)
      log_write(bp);   // mark it allocated on the disk
801017c9:	83 ec 0c             	sub    $0xc,%esp
801017cc:	ff 75 f0             	pushl  -0x10(%ebp)
801017cf:	e8 2c 21 00 00       	call   80103900 <log_write>
801017d4:	83 c4 10             	add    $0x10,%esp
      brelse(bp);
801017d7:	83 ec 0c             	sub    $0xc,%esp
801017da:	ff 75 f0             	pushl  -0x10(%ebp)
801017dd:	e8 5d ea ff ff       	call   8010023f <brelse>
801017e2:	83 c4 10             	add    $0x10,%esp
      return iget(dev, inum);
801017e5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801017e8:	83 ec 08             	sub    $0x8,%esp
801017eb:	50                   	push   %eax
801017ec:	ff 75 08             	pushl  0x8(%ebp)
801017ef:	e8 fc 00 00 00       	call   801018f0 <iget>
801017f4:	83 c4 10             	add    $0x10,%esp
801017f7:	eb 30                	jmp    80101829 <ialloc+0xd9>
    }
    brelse(bp);
801017f9:	83 ec 0c             	sub    $0xc,%esp
801017fc:	ff 75 f0             	pushl  -0x10(%ebp)
801017ff:	e8 3b ea ff ff       	call   8010023f <brelse>
80101804:	83 c4 10             	add    $0x10,%esp
  for(inum = 1; inum < sb.ninodes; inum++){
80101807:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010180b:	8b 15 48 22 11 80    	mov    0x80112248,%edx
80101811:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101814:	39 c2                	cmp    %eax,%edx
80101816:	0f 87 51 ff ff ff    	ja     8010176d <ialloc+0x1d>
  }
  panic("ialloc: no inodes");
8010181c:	83 ec 0c             	sub    $0xc,%esp
8010181f:	68 83 8b 10 80       	push   $0x80108b83
80101824:	e8 6e ed ff ff       	call   80100597 <panic>
}
80101829:	c9                   	leave  
8010182a:	c3                   	ret    

8010182b <iupdate>:

// Copy a modified in-memory inode to disk.
void
iupdate(struct inode *ip)
{
8010182b:	f3 0f 1e fb          	endbr32 
8010182f:	55                   	push   %ebp
80101830:	89 e5                	mov    %esp,%ebp
80101832:	83 ec 18             	sub    $0x18,%esp
  struct buf *bp;
  struct dinode *dip;

  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
80101835:	8b 45 08             	mov    0x8(%ebp),%eax
80101838:	8b 40 04             	mov    0x4(%eax),%eax
8010183b:	c1 e8 03             	shr    $0x3,%eax
8010183e:	89 c2                	mov    %eax,%edx
80101840:	a1 54 22 11 80       	mov    0x80112254,%eax
80101845:	01 c2                	add    %eax,%edx
80101847:	8b 45 08             	mov    0x8(%ebp),%eax
8010184a:	8b 00                	mov    (%eax),%eax
8010184c:	83 ec 08             	sub    $0x8,%esp
8010184f:	52                   	push   %edx
80101850:	50                   	push   %eax
80101851:	e8 69 e9 ff ff       	call   801001bf <bread>
80101856:	83 c4 10             	add    $0x10,%esp
80101859:	89 45 f4             	mov    %eax,-0xc(%ebp)
  dip = (struct dinode*)bp->data + ip->inum%IPB;
8010185c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010185f:	8d 50 18             	lea    0x18(%eax),%edx
80101862:	8b 45 08             	mov    0x8(%ebp),%eax
80101865:	8b 40 04             	mov    0x4(%eax),%eax
80101868:	83 e0 07             	and    $0x7,%eax
8010186b:	c1 e0 06             	shl    $0x6,%eax
8010186e:	01 d0                	add    %edx,%eax
80101870:	89 45 f0             	mov    %eax,-0x10(%ebp)
  dip->type = ip->type;
80101873:	8b 45 08             	mov    0x8(%ebp),%eax
80101876:	0f b7 50 10          	movzwl 0x10(%eax),%edx
8010187a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010187d:	66 89 10             	mov    %dx,(%eax)
  dip->major = ip->major;
80101880:	8b 45 08             	mov    0x8(%ebp),%eax
80101883:	0f b7 50 12          	movzwl 0x12(%eax),%edx
80101887:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010188a:	66 89 50 02          	mov    %dx,0x2(%eax)
  dip->minor = ip->minor;
8010188e:	8b 45 08             	mov    0x8(%ebp),%eax
80101891:	0f b7 50 14          	movzwl 0x14(%eax),%edx
80101895:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101898:	66 89 50 04          	mov    %dx,0x4(%eax)
  dip->nlink = ip->nlink;
8010189c:	8b 45 08             	mov    0x8(%ebp),%eax
8010189f:	0f b7 50 16          	movzwl 0x16(%eax),%edx
801018a3:	8b 45 f0             	mov    -0x10(%ebp),%eax
801018a6:	66 89 50 06          	mov    %dx,0x6(%eax)
  dip->size = ip->size;
801018aa:	8b 45 08             	mov    0x8(%ebp),%eax
801018ad:	8b 50 18             	mov    0x18(%eax),%edx
801018b0:	8b 45 f0             	mov    -0x10(%ebp),%eax
801018b3:	89 50 08             	mov    %edx,0x8(%eax)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
801018b6:	8b 45 08             	mov    0x8(%ebp),%eax
801018b9:	8d 50 1c             	lea    0x1c(%eax),%edx
801018bc:	8b 45 f0             	mov    -0x10(%ebp),%eax
801018bf:	83 c0 0c             	add    $0xc,%eax
801018c2:	83 ec 04             	sub    $0x4,%esp
801018c5:	6a 34                	push   $0x34
801018c7:	52                   	push   %edx
801018c8:	50                   	push   %eax
801018c9:	e8 1d 3d 00 00       	call   801055eb <memmove>
801018ce:	83 c4 10             	add    $0x10,%esp
  log_write(bp);
801018d1:	83 ec 0c             	sub    $0xc,%esp
801018d4:	ff 75 f4             	pushl  -0xc(%ebp)
801018d7:	e8 24 20 00 00       	call   80103900 <log_write>
801018dc:	83 c4 10             	add    $0x10,%esp
  brelse(bp);
801018df:	83 ec 0c             	sub    $0xc,%esp
801018e2:	ff 75 f4             	pushl  -0xc(%ebp)
801018e5:	e8 55 e9 ff ff       	call   8010023f <brelse>
801018ea:	83 c4 10             	add    $0x10,%esp
}
801018ed:	90                   	nop
801018ee:	c9                   	leave  
801018ef:	c3                   	ret    

801018f0 <iget>:
// Find the inode with number inum on device dev
// and return the in-memory copy. Does not lock
// the inode and does not read it from disk.
static struct inode*
iget(uint dev, uint inum)
{
801018f0:	f3 0f 1e fb          	endbr32 
801018f4:	55                   	push   %ebp
801018f5:	89 e5                	mov    %esp,%ebp
801018f7:	83 ec 18             	sub    $0x18,%esp
  struct inode *ip, *empty;

  acquire(&icache.lock);
801018fa:	83 ec 0c             	sub    $0xc,%esp
801018fd:	68 60 22 11 80       	push   $0x80112260
80101902:	e8 a1 39 00 00       	call   801052a8 <acquire>
80101907:	83 c4 10             	add    $0x10,%esp

  // Is the inode already cached?
  empty = 0;
8010190a:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
80101911:	c7 45 f4 94 22 11 80 	movl   $0x80112294,-0xc(%ebp)
80101918:	eb 5d                	jmp    80101977 <iget+0x87>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
8010191a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010191d:	8b 40 08             	mov    0x8(%eax),%eax
80101920:	85 c0                	test   %eax,%eax
80101922:	7e 39                	jle    8010195d <iget+0x6d>
80101924:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101927:	8b 00                	mov    (%eax),%eax
80101929:	39 45 08             	cmp    %eax,0x8(%ebp)
8010192c:	75 2f                	jne    8010195d <iget+0x6d>
8010192e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101931:	8b 40 04             	mov    0x4(%eax),%eax
80101934:	39 45 0c             	cmp    %eax,0xc(%ebp)
80101937:	75 24                	jne    8010195d <iget+0x6d>
      ip->ref++;
80101939:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010193c:	8b 40 08             	mov    0x8(%eax),%eax
8010193f:	8d 50 01             	lea    0x1(%eax),%edx
80101942:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101945:	89 50 08             	mov    %edx,0x8(%eax)
      release(&icache.lock);
80101948:	83 ec 0c             	sub    $0xc,%esp
8010194b:	68 60 22 11 80       	push   $0x80112260
80101950:	e8 be 39 00 00       	call   80105313 <release>
80101955:	83 c4 10             	add    $0x10,%esp
      return ip;
80101958:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010195b:	eb 74                	jmp    801019d1 <iget+0xe1>
    }
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
8010195d:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80101961:	75 10                	jne    80101973 <iget+0x83>
80101963:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101966:	8b 40 08             	mov    0x8(%eax),%eax
80101969:	85 c0                	test   %eax,%eax
8010196b:	75 06                	jne    80101973 <iget+0x83>
      empty = ip;
8010196d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101970:	89 45 f0             	mov    %eax,-0x10(%ebp)
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
80101973:	83 45 f4 50          	addl   $0x50,-0xc(%ebp)
80101977:	81 7d f4 34 32 11 80 	cmpl   $0x80113234,-0xc(%ebp)
8010197e:	72 9a                	jb     8010191a <iget+0x2a>
  }

  // Recycle an inode cache entry.
  if(empty == 0)
80101980:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80101984:	75 0d                	jne    80101993 <iget+0xa3>
    panic("iget: no inodes");
80101986:	83 ec 0c             	sub    $0xc,%esp
80101989:	68 95 8b 10 80       	push   $0x80108b95
8010198e:	e8 04 ec ff ff       	call   80100597 <panic>

  ip = empty;
80101993:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101996:	89 45 f4             	mov    %eax,-0xc(%ebp)
  ip->dev = dev;
80101999:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010199c:	8b 55 08             	mov    0x8(%ebp),%edx
8010199f:	89 10                	mov    %edx,(%eax)
  ip->inum = inum;
801019a1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801019a4:	8b 55 0c             	mov    0xc(%ebp),%edx
801019a7:	89 50 04             	mov    %edx,0x4(%eax)
  ip->ref = 1;
801019aa:	8b 45 f4             	mov    -0xc(%ebp),%eax
801019ad:	c7 40 08 01 00 00 00 	movl   $0x1,0x8(%eax)
  ip->flags = 0;
801019b4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801019b7:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
  release(&icache.lock);
801019be:	83 ec 0c             	sub    $0xc,%esp
801019c1:	68 60 22 11 80       	push   $0x80112260
801019c6:	e8 48 39 00 00       	call   80105313 <release>
801019cb:	83 c4 10             	add    $0x10,%esp

  return ip;
801019ce:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
801019d1:	c9                   	leave  
801019d2:	c3                   	ret    

801019d3 <idup>:

// Increment reference count for ip.
// Returns ip to enable ip = idup(ip1) idiom.
struct inode*
idup(struct inode *ip)
{
801019d3:	f3 0f 1e fb          	endbr32 
801019d7:	55                   	push   %ebp
801019d8:	89 e5                	mov    %esp,%ebp
801019da:	83 ec 08             	sub    $0x8,%esp
  acquire(&icache.lock);
801019dd:	83 ec 0c             	sub    $0xc,%esp
801019e0:	68 60 22 11 80       	push   $0x80112260
801019e5:	e8 be 38 00 00       	call   801052a8 <acquire>
801019ea:	83 c4 10             	add    $0x10,%esp
  ip->ref++;
801019ed:	8b 45 08             	mov    0x8(%ebp),%eax
801019f0:	8b 40 08             	mov    0x8(%eax),%eax
801019f3:	8d 50 01             	lea    0x1(%eax),%edx
801019f6:	8b 45 08             	mov    0x8(%ebp),%eax
801019f9:	89 50 08             	mov    %edx,0x8(%eax)
  release(&icache.lock);
801019fc:	83 ec 0c             	sub    $0xc,%esp
801019ff:	68 60 22 11 80       	push   $0x80112260
80101a04:	e8 0a 39 00 00       	call   80105313 <release>
80101a09:	83 c4 10             	add    $0x10,%esp
  return ip;
80101a0c:	8b 45 08             	mov    0x8(%ebp),%eax
}
80101a0f:	c9                   	leave  
80101a10:	c3                   	ret    

80101a11 <ilock>:

// Lock the given inode.
// Reads the inode from disk if necessary.
void
ilock(struct inode *ip)
{
80101a11:	f3 0f 1e fb          	endbr32 
80101a15:	55                   	push   %ebp
80101a16:	89 e5                	mov    %esp,%ebp
80101a18:	83 ec 18             	sub    $0x18,%esp
  struct buf *bp;
  struct dinode *dip;

  if(ip == 0 || ip->ref < 1)
80101a1b:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
80101a1f:	74 0a                	je     80101a2b <ilock+0x1a>
80101a21:	8b 45 08             	mov    0x8(%ebp),%eax
80101a24:	8b 40 08             	mov    0x8(%eax),%eax
80101a27:	85 c0                	test   %eax,%eax
80101a29:	7f 0d                	jg     80101a38 <ilock+0x27>
    panic("ilock");
80101a2b:	83 ec 0c             	sub    $0xc,%esp
80101a2e:	68 a5 8b 10 80       	push   $0x80108ba5
80101a33:	e8 5f eb ff ff       	call   80100597 <panic>

  acquire(&icache.lock);
80101a38:	83 ec 0c             	sub    $0xc,%esp
80101a3b:	68 60 22 11 80       	push   $0x80112260
80101a40:	e8 63 38 00 00       	call   801052a8 <acquire>
80101a45:	83 c4 10             	add    $0x10,%esp
  while(ip->flags & I_BUSY)
80101a48:	eb 13                	jmp    80101a5d <ilock+0x4c>
    sleep(ip, &icache.lock);
80101a4a:	83 ec 08             	sub    $0x8,%esp
80101a4d:	68 60 22 11 80       	push   $0x80112260
80101a52:	ff 75 08             	pushl  0x8(%ebp)
80101a55:	e8 3b 35 00 00       	call   80104f95 <sleep>
80101a5a:	83 c4 10             	add    $0x10,%esp
  while(ip->flags & I_BUSY)
80101a5d:	8b 45 08             	mov    0x8(%ebp),%eax
80101a60:	8b 40 0c             	mov    0xc(%eax),%eax
80101a63:	83 e0 01             	and    $0x1,%eax
80101a66:	85 c0                	test   %eax,%eax
80101a68:	75 e0                	jne    80101a4a <ilock+0x39>
  ip->flags |= I_BUSY;
80101a6a:	8b 45 08             	mov    0x8(%ebp),%eax
80101a6d:	8b 40 0c             	mov    0xc(%eax),%eax
80101a70:	83 c8 01             	or     $0x1,%eax
80101a73:	89 c2                	mov    %eax,%edx
80101a75:	8b 45 08             	mov    0x8(%ebp),%eax
80101a78:	89 50 0c             	mov    %edx,0xc(%eax)
  release(&icache.lock);
80101a7b:	83 ec 0c             	sub    $0xc,%esp
80101a7e:	68 60 22 11 80       	push   $0x80112260
80101a83:	e8 8b 38 00 00       	call   80105313 <release>
80101a88:	83 c4 10             	add    $0x10,%esp

  if(!(ip->flags & I_VALID)){
80101a8b:	8b 45 08             	mov    0x8(%ebp),%eax
80101a8e:	8b 40 0c             	mov    0xc(%eax),%eax
80101a91:	83 e0 02             	and    $0x2,%eax
80101a94:	85 c0                	test   %eax,%eax
80101a96:	0f 85 d4 00 00 00    	jne    80101b70 <ilock+0x15f>
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
80101a9c:	8b 45 08             	mov    0x8(%ebp),%eax
80101a9f:	8b 40 04             	mov    0x4(%eax),%eax
80101aa2:	c1 e8 03             	shr    $0x3,%eax
80101aa5:	89 c2                	mov    %eax,%edx
80101aa7:	a1 54 22 11 80       	mov    0x80112254,%eax
80101aac:	01 c2                	add    %eax,%edx
80101aae:	8b 45 08             	mov    0x8(%ebp),%eax
80101ab1:	8b 00                	mov    (%eax),%eax
80101ab3:	83 ec 08             	sub    $0x8,%esp
80101ab6:	52                   	push   %edx
80101ab7:	50                   	push   %eax
80101ab8:	e8 02 e7 ff ff       	call   801001bf <bread>
80101abd:	83 c4 10             	add    $0x10,%esp
80101ac0:	89 45 f4             	mov    %eax,-0xc(%ebp)
    dip = (struct dinode*)bp->data + ip->inum%IPB;
80101ac3:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101ac6:	8d 50 18             	lea    0x18(%eax),%edx
80101ac9:	8b 45 08             	mov    0x8(%ebp),%eax
80101acc:	8b 40 04             	mov    0x4(%eax),%eax
80101acf:	83 e0 07             	and    $0x7,%eax
80101ad2:	c1 e0 06             	shl    $0x6,%eax
80101ad5:	01 d0                	add    %edx,%eax
80101ad7:	89 45 f0             	mov    %eax,-0x10(%ebp)
    ip->type = dip->type;
80101ada:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101add:	0f b7 10             	movzwl (%eax),%edx
80101ae0:	8b 45 08             	mov    0x8(%ebp),%eax
80101ae3:	66 89 50 10          	mov    %dx,0x10(%eax)
    ip->major = dip->major;
80101ae7:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101aea:	0f b7 50 02          	movzwl 0x2(%eax),%edx
80101aee:	8b 45 08             	mov    0x8(%ebp),%eax
80101af1:	66 89 50 12          	mov    %dx,0x12(%eax)
    ip->minor = dip->minor;
80101af5:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101af8:	0f b7 50 04          	movzwl 0x4(%eax),%edx
80101afc:	8b 45 08             	mov    0x8(%ebp),%eax
80101aff:	66 89 50 14          	mov    %dx,0x14(%eax)
    ip->nlink = dip->nlink;
80101b03:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101b06:	0f b7 50 06          	movzwl 0x6(%eax),%edx
80101b0a:	8b 45 08             	mov    0x8(%ebp),%eax
80101b0d:	66 89 50 16          	mov    %dx,0x16(%eax)
    ip->size = dip->size;
80101b11:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101b14:	8b 50 08             	mov    0x8(%eax),%edx
80101b17:	8b 45 08             	mov    0x8(%ebp),%eax
80101b1a:	89 50 18             	mov    %edx,0x18(%eax)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
80101b1d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101b20:	8d 50 0c             	lea    0xc(%eax),%edx
80101b23:	8b 45 08             	mov    0x8(%ebp),%eax
80101b26:	83 c0 1c             	add    $0x1c,%eax
80101b29:	83 ec 04             	sub    $0x4,%esp
80101b2c:	6a 34                	push   $0x34
80101b2e:	52                   	push   %edx
80101b2f:	50                   	push   %eax
80101b30:	e8 b6 3a 00 00       	call   801055eb <memmove>
80101b35:	83 c4 10             	add    $0x10,%esp
    brelse(bp);
80101b38:	83 ec 0c             	sub    $0xc,%esp
80101b3b:	ff 75 f4             	pushl  -0xc(%ebp)
80101b3e:	e8 fc e6 ff ff       	call   8010023f <brelse>
80101b43:	83 c4 10             	add    $0x10,%esp
    ip->flags |= I_VALID;
80101b46:	8b 45 08             	mov    0x8(%ebp),%eax
80101b49:	8b 40 0c             	mov    0xc(%eax),%eax
80101b4c:	83 c8 02             	or     $0x2,%eax
80101b4f:	89 c2                	mov    %eax,%edx
80101b51:	8b 45 08             	mov    0x8(%ebp),%eax
80101b54:	89 50 0c             	mov    %edx,0xc(%eax)
    if(ip->type == 0)
80101b57:	8b 45 08             	mov    0x8(%ebp),%eax
80101b5a:	0f b7 40 10          	movzwl 0x10(%eax),%eax
80101b5e:	66 85 c0             	test   %ax,%ax
80101b61:	75 0d                	jne    80101b70 <ilock+0x15f>
      panic("ilock: no type");
80101b63:	83 ec 0c             	sub    $0xc,%esp
80101b66:	68 ab 8b 10 80       	push   $0x80108bab
80101b6b:	e8 27 ea ff ff       	call   80100597 <panic>
  }
}
80101b70:	90                   	nop
80101b71:	c9                   	leave  
80101b72:	c3                   	ret    

80101b73 <iunlock>:

// Unlock the given inode.
void
iunlock(struct inode *ip)
{
80101b73:	f3 0f 1e fb          	endbr32 
80101b77:	55                   	push   %ebp
80101b78:	89 e5                	mov    %esp,%ebp
80101b7a:	83 ec 08             	sub    $0x8,%esp
  if(ip == 0 || !(ip->flags & I_BUSY) || ip->ref < 1)
80101b7d:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
80101b81:	74 17                	je     80101b9a <iunlock+0x27>
80101b83:	8b 45 08             	mov    0x8(%ebp),%eax
80101b86:	8b 40 0c             	mov    0xc(%eax),%eax
80101b89:	83 e0 01             	and    $0x1,%eax
80101b8c:	85 c0                	test   %eax,%eax
80101b8e:	74 0a                	je     80101b9a <iunlock+0x27>
80101b90:	8b 45 08             	mov    0x8(%ebp),%eax
80101b93:	8b 40 08             	mov    0x8(%eax),%eax
80101b96:	85 c0                	test   %eax,%eax
80101b98:	7f 0d                	jg     80101ba7 <iunlock+0x34>
    panic("iunlock");
80101b9a:	83 ec 0c             	sub    $0xc,%esp
80101b9d:	68 ba 8b 10 80       	push   $0x80108bba
80101ba2:	e8 f0 e9 ff ff       	call   80100597 <panic>

  acquire(&icache.lock);
80101ba7:	83 ec 0c             	sub    $0xc,%esp
80101baa:	68 60 22 11 80       	push   $0x80112260
80101baf:	e8 f4 36 00 00       	call   801052a8 <acquire>
80101bb4:	83 c4 10             	add    $0x10,%esp
  ip->flags &= ~I_BUSY;
80101bb7:	8b 45 08             	mov    0x8(%ebp),%eax
80101bba:	8b 40 0c             	mov    0xc(%eax),%eax
80101bbd:	83 e0 fe             	and    $0xfffffffe,%eax
80101bc0:	89 c2                	mov    %eax,%edx
80101bc2:	8b 45 08             	mov    0x8(%ebp),%eax
80101bc5:	89 50 0c             	mov    %edx,0xc(%eax)
  wakeup(ip);
80101bc8:	83 ec 0c             	sub    $0xc,%esp
80101bcb:	ff 75 08             	pushl  0x8(%ebp)
80101bce:	e8 b6 34 00 00       	call   80105089 <wakeup>
80101bd3:	83 c4 10             	add    $0x10,%esp
  release(&icache.lock);
80101bd6:	83 ec 0c             	sub    $0xc,%esp
80101bd9:	68 60 22 11 80       	push   $0x80112260
80101bde:	e8 30 37 00 00       	call   80105313 <release>
80101be3:	83 c4 10             	add    $0x10,%esp
}
80101be6:	90                   	nop
80101be7:	c9                   	leave  
80101be8:	c3                   	ret    

80101be9 <iput>:
// to it, free the inode (and its content) on disk.
// All calls to iput() must be inside a transaction in
// case it has to free the inode.
void
iput(struct inode *ip)
{
80101be9:	f3 0f 1e fb          	endbr32 
80101bed:	55                   	push   %ebp
80101bee:	89 e5                	mov    %esp,%ebp
80101bf0:	83 ec 08             	sub    $0x8,%esp
  acquire(&icache.lock);
80101bf3:	83 ec 0c             	sub    $0xc,%esp
80101bf6:	68 60 22 11 80       	push   $0x80112260
80101bfb:	e8 a8 36 00 00       	call   801052a8 <acquire>
80101c00:	83 c4 10             	add    $0x10,%esp
  if(ip->ref == 1 && (ip->flags & I_VALID) && ip->nlink == 0){
80101c03:	8b 45 08             	mov    0x8(%ebp),%eax
80101c06:	8b 40 08             	mov    0x8(%eax),%eax
80101c09:	83 f8 01             	cmp    $0x1,%eax
80101c0c:	0f 85 a9 00 00 00    	jne    80101cbb <iput+0xd2>
80101c12:	8b 45 08             	mov    0x8(%ebp),%eax
80101c15:	8b 40 0c             	mov    0xc(%eax),%eax
80101c18:	83 e0 02             	and    $0x2,%eax
80101c1b:	85 c0                	test   %eax,%eax
80101c1d:	0f 84 98 00 00 00    	je     80101cbb <iput+0xd2>
80101c23:	8b 45 08             	mov    0x8(%ebp),%eax
80101c26:	0f b7 40 16          	movzwl 0x16(%eax),%eax
80101c2a:	66 85 c0             	test   %ax,%ax
80101c2d:	0f 85 88 00 00 00    	jne    80101cbb <iput+0xd2>
    // inode has no links and no other references: truncate and free.
    if(ip->flags & I_BUSY)
80101c33:	8b 45 08             	mov    0x8(%ebp),%eax
80101c36:	8b 40 0c             	mov    0xc(%eax),%eax
80101c39:	83 e0 01             	and    $0x1,%eax
80101c3c:	85 c0                	test   %eax,%eax
80101c3e:	74 0d                	je     80101c4d <iput+0x64>
      panic("iput busy");
80101c40:	83 ec 0c             	sub    $0xc,%esp
80101c43:	68 c2 8b 10 80       	push   $0x80108bc2
80101c48:	e8 4a e9 ff ff       	call   80100597 <panic>
    ip->flags |= I_BUSY;
80101c4d:	8b 45 08             	mov    0x8(%ebp),%eax
80101c50:	8b 40 0c             	mov    0xc(%eax),%eax
80101c53:	83 c8 01             	or     $0x1,%eax
80101c56:	89 c2                	mov    %eax,%edx
80101c58:	8b 45 08             	mov    0x8(%ebp),%eax
80101c5b:	89 50 0c             	mov    %edx,0xc(%eax)
    release(&icache.lock);
80101c5e:	83 ec 0c             	sub    $0xc,%esp
80101c61:	68 60 22 11 80       	push   $0x80112260
80101c66:	e8 a8 36 00 00       	call   80105313 <release>
80101c6b:	83 c4 10             	add    $0x10,%esp
    itrunc(ip);
80101c6e:	83 ec 0c             	sub    $0xc,%esp
80101c71:	ff 75 08             	pushl  0x8(%ebp)
80101c74:	e8 ab 01 00 00       	call   80101e24 <itrunc>
80101c79:	83 c4 10             	add    $0x10,%esp
    ip->type = 0;
80101c7c:	8b 45 08             	mov    0x8(%ebp),%eax
80101c7f:	66 c7 40 10 00 00    	movw   $0x0,0x10(%eax)
    iupdate(ip);
80101c85:	83 ec 0c             	sub    $0xc,%esp
80101c88:	ff 75 08             	pushl  0x8(%ebp)
80101c8b:	e8 9b fb ff ff       	call   8010182b <iupdate>
80101c90:	83 c4 10             	add    $0x10,%esp
    acquire(&icache.lock);
80101c93:	83 ec 0c             	sub    $0xc,%esp
80101c96:	68 60 22 11 80       	push   $0x80112260
80101c9b:	e8 08 36 00 00       	call   801052a8 <acquire>
80101ca0:	83 c4 10             	add    $0x10,%esp
    ip->flags = 0;
80101ca3:	8b 45 08             	mov    0x8(%ebp),%eax
80101ca6:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
    wakeup(ip);
80101cad:	83 ec 0c             	sub    $0xc,%esp
80101cb0:	ff 75 08             	pushl  0x8(%ebp)
80101cb3:	e8 d1 33 00 00       	call   80105089 <wakeup>
80101cb8:	83 c4 10             	add    $0x10,%esp
  }
  ip->ref--;
80101cbb:	8b 45 08             	mov    0x8(%ebp),%eax
80101cbe:	8b 40 08             	mov    0x8(%eax),%eax
80101cc1:	8d 50 ff             	lea    -0x1(%eax),%edx
80101cc4:	8b 45 08             	mov    0x8(%ebp),%eax
80101cc7:	89 50 08             	mov    %edx,0x8(%eax)
  release(&icache.lock);
80101cca:	83 ec 0c             	sub    $0xc,%esp
80101ccd:	68 60 22 11 80       	push   $0x80112260
80101cd2:	e8 3c 36 00 00       	call   80105313 <release>
80101cd7:	83 c4 10             	add    $0x10,%esp
}
80101cda:	90                   	nop
80101cdb:	c9                   	leave  
80101cdc:	c3                   	ret    

80101cdd <iunlockput>:

// Common idiom: unlock, then put.
void
iunlockput(struct inode *ip)
{
80101cdd:	f3 0f 1e fb          	endbr32 
80101ce1:	55                   	push   %ebp
80101ce2:	89 e5                	mov    %esp,%ebp
80101ce4:	83 ec 08             	sub    $0x8,%esp
  iunlock(ip);
80101ce7:	83 ec 0c             	sub    $0xc,%esp
80101cea:	ff 75 08             	pushl  0x8(%ebp)
80101ced:	e8 81 fe ff ff       	call   80101b73 <iunlock>
80101cf2:	83 c4 10             	add    $0x10,%esp
  iput(ip);
80101cf5:	83 ec 0c             	sub    $0xc,%esp
80101cf8:	ff 75 08             	pushl  0x8(%ebp)
80101cfb:	e8 e9 fe ff ff       	call   80101be9 <iput>
80101d00:	83 c4 10             	add    $0x10,%esp
}
80101d03:	90                   	nop
80101d04:	c9                   	leave  
80101d05:	c3                   	ret    

80101d06 <bmap>:

// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
static uint
bmap(struct inode *ip, uint bn)
{
80101d06:	f3 0f 1e fb          	endbr32 
80101d0a:	55                   	push   %ebp
80101d0b:	89 e5                	mov    %esp,%ebp
80101d0d:	83 ec 18             	sub    $0x18,%esp
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
80101d10:	83 7d 0c 0b          	cmpl   $0xb,0xc(%ebp)
80101d14:	77 42                	ja     80101d58 <bmap+0x52>
    if((addr = ip->addrs[bn]) == 0)
80101d16:	8b 45 08             	mov    0x8(%ebp),%eax
80101d19:	8b 55 0c             	mov    0xc(%ebp),%edx
80101d1c:	83 c2 04             	add    $0x4,%edx
80101d1f:	8b 44 90 0c          	mov    0xc(%eax,%edx,4),%eax
80101d23:	89 45 f4             	mov    %eax,-0xc(%ebp)
80101d26:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80101d2a:	75 24                	jne    80101d50 <bmap+0x4a>
      ip->addrs[bn] = addr = balloc(ip->dev);
80101d2c:	8b 45 08             	mov    0x8(%ebp),%eax
80101d2f:	8b 00                	mov    (%eax),%eax
80101d31:	83 ec 0c             	sub    $0xc,%esp
80101d34:	50                   	push   %eax
80101d35:	e8 6b f7 ff ff       	call   801014a5 <balloc>
80101d3a:	83 c4 10             	add    $0x10,%esp
80101d3d:	89 45 f4             	mov    %eax,-0xc(%ebp)
80101d40:	8b 45 08             	mov    0x8(%ebp),%eax
80101d43:	8b 55 0c             	mov    0xc(%ebp),%edx
80101d46:	8d 4a 04             	lea    0x4(%edx),%ecx
80101d49:	8b 55 f4             	mov    -0xc(%ebp),%edx
80101d4c:	89 54 88 0c          	mov    %edx,0xc(%eax,%ecx,4)
    return addr;
80101d50:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101d53:	e9 ca 00 00 00       	jmp    80101e22 <bmap+0x11c>
  }
  bn -= NDIRECT;
80101d58:	83 6d 0c 0c          	subl   $0xc,0xc(%ebp)

  if(bn < NINDIRECT){
80101d5c:	83 7d 0c 7f          	cmpl   $0x7f,0xc(%ebp)
80101d60:	0f 87 af 00 00 00    	ja     80101e15 <bmap+0x10f>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0)
80101d66:	8b 45 08             	mov    0x8(%ebp),%eax
80101d69:	8b 40 4c             	mov    0x4c(%eax),%eax
80101d6c:	89 45 f4             	mov    %eax,-0xc(%ebp)
80101d6f:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80101d73:	75 1d                	jne    80101d92 <bmap+0x8c>
      ip->addrs[NDIRECT] = addr = balloc(ip->dev);
80101d75:	8b 45 08             	mov    0x8(%ebp),%eax
80101d78:	8b 00                	mov    (%eax),%eax
80101d7a:	83 ec 0c             	sub    $0xc,%esp
80101d7d:	50                   	push   %eax
80101d7e:	e8 22 f7 ff ff       	call   801014a5 <balloc>
80101d83:	83 c4 10             	add    $0x10,%esp
80101d86:	89 45 f4             	mov    %eax,-0xc(%ebp)
80101d89:	8b 45 08             	mov    0x8(%ebp),%eax
80101d8c:	8b 55 f4             	mov    -0xc(%ebp),%edx
80101d8f:	89 50 4c             	mov    %edx,0x4c(%eax)
    bp = bread(ip->dev, addr);
80101d92:	8b 45 08             	mov    0x8(%ebp),%eax
80101d95:	8b 00                	mov    (%eax),%eax
80101d97:	83 ec 08             	sub    $0x8,%esp
80101d9a:	ff 75 f4             	pushl  -0xc(%ebp)
80101d9d:	50                   	push   %eax
80101d9e:	e8 1c e4 ff ff       	call   801001bf <bread>
80101da3:	83 c4 10             	add    $0x10,%esp
80101da6:	89 45 f0             	mov    %eax,-0x10(%ebp)
    a = (uint*)bp->data;
80101da9:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101dac:	83 c0 18             	add    $0x18,%eax
80101daf:	89 45 ec             	mov    %eax,-0x14(%ebp)
    if((addr = a[bn]) == 0){
80101db2:	8b 45 0c             	mov    0xc(%ebp),%eax
80101db5:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80101dbc:	8b 45 ec             	mov    -0x14(%ebp),%eax
80101dbf:	01 d0                	add    %edx,%eax
80101dc1:	8b 00                	mov    (%eax),%eax
80101dc3:	89 45 f4             	mov    %eax,-0xc(%ebp)
80101dc6:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80101dca:	75 36                	jne    80101e02 <bmap+0xfc>
      a[bn] = addr = balloc(ip->dev);
80101dcc:	8b 45 08             	mov    0x8(%ebp),%eax
80101dcf:	8b 00                	mov    (%eax),%eax
80101dd1:	83 ec 0c             	sub    $0xc,%esp
80101dd4:	50                   	push   %eax
80101dd5:	e8 cb f6 ff ff       	call   801014a5 <balloc>
80101dda:	83 c4 10             	add    $0x10,%esp
80101ddd:	89 45 f4             	mov    %eax,-0xc(%ebp)
80101de0:	8b 45 0c             	mov    0xc(%ebp),%eax
80101de3:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80101dea:	8b 45 ec             	mov    -0x14(%ebp),%eax
80101ded:	01 c2                	add    %eax,%edx
80101def:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101df2:	89 02                	mov    %eax,(%edx)
      log_write(bp);
80101df4:	83 ec 0c             	sub    $0xc,%esp
80101df7:	ff 75 f0             	pushl  -0x10(%ebp)
80101dfa:	e8 01 1b 00 00       	call   80103900 <log_write>
80101dff:	83 c4 10             	add    $0x10,%esp
    }
    brelse(bp);
80101e02:	83 ec 0c             	sub    $0xc,%esp
80101e05:	ff 75 f0             	pushl  -0x10(%ebp)
80101e08:	e8 32 e4 ff ff       	call   8010023f <brelse>
80101e0d:	83 c4 10             	add    $0x10,%esp
    return addr;
80101e10:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101e13:	eb 0d                	jmp    80101e22 <bmap+0x11c>
  }

  panic("bmap: out of range");
80101e15:	83 ec 0c             	sub    $0xc,%esp
80101e18:	68 cc 8b 10 80       	push   $0x80108bcc
80101e1d:	e8 75 e7 ff ff       	call   80100597 <panic>
}
80101e22:	c9                   	leave  
80101e23:	c3                   	ret    

80101e24 <itrunc>:
// to it (no directory entries referring to it)
// and has no in-memory reference to it (is
// not an open file or current directory).
static void
itrunc(struct inode *ip)
{
80101e24:	f3 0f 1e fb          	endbr32 
80101e28:	55                   	push   %ebp
80101e29:	89 e5                	mov    %esp,%ebp
80101e2b:	83 ec 18             	sub    $0x18,%esp
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
80101e2e:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80101e35:	eb 45                	jmp    80101e7c <itrunc+0x58>
    if(ip->addrs[i]){
80101e37:	8b 45 08             	mov    0x8(%ebp),%eax
80101e3a:	8b 55 f4             	mov    -0xc(%ebp),%edx
80101e3d:	83 c2 04             	add    $0x4,%edx
80101e40:	8b 44 90 0c          	mov    0xc(%eax,%edx,4),%eax
80101e44:	85 c0                	test   %eax,%eax
80101e46:	74 30                	je     80101e78 <itrunc+0x54>
      bfree(ip->dev, ip->addrs[i]);
80101e48:	8b 45 08             	mov    0x8(%ebp),%eax
80101e4b:	8b 55 f4             	mov    -0xc(%ebp),%edx
80101e4e:	83 c2 04             	add    $0x4,%edx
80101e51:	8b 44 90 0c          	mov    0xc(%eax,%edx,4),%eax
80101e55:	8b 55 08             	mov    0x8(%ebp),%edx
80101e58:	8b 12                	mov    (%edx),%edx
80101e5a:	83 ec 08             	sub    $0x8,%esp
80101e5d:	50                   	push   %eax
80101e5e:	52                   	push   %edx
80101e5f:	e8 91 f7 ff ff       	call   801015f5 <bfree>
80101e64:	83 c4 10             	add    $0x10,%esp
      ip->addrs[i] = 0;
80101e67:	8b 45 08             	mov    0x8(%ebp),%eax
80101e6a:	8b 55 f4             	mov    -0xc(%ebp),%edx
80101e6d:	83 c2 04             	add    $0x4,%edx
80101e70:	c7 44 90 0c 00 00 00 	movl   $0x0,0xc(%eax,%edx,4)
80101e77:	00 
  for(i = 0; i < NDIRECT; i++){
80101e78:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80101e7c:	83 7d f4 0b          	cmpl   $0xb,-0xc(%ebp)
80101e80:	7e b5                	jle    80101e37 <itrunc+0x13>
    }
  }
  
  if(ip->addrs[NDIRECT]){
80101e82:	8b 45 08             	mov    0x8(%ebp),%eax
80101e85:	8b 40 4c             	mov    0x4c(%eax),%eax
80101e88:	85 c0                	test   %eax,%eax
80101e8a:	0f 84 a1 00 00 00    	je     80101f31 <itrunc+0x10d>
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
80101e90:	8b 45 08             	mov    0x8(%ebp),%eax
80101e93:	8b 50 4c             	mov    0x4c(%eax),%edx
80101e96:	8b 45 08             	mov    0x8(%ebp),%eax
80101e99:	8b 00                	mov    (%eax),%eax
80101e9b:	83 ec 08             	sub    $0x8,%esp
80101e9e:	52                   	push   %edx
80101e9f:	50                   	push   %eax
80101ea0:	e8 1a e3 ff ff       	call   801001bf <bread>
80101ea5:	83 c4 10             	add    $0x10,%esp
80101ea8:	89 45 ec             	mov    %eax,-0x14(%ebp)
    a = (uint*)bp->data;
80101eab:	8b 45 ec             	mov    -0x14(%ebp),%eax
80101eae:	83 c0 18             	add    $0x18,%eax
80101eb1:	89 45 e8             	mov    %eax,-0x18(%ebp)
    for(j = 0; j < NINDIRECT; j++){
80101eb4:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
80101ebb:	eb 3c                	jmp    80101ef9 <itrunc+0xd5>
      if(a[j])
80101ebd:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101ec0:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80101ec7:	8b 45 e8             	mov    -0x18(%ebp),%eax
80101eca:	01 d0                	add    %edx,%eax
80101ecc:	8b 00                	mov    (%eax),%eax
80101ece:	85 c0                	test   %eax,%eax
80101ed0:	74 23                	je     80101ef5 <itrunc+0xd1>
        bfree(ip->dev, a[j]);
80101ed2:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101ed5:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80101edc:	8b 45 e8             	mov    -0x18(%ebp),%eax
80101edf:	01 d0                	add    %edx,%eax
80101ee1:	8b 00                	mov    (%eax),%eax
80101ee3:	8b 55 08             	mov    0x8(%ebp),%edx
80101ee6:	8b 12                	mov    (%edx),%edx
80101ee8:	83 ec 08             	sub    $0x8,%esp
80101eeb:	50                   	push   %eax
80101eec:	52                   	push   %edx
80101eed:	e8 03 f7 ff ff       	call   801015f5 <bfree>
80101ef2:	83 c4 10             	add    $0x10,%esp
    for(j = 0; j < NINDIRECT; j++){
80101ef5:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
80101ef9:	8b 45 f0             	mov    -0x10(%ebp),%eax
80101efc:	83 f8 7f             	cmp    $0x7f,%eax
80101eff:	76 bc                	jbe    80101ebd <itrunc+0x99>
    }
    brelse(bp);
80101f01:	83 ec 0c             	sub    $0xc,%esp
80101f04:	ff 75 ec             	pushl  -0x14(%ebp)
80101f07:	e8 33 e3 ff ff       	call   8010023f <brelse>
80101f0c:	83 c4 10             	add    $0x10,%esp
    bfree(ip->dev, ip->addrs[NDIRECT]);
80101f0f:	8b 45 08             	mov    0x8(%ebp),%eax
80101f12:	8b 40 4c             	mov    0x4c(%eax),%eax
80101f15:	8b 55 08             	mov    0x8(%ebp),%edx
80101f18:	8b 12                	mov    (%edx),%edx
80101f1a:	83 ec 08             	sub    $0x8,%esp
80101f1d:	50                   	push   %eax
80101f1e:	52                   	push   %edx
80101f1f:	e8 d1 f6 ff ff       	call   801015f5 <bfree>
80101f24:	83 c4 10             	add    $0x10,%esp
    ip->addrs[NDIRECT] = 0;
80101f27:	8b 45 08             	mov    0x8(%ebp),%eax
80101f2a:	c7 40 4c 00 00 00 00 	movl   $0x0,0x4c(%eax)
  }

  ip->size = 0;
80101f31:	8b 45 08             	mov    0x8(%ebp),%eax
80101f34:	c7 40 18 00 00 00 00 	movl   $0x0,0x18(%eax)
  iupdate(ip);
80101f3b:	83 ec 0c             	sub    $0xc,%esp
80101f3e:	ff 75 08             	pushl  0x8(%ebp)
80101f41:	e8 e5 f8 ff ff       	call   8010182b <iupdate>
80101f46:	83 c4 10             	add    $0x10,%esp
}
80101f49:	90                   	nop
80101f4a:	c9                   	leave  
80101f4b:	c3                   	ret    

80101f4c <stati>:

// Copy stat information from inode.
void
stati(struct inode *ip, struct stat *st)
{
80101f4c:	f3 0f 1e fb          	endbr32 
80101f50:	55                   	push   %ebp
80101f51:	89 e5                	mov    %esp,%ebp
  st->dev = ip->dev;
80101f53:	8b 45 08             	mov    0x8(%ebp),%eax
80101f56:	8b 00                	mov    (%eax),%eax
80101f58:	89 c2                	mov    %eax,%edx
80101f5a:	8b 45 0c             	mov    0xc(%ebp),%eax
80101f5d:	89 50 04             	mov    %edx,0x4(%eax)
  st->ino = ip->inum;
80101f60:	8b 45 08             	mov    0x8(%ebp),%eax
80101f63:	8b 50 04             	mov    0x4(%eax),%edx
80101f66:	8b 45 0c             	mov    0xc(%ebp),%eax
80101f69:	89 50 08             	mov    %edx,0x8(%eax)
  st->type = ip->type;
80101f6c:	8b 45 08             	mov    0x8(%ebp),%eax
80101f6f:	0f b7 50 10          	movzwl 0x10(%eax),%edx
80101f73:	8b 45 0c             	mov    0xc(%ebp),%eax
80101f76:	66 89 10             	mov    %dx,(%eax)
  st->nlink = ip->nlink;
80101f79:	8b 45 08             	mov    0x8(%ebp),%eax
80101f7c:	0f b7 50 16          	movzwl 0x16(%eax),%edx
80101f80:	8b 45 0c             	mov    0xc(%ebp),%eax
80101f83:	66 89 50 0c          	mov    %dx,0xc(%eax)
  st->size = ip->size;
80101f87:	8b 45 08             	mov    0x8(%ebp),%eax
80101f8a:	8b 50 18             	mov    0x18(%eax),%edx
80101f8d:	8b 45 0c             	mov    0xc(%ebp),%eax
80101f90:	89 50 10             	mov    %edx,0x10(%eax)
}
80101f93:	90                   	nop
80101f94:	5d                   	pop    %ebp
80101f95:	c3                   	ret    

80101f96 <readi>:

//PAGEBREAK!
// Read data from inode.
int
readi(struct inode *ip, char *dst, uint off, uint n)
{
80101f96:	f3 0f 1e fb          	endbr32 
80101f9a:	55                   	push   %ebp
80101f9b:	89 e5                	mov    %esp,%ebp
80101f9d:	83 ec 18             	sub    $0x18,%esp
  uint tot, m;
  struct buf *bp;

  if(ip->type == T_DEV){
80101fa0:	8b 45 08             	mov    0x8(%ebp),%eax
80101fa3:	0f b7 40 10          	movzwl 0x10(%eax),%eax
80101fa7:	66 83 f8 03          	cmp    $0x3,%ax
80101fab:	75 5c                	jne    80102009 <readi+0x73>
    if(ip->major < 0 || ip->major >= NDEV || !devsw[ip->major].read)
80101fad:	8b 45 08             	mov    0x8(%ebp),%eax
80101fb0:	0f b7 40 12          	movzwl 0x12(%eax),%eax
80101fb4:	66 85 c0             	test   %ax,%ax
80101fb7:	78 20                	js     80101fd9 <readi+0x43>
80101fb9:	8b 45 08             	mov    0x8(%ebp),%eax
80101fbc:	0f b7 40 12          	movzwl 0x12(%eax),%eax
80101fc0:	66 83 f8 09          	cmp    $0x9,%ax
80101fc4:	7f 13                	jg     80101fd9 <readi+0x43>
80101fc6:	8b 45 08             	mov    0x8(%ebp),%eax
80101fc9:	0f b7 40 12          	movzwl 0x12(%eax),%eax
80101fcd:	98                   	cwtl   
80101fce:	8b 04 c5 e0 21 11 80 	mov    -0x7feede20(,%eax,8),%eax
80101fd5:	85 c0                	test   %eax,%eax
80101fd7:	75 0a                	jne    80101fe3 <readi+0x4d>
      return -1;
80101fd9:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80101fde:	e9 0a 01 00 00       	jmp    801020ed <readi+0x157>
    return devsw[ip->major].read(ip, dst, n);
80101fe3:	8b 45 08             	mov    0x8(%ebp),%eax
80101fe6:	0f b7 40 12          	movzwl 0x12(%eax),%eax
80101fea:	98                   	cwtl   
80101feb:	8b 04 c5 e0 21 11 80 	mov    -0x7feede20(,%eax,8),%eax
80101ff2:	8b 55 14             	mov    0x14(%ebp),%edx
80101ff5:	83 ec 04             	sub    $0x4,%esp
80101ff8:	52                   	push   %edx
80101ff9:	ff 75 0c             	pushl  0xc(%ebp)
80101ffc:	ff 75 08             	pushl  0x8(%ebp)
80101fff:	ff d0                	call   *%eax
80102001:	83 c4 10             	add    $0x10,%esp
80102004:	e9 e4 00 00 00       	jmp    801020ed <readi+0x157>
  }

  if(off > ip->size || off + n < off)
80102009:	8b 45 08             	mov    0x8(%ebp),%eax
8010200c:	8b 40 18             	mov    0x18(%eax),%eax
8010200f:	39 45 10             	cmp    %eax,0x10(%ebp)
80102012:	77 0d                	ja     80102021 <readi+0x8b>
80102014:	8b 55 10             	mov    0x10(%ebp),%edx
80102017:	8b 45 14             	mov    0x14(%ebp),%eax
8010201a:	01 d0                	add    %edx,%eax
8010201c:	39 45 10             	cmp    %eax,0x10(%ebp)
8010201f:	76 0a                	jbe    8010202b <readi+0x95>
    return -1;
80102021:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80102026:	e9 c2 00 00 00       	jmp    801020ed <readi+0x157>
  if(off + n > ip->size)
8010202b:	8b 55 10             	mov    0x10(%ebp),%edx
8010202e:	8b 45 14             	mov    0x14(%ebp),%eax
80102031:	01 c2                	add    %eax,%edx
80102033:	8b 45 08             	mov    0x8(%ebp),%eax
80102036:	8b 40 18             	mov    0x18(%eax),%eax
80102039:	39 c2                	cmp    %eax,%edx
8010203b:	76 0c                	jbe    80102049 <readi+0xb3>
    n = ip->size - off;
8010203d:	8b 45 08             	mov    0x8(%ebp),%eax
80102040:	8b 40 18             	mov    0x18(%eax),%eax
80102043:	2b 45 10             	sub    0x10(%ebp),%eax
80102046:	89 45 14             	mov    %eax,0x14(%ebp)

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
80102049:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80102050:	e9 89 00 00 00       	jmp    801020de <readi+0x148>
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
80102055:	8b 45 10             	mov    0x10(%ebp),%eax
80102058:	c1 e8 09             	shr    $0x9,%eax
8010205b:	83 ec 08             	sub    $0x8,%esp
8010205e:	50                   	push   %eax
8010205f:	ff 75 08             	pushl  0x8(%ebp)
80102062:	e8 9f fc ff ff       	call   80101d06 <bmap>
80102067:	83 c4 10             	add    $0x10,%esp
8010206a:	8b 55 08             	mov    0x8(%ebp),%edx
8010206d:	8b 12                	mov    (%edx),%edx
8010206f:	83 ec 08             	sub    $0x8,%esp
80102072:	50                   	push   %eax
80102073:	52                   	push   %edx
80102074:	e8 46 e1 ff ff       	call   801001bf <bread>
80102079:	83 c4 10             	add    $0x10,%esp
8010207c:	89 45 f0             	mov    %eax,-0x10(%ebp)
    m = min(n - tot, BSIZE - off%BSIZE);
8010207f:	8b 45 10             	mov    0x10(%ebp),%eax
80102082:	25 ff 01 00 00       	and    $0x1ff,%eax
80102087:	ba 00 02 00 00       	mov    $0x200,%edx
8010208c:	29 c2                	sub    %eax,%edx
8010208e:	8b 45 14             	mov    0x14(%ebp),%eax
80102091:	2b 45 f4             	sub    -0xc(%ebp),%eax
80102094:	39 c2                	cmp    %eax,%edx
80102096:	0f 46 c2             	cmovbe %edx,%eax
80102099:	89 45 ec             	mov    %eax,-0x14(%ebp)
    memmove(dst, bp->data + off%BSIZE, m);
8010209c:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010209f:	8d 50 18             	lea    0x18(%eax),%edx
801020a2:	8b 45 10             	mov    0x10(%ebp),%eax
801020a5:	25 ff 01 00 00       	and    $0x1ff,%eax
801020aa:	01 d0                	add    %edx,%eax
801020ac:	83 ec 04             	sub    $0x4,%esp
801020af:	ff 75 ec             	pushl  -0x14(%ebp)
801020b2:	50                   	push   %eax
801020b3:	ff 75 0c             	pushl  0xc(%ebp)
801020b6:	e8 30 35 00 00       	call   801055eb <memmove>
801020bb:	83 c4 10             	add    $0x10,%esp
    brelse(bp);
801020be:	83 ec 0c             	sub    $0xc,%esp
801020c1:	ff 75 f0             	pushl  -0x10(%ebp)
801020c4:	e8 76 e1 ff ff       	call   8010023f <brelse>
801020c9:	83 c4 10             	add    $0x10,%esp
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
801020cc:	8b 45 ec             	mov    -0x14(%ebp),%eax
801020cf:	01 45 f4             	add    %eax,-0xc(%ebp)
801020d2:	8b 45 ec             	mov    -0x14(%ebp),%eax
801020d5:	01 45 10             	add    %eax,0x10(%ebp)
801020d8:	8b 45 ec             	mov    -0x14(%ebp),%eax
801020db:	01 45 0c             	add    %eax,0xc(%ebp)
801020de:	8b 45 f4             	mov    -0xc(%ebp),%eax
801020e1:	3b 45 14             	cmp    0x14(%ebp),%eax
801020e4:	0f 82 6b ff ff ff    	jb     80102055 <readi+0xbf>
  }
  return n;
801020ea:	8b 45 14             	mov    0x14(%ebp),%eax
}
801020ed:	c9                   	leave  
801020ee:	c3                   	ret    

801020ef <writei>:

// PAGEBREAK!
// Write data to inode.
int
writei(struct inode *ip, char *src, uint off, uint n)
{
801020ef:	f3 0f 1e fb          	endbr32 
801020f3:	55                   	push   %ebp
801020f4:	89 e5                	mov    %esp,%ebp
801020f6:	83 ec 18             	sub    $0x18,%esp
  uint tot, m;
  struct buf *bp;

  if(ip->type == T_DEV){
801020f9:	8b 45 08             	mov    0x8(%ebp),%eax
801020fc:	0f b7 40 10          	movzwl 0x10(%eax),%eax
80102100:	66 83 f8 03          	cmp    $0x3,%ax
80102104:	75 5c                	jne    80102162 <writei+0x73>
    if(ip->major < 0 || ip->major >= NDEV || !devsw[ip->major].write)
80102106:	8b 45 08             	mov    0x8(%ebp),%eax
80102109:	0f b7 40 12          	movzwl 0x12(%eax),%eax
8010210d:	66 85 c0             	test   %ax,%ax
80102110:	78 20                	js     80102132 <writei+0x43>
80102112:	8b 45 08             	mov    0x8(%ebp),%eax
80102115:	0f b7 40 12          	movzwl 0x12(%eax),%eax
80102119:	66 83 f8 09          	cmp    $0x9,%ax
8010211d:	7f 13                	jg     80102132 <writei+0x43>
8010211f:	8b 45 08             	mov    0x8(%ebp),%eax
80102122:	0f b7 40 12          	movzwl 0x12(%eax),%eax
80102126:	98                   	cwtl   
80102127:	8b 04 c5 e4 21 11 80 	mov    -0x7feede1c(,%eax,8),%eax
8010212e:	85 c0                	test   %eax,%eax
80102130:	75 0a                	jne    8010213c <writei+0x4d>
      return -1;
80102132:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80102137:	e9 3b 01 00 00       	jmp    80102277 <writei+0x188>
    return devsw[ip->major].write(ip, src, n);
8010213c:	8b 45 08             	mov    0x8(%ebp),%eax
8010213f:	0f b7 40 12          	movzwl 0x12(%eax),%eax
80102143:	98                   	cwtl   
80102144:	8b 04 c5 e4 21 11 80 	mov    -0x7feede1c(,%eax,8),%eax
8010214b:	8b 55 14             	mov    0x14(%ebp),%edx
8010214e:	83 ec 04             	sub    $0x4,%esp
80102151:	52                   	push   %edx
80102152:	ff 75 0c             	pushl  0xc(%ebp)
80102155:	ff 75 08             	pushl  0x8(%ebp)
80102158:	ff d0                	call   *%eax
8010215a:	83 c4 10             	add    $0x10,%esp
8010215d:	e9 15 01 00 00       	jmp    80102277 <writei+0x188>
  }

  if(off > ip->size || off + n < off)
80102162:	8b 45 08             	mov    0x8(%ebp),%eax
80102165:	8b 40 18             	mov    0x18(%eax),%eax
80102168:	39 45 10             	cmp    %eax,0x10(%ebp)
8010216b:	77 0d                	ja     8010217a <writei+0x8b>
8010216d:	8b 55 10             	mov    0x10(%ebp),%edx
80102170:	8b 45 14             	mov    0x14(%ebp),%eax
80102173:	01 d0                	add    %edx,%eax
80102175:	39 45 10             	cmp    %eax,0x10(%ebp)
80102178:	76 0a                	jbe    80102184 <writei+0x95>
    return -1;
8010217a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010217f:	e9 f3 00 00 00       	jmp    80102277 <writei+0x188>
  if(off + n > MAXFILE*BSIZE)
80102184:	8b 55 10             	mov    0x10(%ebp),%edx
80102187:	8b 45 14             	mov    0x14(%ebp),%eax
8010218a:	01 d0                	add    %edx,%eax
8010218c:	3d 00 18 01 00       	cmp    $0x11800,%eax
80102191:	76 0a                	jbe    8010219d <writei+0xae>
    return -1;
80102193:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80102198:	e9 da 00 00 00       	jmp    80102277 <writei+0x188>

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
8010219d:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801021a4:	e9 97 00 00 00       	jmp    80102240 <writei+0x151>
    bp = bread(ip->dev, bmap(ip, off/BSIZE));
801021a9:	8b 45 10             	mov    0x10(%ebp),%eax
801021ac:	c1 e8 09             	shr    $0x9,%eax
801021af:	83 ec 08             	sub    $0x8,%esp
801021b2:	50                   	push   %eax
801021b3:	ff 75 08             	pushl  0x8(%ebp)
801021b6:	e8 4b fb ff ff       	call   80101d06 <bmap>
801021bb:	83 c4 10             	add    $0x10,%esp
801021be:	8b 55 08             	mov    0x8(%ebp),%edx
801021c1:	8b 12                	mov    (%edx),%edx
801021c3:	83 ec 08             	sub    $0x8,%esp
801021c6:	50                   	push   %eax
801021c7:	52                   	push   %edx
801021c8:	e8 f2 df ff ff       	call   801001bf <bread>
801021cd:	83 c4 10             	add    $0x10,%esp
801021d0:	89 45 f0             	mov    %eax,-0x10(%ebp)
    m = min(n - tot, BSIZE - off%BSIZE);
801021d3:	8b 45 10             	mov    0x10(%ebp),%eax
801021d6:	25 ff 01 00 00       	and    $0x1ff,%eax
801021db:	ba 00 02 00 00       	mov    $0x200,%edx
801021e0:	29 c2                	sub    %eax,%edx
801021e2:	8b 45 14             	mov    0x14(%ebp),%eax
801021e5:	2b 45 f4             	sub    -0xc(%ebp),%eax
801021e8:	39 c2                	cmp    %eax,%edx
801021ea:	0f 46 c2             	cmovbe %edx,%eax
801021ed:	89 45 ec             	mov    %eax,-0x14(%ebp)
    memmove(bp->data + off%BSIZE, src, m);
801021f0:	8b 45 f0             	mov    -0x10(%ebp),%eax
801021f3:	8d 50 18             	lea    0x18(%eax),%edx
801021f6:	8b 45 10             	mov    0x10(%ebp),%eax
801021f9:	25 ff 01 00 00       	and    $0x1ff,%eax
801021fe:	01 d0                	add    %edx,%eax
80102200:	83 ec 04             	sub    $0x4,%esp
80102203:	ff 75 ec             	pushl  -0x14(%ebp)
80102206:	ff 75 0c             	pushl  0xc(%ebp)
80102209:	50                   	push   %eax
8010220a:	e8 dc 33 00 00       	call   801055eb <memmove>
8010220f:	83 c4 10             	add    $0x10,%esp
    log_write(bp);
80102212:	83 ec 0c             	sub    $0xc,%esp
80102215:	ff 75 f0             	pushl  -0x10(%ebp)
80102218:	e8 e3 16 00 00       	call   80103900 <log_write>
8010221d:	83 c4 10             	add    $0x10,%esp
    brelse(bp);
80102220:	83 ec 0c             	sub    $0xc,%esp
80102223:	ff 75 f0             	pushl  -0x10(%ebp)
80102226:	e8 14 e0 ff ff       	call   8010023f <brelse>
8010222b:	83 c4 10             	add    $0x10,%esp
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
8010222e:	8b 45 ec             	mov    -0x14(%ebp),%eax
80102231:	01 45 f4             	add    %eax,-0xc(%ebp)
80102234:	8b 45 ec             	mov    -0x14(%ebp),%eax
80102237:	01 45 10             	add    %eax,0x10(%ebp)
8010223a:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010223d:	01 45 0c             	add    %eax,0xc(%ebp)
80102240:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102243:	3b 45 14             	cmp    0x14(%ebp),%eax
80102246:	0f 82 5d ff ff ff    	jb     801021a9 <writei+0xba>
  }

  if(n > 0 && off > ip->size){
8010224c:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
80102250:	74 22                	je     80102274 <writei+0x185>
80102252:	8b 45 08             	mov    0x8(%ebp),%eax
80102255:	8b 40 18             	mov    0x18(%eax),%eax
80102258:	39 45 10             	cmp    %eax,0x10(%ebp)
8010225b:	76 17                	jbe    80102274 <writei+0x185>
    ip->size = off;
8010225d:	8b 45 08             	mov    0x8(%ebp),%eax
80102260:	8b 55 10             	mov    0x10(%ebp),%edx
80102263:	89 50 18             	mov    %edx,0x18(%eax)
    iupdate(ip);
80102266:	83 ec 0c             	sub    $0xc,%esp
80102269:	ff 75 08             	pushl  0x8(%ebp)
8010226c:	e8 ba f5 ff ff       	call   8010182b <iupdate>
80102271:	83 c4 10             	add    $0x10,%esp
  }
  return n;
80102274:	8b 45 14             	mov    0x14(%ebp),%eax
}
80102277:	c9                   	leave  
80102278:	c3                   	ret    

80102279 <namecmp>:
//PAGEBREAK!
// Directories

int
namecmp(const char *s, const char *t)
{
80102279:	f3 0f 1e fb          	endbr32 
8010227d:	55                   	push   %ebp
8010227e:	89 e5                	mov    %esp,%ebp
80102280:	83 ec 08             	sub    $0x8,%esp
  return strncmp(s, t, DIRSIZ);
80102283:	83 ec 04             	sub    $0x4,%esp
80102286:	6a 0e                	push   $0xe
80102288:	ff 75 0c             	pushl  0xc(%ebp)
8010228b:	ff 75 08             	pushl  0x8(%ebp)
8010228e:	e8 f6 33 00 00       	call   80105689 <strncmp>
80102293:	83 c4 10             	add    $0x10,%esp
}
80102296:	c9                   	leave  
80102297:	c3                   	ret    

80102298 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
80102298:	f3 0f 1e fb          	endbr32 
8010229c:	55                   	push   %ebp
8010229d:	89 e5                	mov    %esp,%ebp
8010229f:	83 ec 28             	sub    $0x28,%esp
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
801022a2:	8b 45 08             	mov    0x8(%ebp),%eax
801022a5:	0f b7 40 10          	movzwl 0x10(%eax),%eax
801022a9:	66 83 f8 01          	cmp    $0x1,%ax
801022ad:	74 0d                	je     801022bc <dirlookup+0x24>
    panic("dirlookup not DIR");
801022af:	83 ec 0c             	sub    $0xc,%esp
801022b2:	68 df 8b 10 80       	push   $0x80108bdf
801022b7:	e8 db e2 ff ff       	call   80100597 <panic>

  for(off = 0; off < dp->size; off += sizeof(de)){
801022bc:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801022c3:	eb 7b                	jmp    80102340 <dirlookup+0xa8>
    if(readi(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
801022c5:	6a 10                	push   $0x10
801022c7:	ff 75 f4             	pushl  -0xc(%ebp)
801022ca:	8d 45 e0             	lea    -0x20(%ebp),%eax
801022cd:	50                   	push   %eax
801022ce:	ff 75 08             	pushl  0x8(%ebp)
801022d1:	e8 c0 fc ff ff       	call   80101f96 <readi>
801022d6:	83 c4 10             	add    $0x10,%esp
801022d9:	83 f8 10             	cmp    $0x10,%eax
801022dc:	74 0d                	je     801022eb <dirlookup+0x53>
      panic("dirlink read");
801022de:	83 ec 0c             	sub    $0xc,%esp
801022e1:	68 f1 8b 10 80       	push   $0x80108bf1
801022e6:	e8 ac e2 ff ff       	call   80100597 <panic>
    if(de.inum == 0)
801022eb:	0f b7 45 e0          	movzwl -0x20(%ebp),%eax
801022ef:	66 85 c0             	test   %ax,%ax
801022f2:	74 47                	je     8010233b <dirlookup+0xa3>
      continue;
    if(namecmp(name, de.name) == 0){
801022f4:	83 ec 08             	sub    $0x8,%esp
801022f7:	8d 45 e0             	lea    -0x20(%ebp),%eax
801022fa:	83 c0 02             	add    $0x2,%eax
801022fd:	50                   	push   %eax
801022fe:	ff 75 0c             	pushl  0xc(%ebp)
80102301:	e8 73 ff ff ff       	call   80102279 <namecmp>
80102306:	83 c4 10             	add    $0x10,%esp
80102309:	85 c0                	test   %eax,%eax
8010230b:	75 2f                	jne    8010233c <dirlookup+0xa4>
      // entry matches path element
      if(poff)
8010230d:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80102311:	74 08                	je     8010231b <dirlookup+0x83>
        *poff = off;
80102313:	8b 45 10             	mov    0x10(%ebp),%eax
80102316:	8b 55 f4             	mov    -0xc(%ebp),%edx
80102319:	89 10                	mov    %edx,(%eax)
      inum = de.inum;
8010231b:	0f b7 45 e0          	movzwl -0x20(%ebp),%eax
8010231f:	0f b7 c0             	movzwl %ax,%eax
80102322:	89 45 f0             	mov    %eax,-0x10(%ebp)
      return iget(dp->dev, inum);
80102325:	8b 45 08             	mov    0x8(%ebp),%eax
80102328:	8b 00                	mov    (%eax),%eax
8010232a:	83 ec 08             	sub    $0x8,%esp
8010232d:	ff 75 f0             	pushl  -0x10(%ebp)
80102330:	50                   	push   %eax
80102331:	e8 ba f5 ff ff       	call   801018f0 <iget>
80102336:	83 c4 10             	add    $0x10,%esp
80102339:	eb 19                	jmp    80102354 <dirlookup+0xbc>
      continue;
8010233b:	90                   	nop
  for(off = 0; off < dp->size; off += sizeof(de)){
8010233c:	83 45 f4 10          	addl   $0x10,-0xc(%ebp)
80102340:	8b 45 08             	mov    0x8(%ebp),%eax
80102343:	8b 40 18             	mov    0x18(%eax),%eax
80102346:	39 45 f4             	cmp    %eax,-0xc(%ebp)
80102349:	0f 82 76 ff ff ff    	jb     801022c5 <dirlookup+0x2d>
    }
  }

  return 0;
8010234f:	b8 00 00 00 00       	mov    $0x0,%eax
}
80102354:	c9                   	leave  
80102355:	c3                   	ret    

80102356 <dirlink>:

// Write a new directory entry (name, inum) into the directory dp.
int
dirlink(struct inode *dp, char *name, uint inum)
{
80102356:	f3 0f 1e fb          	endbr32 
8010235a:	55                   	push   %ebp
8010235b:	89 e5                	mov    %esp,%ebp
8010235d:	83 ec 28             	sub    $0x28,%esp
  int off;
  struct dirent de;
  struct inode *ip;

  // Check that name is not present.
  if((ip = dirlookup(dp, name, 0)) != 0){
80102360:	83 ec 04             	sub    $0x4,%esp
80102363:	6a 00                	push   $0x0
80102365:	ff 75 0c             	pushl  0xc(%ebp)
80102368:	ff 75 08             	pushl  0x8(%ebp)
8010236b:	e8 28 ff ff ff       	call   80102298 <dirlookup>
80102370:	83 c4 10             	add    $0x10,%esp
80102373:	89 45 f0             	mov    %eax,-0x10(%ebp)
80102376:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
8010237a:	74 18                	je     80102394 <dirlink+0x3e>
    iput(ip);
8010237c:	83 ec 0c             	sub    $0xc,%esp
8010237f:	ff 75 f0             	pushl  -0x10(%ebp)
80102382:	e8 62 f8 ff ff       	call   80101be9 <iput>
80102387:	83 c4 10             	add    $0x10,%esp
    return -1;
8010238a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010238f:	e9 9c 00 00 00       	jmp    80102430 <dirlink+0xda>
  }

  // Look for an empty dirent.
  for(off = 0; off < dp->size; off += sizeof(de)){
80102394:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010239b:	eb 39                	jmp    801023d6 <dirlink+0x80>
    if(readi(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
8010239d:	8b 45 f4             	mov    -0xc(%ebp),%eax
801023a0:	6a 10                	push   $0x10
801023a2:	50                   	push   %eax
801023a3:	8d 45 e0             	lea    -0x20(%ebp),%eax
801023a6:	50                   	push   %eax
801023a7:	ff 75 08             	pushl  0x8(%ebp)
801023aa:	e8 e7 fb ff ff       	call   80101f96 <readi>
801023af:	83 c4 10             	add    $0x10,%esp
801023b2:	83 f8 10             	cmp    $0x10,%eax
801023b5:	74 0d                	je     801023c4 <dirlink+0x6e>
      panic("dirlink read");
801023b7:	83 ec 0c             	sub    $0xc,%esp
801023ba:	68 f1 8b 10 80       	push   $0x80108bf1
801023bf:	e8 d3 e1 ff ff       	call   80100597 <panic>
    if(de.inum == 0)
801023c4:	0f b7 45 e0          	movzwl -0x20(%ebp),%eax
801023c8:	66 85 c0             	test   %ax,%ax
801023cb:	74 18                	je     801023e5 <dirlink+0x8f>
  for(off = 0; off < dp->size; off += sizeof(de)){
801023cd:	8b 45 f4             	mov    -0xc(%ebp),%eax
801023d0:	83 c0 10             	add    $0x10,%eax
801023d3:	89 45 f4             	mov    %eax,-0xc(%ebp)
801023d6:	8b 45 08             	mov    0x8(%ebp),%eax
801023d9:	8b 50 18             	mov    0x18(%eax),%edx
801023dc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801023df:	39 c2                	cmp    %eax,%edx
801023e1:	77 ba                	ja     8010239d <dirlink+0x47>
801023e3:	eb 01                	jmp    801023e6 <dirlink+0x90>
      break;
801023e5:	90                   	nop
  }

  strncpy(de.name, name, DIRSIZ);
801023e6:	83 ec 04             	sub    $0x4,%esp
801023e9:	6a 0e                	push   $0xe
801023eb:	ff 75 0c             	pushl  0xc(%ebp)
801023ee:	8d 45 e0             	lea    -0x20(%ebp),%eax
801023f1:	83 c0 02             	add    $0x2,%eax
801023f4:	50                   	push   %eax
801023f5:	e8 e9 32 00 00       	call   801056e3 <strncpy>
801023fa:	83 c4 10             	add    $0x10,%esp
  de.inum = inum;
801023fd:	8b 45 10             	mov    0x10(%ebp),%eax
80102400:	66 89 45 e0          	mov    %ax,-0x20(%ebp)
  if(writei(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
80102404:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102407:	6a 10                	push   $0x10
80102409:	50                   	push   %eax
8010240a:	8d 45 e0             	lea    -0x20(%ebp),%eax
8010240d:	50                   	push   %eax
8010240e:	ff 75 08             	pushl  0x8(%ebp)
80102411:	e8 d9 fc ff ff       	call   801020ef <writei>
80102416:	83 c4 10             	add    $0x10,%esp
80102419:	83 f8 10             	cmp    $0x10,%eax
8010241c:	74 0d                	je     8010242b <dirlink+0xd5>
    panic("dirlink");
8010241e:	83 ec 0c             	sub    $0xc,%esp
80102421:	68 fe 8b 10 80       	push   $0x80108bfe
80102426:	e8 6c e1 ff ff       	call   80100597 <panic>
  
  return 0;
8010242b:	b8 00 00 00 00       	mov    $0x0,%eax
}
80102430:	c9                   	leave  
80102431:	c3                   	ret    

80102432 <skipelem>:
//   skipelem("a", name) = "", setting name = "a"
//   skipelem("", name) = skipelem("////", name) = 0
//
static char*
skipelem(char *path, char *name)
{
80102432:	f3 0f 1e fb          	endbr32 
80102436:	55                   	push   %ebp
80102437:	89 e5                	mov    %esp,%ebp
80102439:	83 ec 18             	sub    $0x18,%esp
  char *s;
  int len;

  while(*path == '/')
8010243c:	eb 04                	jmp    80102442 <skipelem+0x10>
    path++;
8010243e:	83 45 08 01          	addl   $0x1,0x8(%ebp)
  while(*path == '/')
80102442:	8b 45 08             	mov    0x8(%ebp),%eax
80102445:	0f b6 00             	movzbl (%eax),%eax
80102448:	3c 2f                	cmp    $0x2f,%al
8010244a:	74 f2                	je     8010243e <skipelem+0xc>
  if(*path == 0)
8010244c:	8b 45 08             	mov    0x8(%ebp),%eax
8010244f:	0f b6 00             	movzbl (%eax),%eax
80102452:	84 c0                	test   %al,%al
80102454:	75 07                	jne    8010245d <skipelem+0x2b>
    return 0;
80102456:	b8 00 00 00 00       	mov    $0x0,%eax
8010245b:	eb 77                	jmp    801024d4 <skipelem+0xa2>
  s = path;
8010245d:	8b 45 08             	mov    0x8(%ebp),%eax
80102460:	89 45 f4             	mov    %eax,-0xc(%ebp)
  while(*path != '/' && *path != 0)
80102463:	eb 04                	jmp    80102469 <skipelem+0x37>
    path++;
80102465:	83 45 08 01          	addl   $0x1,0x8(%ebp)
  while(*path != '/' && *path != 0)
80102469:	8b 45 08             	mov    0x8(%ebp),%eax
8010246c:	0f b6 00             	movzbl (%eax),%eax
8010246f:	3c 2f                	cmp    $0x2f,%al
80102471:	74 0a                	je     8010247d <skipelem+0x4b>
80102473:	8b 45 08             	mov    0x8(%ebp),%eax
80102476:	0f b6 00             	movzbl (%eax),%eax
80102479:	84 c0                	test   %al,%al
8010247b:	75 e8                	jne    80102465 <skipelem+0x33>
  len = path - s;
8010247d:	8b 45 08             	mov    0x8(%ebp),%eax
80102480:	2b 45 f4             	sub    -0xc(%ebp),%eax
80102483:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(len >= DIRSIZ)
80102486:	83 7d f0 0d          	cmpl   $0xd,-0x10(%ebp)
8010248a:	7e 15                	jle    801024a1 <skipelem+0x6f>
    memmove(name, s, DIRSIZ);
8010248c:	83 ec 04             	sub    $0x4,%esp
8010248f:	6a 0e                	push   $0xe
80102491:	ff 75 f4             	pushl  -0xc(%ebp)
80102494:	ff 75 0c             	pushl  0xc(%ebp)
80102497:	e8 4f 31 00 00       	call   801055eb <memmove>
8010249c:	83 c4 10             	add    $0x10,%esp
8010249f:	eb 26                	jmp    801024c7 <skipelem+0x95>
  else {
    memmove(name, s, len);
801024a1:	8b 45 f0             	mov    -0x10(%ebp),%eax
801024a4:	83 ec 04             	sub    $0x4,%esp
801024a7:	50                   	push   %eax
801024a8:	ff 75 f4             	pushl  -0xc(%ebp)
801024ab:	ff 75 0c             	pushl  0xc(%ebp)
801024ae:	e8 38 31 00 00       	call   801055eb <memmove>
801024b3:	83 c4 10             	add    $0x10,%esp
    name[len] = 0;
801024b6:	8b 55 f0             	mov    -0x10(%ebp),%edx
801024b9:	8b 45 0c             	mov    0xc(%ebp),%eax
801024bc:	01 d0                	add    %edx,%eax
801024be:	c6 00 00             	movb   $0x0,(%eax)
  }
  while(*path == '/')
801024c1:	eb 04                	jmp    801024c7 <skipelem+0x95>
    path++;
801024c3:	83 45 08 01          	addl   $0x1,0x8(%ebp)
  while(*path == '/')
801024c7:	8b 45 08             	mov    0x8(%ebp),%eax
801024ca:	0f b6 00             	movzbl (%eax),%eax
801024cd:	3c 2f                	cmp    $0x2f,%al
801024cf:	74 f2                	je     801024c3 <skipelem+0x91>
  return path;
801024d1:	8b 45 08             	mov    0x8(%ebp),%eax
}
801024d4:	c9                   	leave  
801024d5:	c3                   	ret    

801024d6 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
801024d6:	f3 0f 1e fb          	endbr32 
801024da:	55                   	push   %ebp
801024db:	89 e5                	mov    %esp,%ebp
801024dd:	83 ec 18             	sub    $0x18,%esp
  struct inode *ip, *next;

  if(*path == '/')
801024e0:	8b 45 08             	mov    0x8(%ebp),%eax
801024e3:	0f b6 00             	movzbl (%eax),%eax
801024e6:	3c 2f                	cmp    $0x2f,%al
801024e8:	75 17                	jne    80102501 <namex+0x2b>
    ip = iget(ROOTDEV, ROOTINO);
801024ea:	83 ec 08             	sub    $0x8,%esp
801024ed:	6a 01                	push   $0x1
801024ef:	6a 01                	push   $0x1
801024f1:	e8 fa f3 ff ff       	call   801018f0 <iget>
801024f6:	83 c4 10             	add    $0x10,%esp
801024f9:	89 45 f4             	mov    %eax,-0xc(%ebp)
801024fc:	e9 bb 00 00 00       	jmp    801025bc <namex+0xe6>
  else
    ip = idup(proc->cwd);
80102501:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80102507:	8b 40 68             	mov    0x68(%eax),%eax
8010250a:	83 ec 0c             	sub    $0xc,%esp
8010250d:	50                   	push   %eax
8010250e:	e8 c0 f4 ff ff       	call   801019d3 <idup>
80102513:	83 c4 10             	add    $0x10,%esp
80102516:	89 45 f4             	mov    %eax,-0xc(%ebp)

  while((path = skipelem(path, name)) != 0){
80102519:	e9 9e 00 00 00       	jmp    801025bc <namex+0xe6>
    ilock(ip);
8010251e:	83 ec 0c             	sub    $0xc,%esp
80102521:	ff 75 f4             	pushl  -0xc(%ebp)
80102524:	e8 e8 f4 ff ff       	call   80101a11 <ilock>
80102529:	83 c4 10             	add    $0x10,%esp
    if(ip->type != T_DIR){
8010252c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010252f:	0f b7 40 10          	movzwl 0x10(%eax),%eax
80102533:	66 83 f8 01          	cmp    $0x1,%ax
80102537:	74 18                	je     80102551 <namex+0x7b>
      iunlockput(ip);
80102539:	83 ec 0c             	sub    $0xc,%esp
8010253c:	ff 75 f4             	pushl  -0xc(%ebp)
8010253f:	e8 99 f7 ff ff       	call   80101cdd <iunlockput>
80102544:	83 c4 10             	add    $0x10,%esp
      return 0;
80102547:	b8 00 00 00 00       	mov    $0x0,%eax
8010254c:	e9 a7 00 00 00       	jmp    801025f8 <namex+0x122>
    }
    if(nameiparent && *path == '\0'){
80102551:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
80102555:	74 20                	je     80102577 <namex+0xa1>
80102557:	8b 45 08             	mov    0x8(%ebp),%eax
8010255a:	0f b6 00             	movzbl (%eax),%eax
8010255d:	84 c0                	test   %al,%al
8010255f:	75 16                	jne    80102577 <namex+0xa1>
      // Stop one level early.
      iunlock(ip);
80102561:	83 ec 0c             	sub    $0xc,%esp
80102564:	ff 75 f4             	pushl  -0xc(%ebp)
80102567:	e8 07 f6 ff ff       	call   80101b73 <iunlock>
8010256c:	83 c4 10             	add    $0x10,%esp
      return ip;
8010256f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102572:	e9 81 00 00 00       	jmp    801025f8 <namex+0x122>
    }
    if((next = dirlookup(ip, name, 0)) == 0){
80102577:	83 ec 04             	sub    $0x4,%esp
8010257a:	6a 00                	push   $0x0
8010257c:	ff 75 10             	pushl  0x10(%ebp)
8010257f:	ff 75 f4             	pushl  -0xc(%ebp)
80102582:	e8 11 fd ff ff       	call   80102298 <dirlookup>
80102587:	83 c4 10             	add    $0x10,%esp
8010258a:	89 45 f0             	mov    %eax,-0x10(%ebp)
8010258d:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80102591:	75 15                	jne    801025a8 <namex+0xd2>
      iunlockput(ip);
80102593:	83 ec 0c             	sub    $0xc,%esp
80102596:	ff 75 f4             	pushl  -0xc(%ebp)
80102599:	e8 3f f7 ff ff       	call   80101cdd <iunlockput>
8010259e:	83 c4 10             	add    $0x10,%esp
      return 0;
801025a1:	b8 00 00 00 00       	mov    $0x0,%eax
801025a6:	eb 50                	jmp    801025f8 <namex+0x122>
    }
    iunlockput(ip);
801025a8:	83 ec 0c             	sub    $0xc,%esp
801025ab:	ff 75 f4             	pushl  -0xc(%ebp)
801025ae:	e8 2a f7 ff ff       	call   80101cdd <iunlockput>
801025b3:	83 c4 10             	add    $0x10,%esp
    ip = next;
801025b6:	8b 45 f0             	mov    -0x10(%ebp),%eax
801025b9:	89 45 f4             	mov    %eax,-0xc(%ebp)
  while((path = skipelem(path, name)) != 0){
801025bc:	83 ec 08             	sub    $0x8,%esp
801025bf:	ff 75 10             	pushl  0x10(%ebp)
801025c2:	ff 75 08             	pushl  0x8(%ebp)
801025c5:	e8 68 fe ff ff       	call   80102432 <skipelem>
801025ca:	83 c4 10             	add    $0x10,%esp
801025cd:	89 45 08             	mov    %eax,0x8(%ebp)
801025d0:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
801025d4:	0f 85 44 ff ff ff    	jne    8010251e <namex+0x48>
  }
  if(nameiparent){
801025da:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
801025de:	74 15                	je     801025f5 <namex+0x11f>
    iput(ip);
801025e0:	83 ec 0c             	sub    $0xc,%esp
801025e3:	ff 75 f4             	pushl  -0xc(%ebp)
801025e6:	e8 fe f5 ff ff       	call   80101be9 <iput>
801025eb:	83 c4 10             	add    $0x10,%esp
    return 0;
801025ee:	b8 00 00 00 00       	mov    $0x0,%eax
801025f3:	eb 03                	jmp    801025f8 <namex+0x122>
  }
  return ip;
801025f5:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
801025f8:	c9                   	leave  
801025f9:	c3                   	ret    

801025fa <namei>:

struct inode*
namei(char *path)
{
801025fa:	f3 0f 1e fb          	endbr32 
801025fe:	55                   	push   %ebp
801025ff:	89 e5                	mov    %esp,%ebp
80102601:	83 ec 18             	sub    $0x18,%esp
  char name[DIRSIZ];
  return namex(path, 0, name);
80102604:	83 ec 04             	sub    $0x4,%esp
80102607:	8d 45 ea             	lea    -0x16(%ebp),%eax
8010260a:	50                   	push   %eax
8010260b:	6a 00                	push   $0x0
8010260d:	ff 75 08             	pushl  0x8(%ebp)
80102610:	e8 c1 fe ff ff       	call   801024d6 <namex>
80102615:	83 c4 10             	add    $0x10,%esp
}
80102618:	c9                   	leave  
80102619:	c3                   	ret    

8010261a <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
8010261a:	f3 0f 1e fb          	endbr32 
8010261e:	55                   	push   %ebp
8010261f:	89 e5                	mov    %esp,%ebp
80102621:	83 ec 08             	sub    $0x8,%esp
  return namex(path, 1, name);
80102624:	83 ec 04             	sub    $0x4,%esp
80102627:	ff 75 0c             	pushl  0xc(%ebp)
8010262a:	6a 01                	push   $0x1
8010262c:	ff 75 08             	pushl  0x8(%ebp)
8010262f:	e8 a2 fe ff ff       	call   801024d6 <namex>
80102634:	83 c4 10             	add    $0x10,%esp
}
80102637:	c9                   	leave  
80102638:	c3                   	ret    

80102639 <inb>:
{
80102639:	55                   	push   %ebp
8010263a:	89 e5                	mov    %esp,%ebp
8010263c:	83 ec 14             	sub    $0x14,%esp
8010263f:	8b 45 08             	mov    0x8(%ebp),%eax
80102642:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80102646:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
8010264a:	89 c2                	mov    %eax,%edx
8010264c:	ec                   	in     (%dx),%al
8010264d:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80102650:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
80102654:	c9                   	leave  
80102655:	c3                   	ret    

80102656 <insl>:
{
80102656:	55                   	push   %ebp
80102657:	89 e5                	mov    %esp,%ebp
80102659:	57                   	push   %edi
8010265a:	53                   	push   %ebx
  asm volatile("cld; rep insl" :
8010265b:	8b 55 08             	mov    0x8(%ebp),%edx
8010265e:	8b 4d 0c             	mov    0xc(%ebp),%ecx
80102661:	8b 45 10             	mov    0x10(%ebp),%eax
80102664:	89 cb                	mov    %ecx,%ebx
80102666:	89 df                	mov    %ebx,%edi
80102668:	89 c1                	mov    %eax,%ecx
8010266a:	fc                   	cld    
8010266b:	f3 6d                	rep insl (%dx),%es:(%edi)
8010266d:	89 c8                	mov    %ecx,%eax
8010266f:	89 fb                	mov    %edi,%ebx
80102671:	89 5d 0c             	mov    %ebx,0xc(%ebp)
80102674:	89 45 10             	mov    %eax,0x10(%ebp)
}
80102677:	90                   	nop
80102678:	5b                   	pop    %ebx
80102679:	5f                   	pop    %edi
8010267a:	5d                   	pop    %ebp
8010267b:	c3                   	ret    

8010267c <outb>:
{
8010267c:	55                   	push   %ebp
8010267d:	89 e5                	mov    %esp,%ebp
8010267f:	83 ec 08             	sub    $0x8,%esp
80102682:	8b 45 08             	mov    0x8(%ebp),%eax
80102685:	8b 55 0c             	mov    0xc(%ebp),%edx
80102688:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
8010268c:	89 d0                	mov    %edx,%eax
8010268e:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80102691:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
80102695:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
80102699:	ee                   	out    %al,(%dx)
}
8010269a:	90                   	nop
8010269b:	c9                   	leave  
8010269c:	c3                   	ret    

8010269d <outsl>:
{
8010269d:	55                   	push   %ebp
8010269e:	89 e5                	mov    %esp,%ebp
801026a0:	56                   	push   %esi
801026a1:	53                   	push   %ebx
  asm volatile("cld; rep outsl" :
801026a2:	8b 55 08             	mov    0x8(%ebp),%edx
801026a5:	8b 4d 0c             	mov    0xc(%ebp),%ecx
801026a8:	8b 45 10             	mov    0x10(%ebp),%eax
801026ab:	89 cb                	mov    %ecx,%ebx
801026ad:	89 de                	mov    %ebx,%esi
801026af:	89 c1                	mov    %eax,%ecx
801026b1:	fc                   	cld    
801026b2:	f3 6f                	rep outsl %ds:(%esi),(%dx)
801026b4:	89 c8                	mov    %ecx,%eax
801026b6:	89 f3                	mov    %esi,%ebx
801026b8:	89 5d 0c             	mov    %ebx,0xc(%ebp)
801026bb:	89 45 10             	mov    %eax,0x10(%ebp)
}
801026be:	90                   	nop
801026bf:	5b                   	pop    %ebx
801026c0:	5e                   	pop    %esi
801026c1:	5d                   	pop    %ebp
801026c2:	c3                   	ret    

801026c3 <idewait>:
static void idestart(struct buf*);

// Wait for IDE disk to become ready.
static int
idewait(int checkerr)
{
801026c3:	f3 0f 1e fb          	endbr32 
801026c7:	55                   	push   %ebp
801026c8:	89 e5                	mov    %esp,%ebp
801026ca:	83 ec 10             	sub    $0x10,%esp
  int r;

  while(((r = inb(0x1f7)) & (IDE_BSY|IDE_DRDY)) != IDE_DRDY) 
801026cd:	90                   	nop
801026ce:	68 f7 01 00 00       	push   $0x1f7
801026d3:	e8 61 ff ff ff       	call   80102639 <inb>
801026d8:	83 c4 04             	add    $0x4,%esp
801026db:	0f b6 c0             	movzbl %al,%eax
801026de:	89 45 fc             	mov    %eax,-0x4(%ebp)
801026e1:	8b 45 fc             	mov    -0x4(%ebp),%eax
801026e4:	25 c0 00 00 00       	and    $0xc0,%eax
801026e9:	83 f8 40             	cmp    $0x40,%eax
801026ec:	75 e0                	jne    801026ce <idewait+0xb>
    ;
  if(checkerr && (r & (IDE_DF|IDE_ERR)) != 0)
801026ee:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
801026f2:	74 11                	je     80102705 <idewait+0x42>
801026f4:	8b 45 fc             	mov    -0x4(%ebp),%eax
801026f7:	83 e0 21             	and    $0x21,%eax
801026fa:	85 c0                	test   %eax,%eax
801026fc:	74 07                	je     80102705 <idewait+0x42>
    return -1;
801026fe:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80102703:	eb 05                	jmp    8010270a <idewait+0x47>
  return 0;
80102705:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010270a:	c9                   	leave  
8010270b:	c3                   	ret    

8010270c <ideinit>:

void
ideinit(void)
{
8010270c:	f3 0f 1e fb          	endbr32 
80102710:	55                   	push   %ebp
80102711:	89 e5                	mov    %esp,%ebp
80102713:	83 ec 18             	sub    $0x18,%esp
  int i;
  
  initlock(&idelock, "ide");
80102716:	83 ec 08             	sub    $0x8,%esp
80102719:	68 06 8c 10 80       	push   $0x80108c06
8010271e:	68 20 c6 10 80       	push   $0x8010c620
80102723:	e8 5a 2b 00 00       	call   80105282 <initlock>
80102728:	83 c4 10             	add    $0x10,%esp
  picenable(IRQ_IDE);
8010272b:	83 ec 0c             	sub    $0xc,%esp
8010272e:	6a 0e                	push   $0xe
80102730:	e8 be 19 00 00       	call   801040f3 <picenable>
80102735:	83 c4 10             	add    $0x10,%esp
  ioapicenable(IRQ_IDE, ncpu - 1);
80102738:	a1 60 39 11 80       	mov    0x80113960,%eax
8010273d:	83 e8 01             	sub    $0x1,%eax
80102740:	83 ec 08             	sub    $0x8,%esp
80102743:	50                   	push   %eax
80102744:	6a 0e                	push   $0xe
80102746:	e8 8b 04 00 00       	call   80102bd6 <ioapicenable>
8010274b:	83 c4 10             	add    $0x10,%esp
  idewait(0);
8010274e:	83 ec 0c             	sub    $0xc,%esp
80102751:	6a 00                	push   $0x0
80102753:	e8 6b ff ff ff       	call   801026c3 <idewait>
80102758:	83 c4 10             	add    $0x10,%esp
  
  // Check if disk 1 is present
  outb(0x1f6, 0xe0 | (1<<4));
8010275b:	83 ec 08             	sub    $0x8,%esp
8010275e:	68 f0 00 00 00       	push   $0xf0
80102763:	68 f6 01 00 00       	push   $0x1f6
80102768:	e8 0f ff ff ff       	call   8010267c <outb>
8010276d:	83 c4 10             	add    $0x10,%esp
  for(i=0; i<1000; i++){
80102770:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80102777:	eb 24                	jmp    8010279d <ideinit+0x91>
    if(inb(0x1f7) != 0){
80102779:	83 ec 0c             	sub    $0xc,%esp
8010277c:	68 f7 01 00 00       	push   $0x1f7
80102781:	e8 b3 fe ff ff       	call   80102639 <inb>
80102786:	83 c4 10             	add    $0x10,%esp
80102789:	84 c0                	test   %al,%al
8010278b:	74 0c                	je     80102799 <ideinit+0x8d>
      havedisk1 = 1;
8010278d:	c7 05 58 c6 10 80 01 	movl   $0x1,0x8010c658
80102794:	00 00 00 
      break;
80102797:	eb 0d                	jmp    801027a6 <ideinit+0x9a>
  for(i=0; i<1000; i++){
80102799:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010279d:	81 7d f4 e7 03 00 00 	cmpl   $0x3e7,-0xc(%ebp)
801027a4:	7e d3                	jle    80102779 <ideinit+0x6d>
    }
  }
  
  // Switch back to disk 0.
  outb(0x1f6, 0xe0 | (0<<4));
801027a6:	83 ec 08             	sub    $0x8,%esp
801027a9:	68 e0 00 00 00       	push   $0xe0
801027ae:	68 f6 01 00 00       	push   $0x1f6
801027b3:	e8 c4 fe ff ff       	call   8010267c <outb>
801027b8:	83 c4 10             	add    $0x10,%esp
}
801027bb:	90                   	nop
801027bc:	c9                   	leave  
801027bd:	c3                   	ret    

801027be <idestart>:

// Start the request for b.  Caller must hold idelock.
static void
idestart(struct buf *b)
{
801027be:	f3 0f 1e fb          	endbr32 
801027c2:	55                   	push   %ebp
801027c3:	89 e5                	mov    %esp,%ebp
801027c5:	83 ec 18             	sub    $0x18,%esp
  if(b == 0)
801027c8:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
801027cc:	75 0d                	jne    801027db <idestart+0x1d>
    panic("idestart");
801027ce:	83 ec 0c             	sub    $0xc,%esp
801027d1:	68 0a 8c 10 80       	push   $0x80108c0a
801027d6:	e8 bc dd ff ff       	call   80100597 <panic>
  if(b->blockno >= FSSIZE)
801027db:	8b 45 08             	mov    0x8(%ebp),%eax
801027de:	8b 40 08             	mov    0x8(%eax),%eax
801027e1:	3d e7 03 00 00       	cmp    $0x3e7,%eax
801027e6:	76 0d                	jbe    801027f5 <idestart+0x37>
    panic("incorrect blockno");
801027e8:	83 ec 0c             	sub    $0xc,%esp
801027eb:	68 13 8c 10 80       	push   $0x80108c13
801027f0:	e8 a2 dd ff ff       	call   80100597 <panic>
  int sector_per_block =  BSIZE/SECTOR_SIZE;
801027f5:	c7 45 f4 01 00 00 00 	movl   $0x1,-0xc(%ebp)
  int sector = b->blockno * sector_per_block;
801027fc:	8b 45 08             	mov    0x8(%ebp),%eax
801027ff:	8b 50 08             	mov    0x8(%eax),%edx
80102802:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102805:	0f af c2             	imul   %edx,%eax
80102808:	89 45 f0             	mov    %eax,-0x10(%ebp)

  if (sector_per_block > 7) panic("idestart");
8010280b:	83 7d f4 07          	cmpl   $0x7,-0xc(%ebp)
8010280f:	7e 0d                	jle    8010281e <idestart+0x60>
80102811:	83 ec 0c             	sub    $0xc,%esp
80102814:	68 0a 8c 10 80       	push   $0x80108c0a
80102819:	e8 79 dd ff ff       	call   80100597 <panic>
  
  idewait(0);
8010281e:	83 ec 0c             	sub    $0xc,%esp
80102821:	6a 00                	push   $0x0
80102823:	e8 9b fe ff ff       	call   801026c3 <idewait>
80102828:	83 c4 10             	add    $0x10,%esp
  outb(0x3f6, 0);  // generate interrupt
8010282b:	83 ec 08             	sub    $0x8,%esp
8010282e:	6a 00                	push   $0x0
80102830:	68 f6 03 00 00       	push   $0x3f6
80102835:	e8 42 fe ff ff       	call   8010267c <outb>
8010283a:	83 c4 10             	add    $0x10,%esp
  outb(0x1f2, sector_per_block);  // number of sectors
8010283d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102840:	0f b6 c0             	movzbl %al,%eax
80102843:	83 ec 08             	sub    $0x8,%esp
80102846:	50                   	push   %eax
80102847:	68 f2 01 00 00       	push   $0x1f2
8010284c:	e8 2b fe ff ff       	call   8010267c <outb>
80102851:	83 c4 10             	add    $0x10,%esp
  outb(0x1f3, sector & 0xff);
80102854:	8b 45 f0             	mov    -0x10(%ebp),%eax
80102857:	0f b6 c0             	movzbl %al,%eax
8010285a:	83 ec 08             	sub    $0x8,%esp
8010285d:	50                   	push   %eax
8010285e:	68 f3 01 00 00       	push   $0x1f3
80102863:	e8 14 fe ff ff       	call   8010267c <outb>
80102868:	83 c4 10             	add    $0x10,%esp
  outb(0x1f4, (sector >> 8) & 0xff);
8010286b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010286e:	c1 f8 08             	sar    $0x8,%eax
80102871:	0f b6 c0             	movzbl %al,%eax
80102874:	83 ec 08             	sub    $0x8,%esp
80102877:	50                   	push   %eax
80102878:	68 f4 01 00 00       	push   $0x1f4
8010287d:	e8 fa fd ff ff       	call   8010267c <outb>
80102882:	83 c4 10             	add    $0x10,%esp
  outb(0x1f5, (sector >> 16) & 0xff);
80102885:	8b 45 f0             	mov    -0x10(%ebp),%eax
80102888:	c1 f8 10             	sar    $0x10,%eax
8010288b:	0f b6 c0             	movzbl %al,%eax
8010288e:	83 ec 08             	sub    $0x8,%esp
80102891:	50                   	push   %eax
80102892:	68 f5 01 00 00       	push   $0x1f5
80102897:	e8 e0 fd ff ff       	call   8010267c <outb>
8010289c:	83 c4 10             	add    $0x10,%esp
  outb(0x1f6, 0xe0 | ((b->dev&1)<<4) | ((sector>>24)&0x0f));
8010289f:	8b 45 08             	mov    0x8(%ebp),%eax
801028a2:	8b 40 04             	mov    0x4(%eax),%eax
801028a5:	c1 e0 04             	shl    $0x4,%eax
801028a8:	83 e0 10             	and    $0x10,%eax
801028ab:	89 c2                	mov    %eax,%edx
801028ad:	8b 45 f0             	mov    -0x10(%ebp),%eax
801028b0:	c1 f8 18             	sar    $0x18,%eax
801028b3:	83 e0 0f             	and    $0xf,%eax
801028b6:	09 d0                	or     %edx,%eax
801028b8:	83 c8 e0             	or     $0xffffffe0,%eax
801028bb:	0f b6 c0             	movzbl %al,%eax
801028be:	83 ec 08             	sub    $0x8,%esp
801028c1:	50                   	push   %eax
801028c2:	68 f6 01 00 00       	push   $0x1f6
801028c7:	e8 b0 fd ff ff       	call   8010267c <outb>
801028cc:	83 c4 10             	add    $0x10,%esp
  if(b->flags & B_DIRTY){
801028cf:	8b 45 08             	mov    0x8(%ebp),%eax
801028d2:	8b 00                	mov    (%eax),%eax
801028d4:	83 e0 04             	and    $0x4,%eax
801028d7:	85 c0                	test   %eax,%eax
801028d9:	74 30                	je     8010290b <idestart+0x14d>
    outb(0x1f7, IDE_CMD_WRITE);
801028db:	83 ec 08             	sub    $0x8,%esp
801028de:	6a 30                	push   $0x30
801028e0:	68 f7 01 00 00       	push   $0x1f7
801028e5:	e8 92 fd ff ff       	call   8010267c <outb>
801028ea:	83 c4 10             	add    $0x10,%esp
    outsl(0x1f0, b->data, BSIZE/4);
801028ed:	8b 45 08             	mov    0x8(%ebp),%eax
801028f0:	83 c0 18             	add    $0x18,%eax
801028f3:	83 ec 04             	sub    $0x4,%esp
801028f6:	68 80 00 00 00       	push   $0x80
801028fb:	50                   	push   %eax
801028fc:	68 f0 01 00 00       	push   $0x1f0
80102901:	e8 97 fd ff ff       	call   8010269d <outsl>
80102906:	83 c4 10             	add    $0x10,%esp
  } else {
    outb(0x1f7, IDE_CMD_READ);
  }
}
80102909:	eb 12                	jmp    8010291d <idestart+0x15f>
    outb(0x1f7, IDE_CMD_READ);
8010290b:	83 ec 08             	sub    $0x8,%esp
8010290e:	6a 20                	push   $0x20
80102910:	68 f7 01 00 00       	push   $0x1f7
80102915:	e8 62 fd ff ff       	call   8010267c <outb>
8010291a:	83 c4 10             	add    $0x10,%esp
}
8010291d:	90                   	nop
8010291e:	c9                   	leave  
8010291f:	c3                   	ret    

80102920 <ideintr>:

// Interrupt handler.
void
ideintr(void)
{
80102920:	f3 0f 1e fb          	endbr32 
80102924:	55                   	push   %ebp
80102925:	89 e5                	mov    %esp,%ebp
80102927:	83 ec 18             	sub    $0x18,%esp
  struct buf *b;

  // First queued buffer is the active request.
  acquire(&idelock);
8010292a:	83 ec 0c             	sub    $0xc,%esp
8010292d:	68 20 c6 10 80       	push   $0x8010c620
80102932:	e8 71 29 00 00       	call   801052a8 <acquire>
80102937:	83 c4 10             	add    $0x10,%esp
  if((b = idequeue) == 0){
8010293a:	a1 54 c6 10 80       	mov    0x8010c654,%eax
8010293f:	89 45 f4             	mov    %eax,-0xc(%ebp)
80102942:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80102946:	75 15                	jne    8010295d <ideintr+0x3d>
    release(&idelock);
80102948:	83 ec 0c             	sub    $0xc,%esp
8010294b:	68 20 c6 10 80       	push   $0x8010c620
80102950:	e8 be 29 00 00       	call   80105313 <release>
80102955:	83 c4 10             	add    $0x10,%esp
    // cprintf("spurious IDE interrupt\n");
    return;
80102958:	e9 9a 00 00 00       	jmp    801029f7 <ideintr+0xd7>
  }
  idequeue = b->qnext;
8010295d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102960:	8b 40 14             	mov    0x14(%eax),%eax
80102963:	a3 54 c6 10 80       	mov    %eax,0x8010c654

  // Read data if needed.
  if(!(b->flags & B_DIRTY) && idewait(1) >= 0)
80102968:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010296b:	8b 00                	mov    (%eax),%eax
8010296d:	83 e0 04             	and    $0x4,%eax
80102970:	85 c0                	test   %eax,%eax
80102972:	75 2d                	jne    801029a1 <ideintr+0x81>
80102974:	83 ec 0c             	sub    $0xc,%esp
80102977:	6a 01                	push   $0x1
80102979:	e8 45 fd ff ff       	call   801026c3 <idewait>
8010297e:	83 c4 10             	add    $0x10,%esp
80102981:	85 c0                	test   %eax,%eax
80102983:	78 1c                	js     801029a1 <ideintr+0x81>
    insl(0x1f0, b->data, BSIZE/4);
80102985:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102988:	83 c0 18             	add    $0x18,%eax
8010298b:	83 ec 04             	sub    $0x4,%esp
8010298e:	68 80 00 00 00       	push   $0x80
80102993:	50                   	push   %eax
80102994:	68 f0 01 00 00       	push   $0x1f0
80102999:	e8 b8 fc ff ff       	call   80102656 <insl>
8010299e:	83 c4 10             	add    $0x10,%esp
  
  // Wake process waiting for this buf.
  b->flags |= B_VALID;
801029a1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801029a4:	8b 00                	mov    (%eax),%eax
801029a6:	83 c8 02             	or     $0x2,%eax
801029a9:	89 c2                	mov    %eax,%edx
801029ab:	8b 45 f4             	mov    -0xc(%ebp),%eax
801029ae:	89 10                	mov    %edx,(%eax)
  b->flags &= ~B_DIRTY;
801029b0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801029b3:	8b 00                	mov    (%eax),%eax
801029b5:	83 e0 fb             	and    $0xfffffffb,%eax
801029b8:	89 c2                	mov    %eax,%edx
801029ba:	8b 45 f4             	mov    -0xc(%ebp),%eax
801029bd:	89 10                	mov    %edx,(%eax)
  wakeup(b);
801029bf:	83 ec 0c             	sub    $0xc,%esp
801029c2:	ff 75 f4             	pushl  -0xc(%ebp)
801029c5:	e8 bf 26 00 00       	call   80105089 <wakeup>
801029ca:	83 c4 10             	add    $0x10,%esp
  
  // Start disk on next buf in queue.
  if(idequeue != 0)
801029cd:	a1 54 c6 10 80       	mov    0x8010c654,%eax
801029d2:	85 c0                	test   %eax,%eax
801029d4:	74 11                	je     801029e7 <ideintr+0xc7>
    idestart(idequeue);
801029d6:	a1 54 c6 10 80       	mov    0x8010c654,%eax
801029db:	83 ec 0c             	sub    $0xc,%esp
801029de:	50                   	push   %eax
801029df:	e8 da fd ff ff       	call   801027be <idestart>
801029e4:	83 c4 10             	add    $0x10,%esp

  release(&idelock);
801029e7:	83 ec 0c             	sub    $0xc,%esp
801029ea:	68 20 c6 10 80       	push   $0x8010c620
801029ef:	e8 1f 29 00 00       	call   80105313 <release>
801029f4:	83 c4 10             	add    $0x10,%esp
}
801029f7:	c9                   	leave  
801029f8:	c3                   	ret    

801029f9 <iderw>:
// Sync buf with disk. 
// If B_DIRTY is set, write buf to disk, clear B_DIRTY, set B_VALID.
// Else if B_VALID is not set, read buf from disk, set B_VALID.
void
iderw(struct buf *b)
{
801029f9:	f3 0f 1e fb          	endbr32 
801029fd:	55                   	push   %ebp
801029fe:	89 e5                	mov    %esp,%ebp
80102a00:	83 ec 18             	sub    $0x18,%esp
  struct buf **pp;

  if(!(b->flags & B_BUSY))
80102a03:	8b 45 08             	mov    0x8(%ebp),%eax
80102a06:	8b 00                	mov    (%eax),%eax
80102a08:	83 e0 01             	and    $0x1,%eax
80102a0b:	85 c0                	test   %eax,%eax
80102a0d:	75 0d                	jne    80102a1c <iderw+0x23>
    panic("iderw: buf not busy");
80102a0f:	83 ec 0c             	sub    $0xc,%esp
80102a12:	68 25 8c 10 80       	push   $0x80108c25
80102a17:	e8 7b db ff ff       	call   80100597 <panic>
  if((b->flags & (B_VALID|B_DIRTY)) == B_VALID)
80102a1c:	8b 45 08             	mov    0x8(%ebp),%eax
80102a1f:	8b 00                	mov    (%eax),%eax
80102a21:	83 e0 06             	and    $0x6,%eax
80102a24:	83 f8 02             	cmp    $0x2,%eax
80102a27:	75 0d                	jne    80102a36 <iderw+0x3d>
    panic("iderw: nothing to do");
80102a29:	83 ec 0c             	sub    $0xc,%esp
80102a2c:	68 39 8c 10 80       	push   $0x80108c39
80102a31:	e8 61 db ff ff       	call   80100597 <panic>
  if(b->dev != 0 && !havedisk1)
80102a36:	8b 45 08             	mov    0x8(%ebp),%eax
80102a39:	8b 40 04             	mov    0x4(%eax),%eax
80102a3c:	85 c0                	test   %eax,%eax
80102a3e:	74 16                	je     80102a56 <iderw+0x5d>
80102a40:	a1 58 c6 10 80       	mov    0x8010c658,%eax
80102a45:	85 c0                	test   %eax,%eax
80102a47:	75 0d                	jne    80102a56 <iderw+0x5d>
    panic("iderw: ide disk 1 not present");
80102a49:	83 ec 0c             	sub    $0xc,%esp
80102a4c:	68 4e 8c 10 80       	push   $0x80108c4e
80102a51:	e8 41 db ff ff       	call   80100597 <panic>

  acquire(&idelock);  //DOC:acquire-lock
80102a56:	83 ec 0c             	sub    $0xc,%esp
80102a59:	68 20 c6 10 80       	push   $0x8010c620
80102a5e:	e8 45 28 00 00       	call   801052a8 <acquire>
80102a63:	83 c4 10             	add    $0x10,%esp

  // Append b to idequeue.
  b->qnext = 0;
80102a66:	8b 45 08             	mov    0x8(%ebp),%eax
80102a69:	c7 40 14 00 00 00 00 	movl   $0x0,0x14(%eax)
  for(pp=&idequeue; *pp; pp=&(*pp)->qnext)  //DOC:insert-queue
80102a70:	c7 45 f4 54 c6 10 80 	movl   $0x8010c654,-0xc(%ebp)
80102a77:	eb 0b                	jmp    80102a84 <iderw+0x8b>
80102a79:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102a7c:	8b 00                	mov    (%eax),%eax
80102a7e:	83 c0 14             	add    $0x14,%eax
80102a81:	89 45 f4             	mov    %eax,-0xc(%ebp)
80102a84:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102a87:	8b 00                	mov    (%eax),%eax
80102a89:	85 c0                	test   %eax,%eax
80102a8b:	75 ec                	jne    80102a79 <iderw+0x80>
    ;
  *pp = b;
80102a8d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102a90:	8b 55 08             	mov    0x8(%ebp),%edx
80102a93:	89 10                	mov    %edx,(%eax)
  
  // Start disk if necessary.
  if(idequeue == b)
80102a95:	a1 54 c6 10 80       	mov    0x8010c654,%eax
80102a9a:	39 45 08             	cmp    %eax,0x8(%ebp)
80102a9d:	75 23                	jne    80102ac2 <iderw+0xc9>
    idestart(b);
80102a9f:	83 ec 0c             	sub    $0xc,%esp
80102aa2:	ff 75 08             	pushl  0x8(%ebp)
80102aa5:	e8 14 fd ff ff       	call   801027be <idestart>
80102aaa:	83 c4 10             	add    $0x10,%esp
  
  // Wait for request to finish.
  while((b->flags & (B_VALID|B_DIRTY)) != B_VALID){
80102aad:	eb 13                	jmp    80102ac2 <iderw+0xc9>
    sleep(b, &idelock);
80102aaf:	83 ec 08             	sub    $0x8,%esp
80102ab2:	68 20 c6 10 80       	push   $0x8010c620
80102ab7:	ff 75 08             	pushl  0x8(%ebp)
80102aba:	e8 d6 24 00 00       	call   80104f95 <sleep>
80102abf:	83 c4 10             	add    $0x10,%esp
  while((b->flags & (B_VALID|B_DIRTY)) != B_VALID){
80102ac2:	8b 45 08             	mov    0x8(%ebp),%eax
80102ac5:	8b 00                	mov    (%eax),%eax
80102ac7:	83 e0 06             	and    $0x6,%eax
80102aca:	83 f8 02             	cmp    $0x2,%eax
80102acd:	75 e0                	jne    80102aaf <iderw+0xb6>
  }

  release(&idelock);
80102acf:	83 ec 0c             	sub    $0xc,%esp
80102ad2:	68 20 c6 10 80       	push   $0x8010c620
80102ad7:	e8 37 28 00 00       	call   80105313 <release>
80102adc:	83 c4 10             	add    $0x10,%esp
}
80102adf:	90                   	nop
80102ae0:	c9                   	leave  
80102ae1:	c3                   	ret    

80102ae2 <ioapicread>:
  uint data;
};

static uint
ioapicread(int reg)
{
80102ae2:	f3 0f 1e fb          	endbr32 
80102ae6:	55                   	push   %ebp
80102ae7:	89 e5                	mov    %esp,%ebp
  ioapic->reg = reg;
80102ae9:	a1 34 32 11 80       	mov    0x80113234,%eax
80102aee:	8b 55 08             	mov    0x8(%ebp),%edx
80102af1:	89 10                	mov    %edx,(%eax)
  return ioapic->data;
80102af3:	a1 34 32 11 80       	mov    0x80113234,%eax
80102af8:	8b 40 10             	mov    0x10(%eax),%eax
}
80102afb:	5d                   	pop    %ebp
80102afc:	c3                   	ret    

80102afd <ioapicwrite>:

static void
ioapicwrite(int reg, uint data)
{
80102afd:	f3 0f 1e fb          	endbr32 
80102b01:	55                   	push   %ebp
80102b02:	89 e5                	mov    %esp,%ebp
  ioapic->reg = reg;
80102b04:	a1 34 32 11 80       	mov    0x80113234,%eax
80102b09:	8b 55 08             	mov    0x8(%ebp),%edx
80102b0c:	89 10                	mov    %edx,(%eax)
  ioapic->data = data;
80102b0e:	a1 34 32 11 80       	mov    0x80113234,%eax
80102b13:	8b 55 0c             	mov    0xc(%ebp),%edx
80102b16:	89 50 10             	mov    %edx,0x10(%eax)
}
80102b19:	90                   	nop
80102b1a:	5d                   	pop    %ebp
80102b1b:	c3                   	ret    

80102b1c <ioapicinit>:

void
ioapicinit(void)
{
80102b1c:	f3 0f 1e fb          	endbr32 
80102b20:	55                   	push   %ebp
80102b21:	89 e5                	mov    %esp,%ebp
80102b23:	83 ec 18             	sub    $0x18,%esp
  int i, id, maxintr;

  if(!ismp)
80102b26:	a1 64 33 11 80       	mov    0x80113364,%eax
80102b2b:	85 c0                	test   %eax,%eax
80102b2d:	0f 84 a0 00 00 00    	je     80102bd3 <ioapicinit+0xb7>
    return;

  ioapic = (volatile struct ioapic*)IOAPIC;
80102b33:	c7 05 34 32 11 80 00 	movl   $0xfec00000,0x80113234
80102b3a:	00 c0 fe 
  maxintr = (ioapicread(REG_VER) >> 16) & 0xFF;
80102b3d:	6a 01                	push   $0x1
80102b3f:	e8 9e ff ff ff       	call   80102ae2 <ioapicread>
80102b44:	83 c4 04             	add    $0x4,%esp
80102b47:	c1 e8 10             	shr    $0x10,%eax
80102b4a:	25 ff 00 00 00       	and    $0xff,%eax
80102b4f:	89 45 f0             	mov    %eax,-0x10(%ebp)
  id = ioapicread(REG_ID) >> 24;
80102b52:	6a 00                	push   $0x0
80102b54:	e8 89 ff ff ff       	call   80102ae2 <ioapicread>
80102b59:	83 c4 04             	add    $0x4,%esp
80102b5c:	c1 e8 18             	shr    $0x18,%eax
80102b5f:	89 45 ec             	mov    %eax,-0x14(%ebp)
  if(id != ioapicid)
80102b62:	0f b6 05 60 33 11 80 	movzbl 0x80113360,%eax
80102b69:	0f b6 c0             	movzbl %al,%eax
80102b6c:	39 45 ec             	cmp    %eax,-0x14(%ebp)
80102b6f:	74 10                	je     80102b81 <ioapicinit+0x65>
    cprintf("ioapicinit: id isn't equal to ioapicid; not a MP\n");
80102b71:	83 ec 0c             	sub    $0xc,%esp
80102b74:	68 6c 8c 10 80       	push   $0x80108c6c
80102b79:	e8 60 d8 ff ff       	call   801003de <cprintf>
80102b7e:	83 c4 10             	add    $0x10,%esp

  // Mark all interrupts edge-triggered, active high, disabled,
  // and not routed to any CPUs.
  for(i = 0; i <= maxintr; i++){
80102b81:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80102b88:	eb 3f                	jmp    80102bc9 <ioapicinit+0xad>
    ioapicwrite(REG_TABLE+2*i, INT_DISABLED | (T_IRQ0 + i));
80102b8a:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102b8d:	83 c0 20             	add    $0x20,%eax
80102b90:	0d 00 00 01 00       	or     $0x10000,%eax
80102b95:	89 c2                	mov    %eax,%edx
80102b97:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102b9a:	83 c0 08             	add    $0x8,%eax
80102b9d:	01 c0                	add    %eax,%eax
80102b9f:	83 ec 08             	sub    $0x8,%esp
80102ba2:	52                   	push   %edx
80102ba3:	50                   	push   %eax
80102ba4:	e8 54 ff ff ff       	call   80102afd <ioapicwrite>
80102ba9:	83 c4 10             	add    $0x10,%esp
    ioapicwrite(REG_TABLE+2*i+1, 0);
80102bac:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102baf:	83 c0 08             	add    $0x8,%eax
80102bb2:	01 c0                	add    %eax,%eax
80102bb4:	83 c0 01             	add    $0x1,%eax
80102bb7:	83 ec 08             	sub    $0x8,%esp
80102bba:	6a 00                	push   $0x0
80102bbc:	50                   	push   %eax
80102bbd:	e8 3b ff ff ff       	call   80102afd <ioapicwrite>
80102bc2:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i <= maxintr; i++){
80102bc5:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80102bc9:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102bcc:	3b 45 f0             	cmp    -0x10(%ebp),%eax
80102bcf:	7e b9                	jle    80102b8a <ioapicinit+0x6e>
80102bd1:	eb 01                	jmp    80102bd4 <ioapicinit+0xb8>
    return;
80102bd3:	90                   	nop
  }
}
80102bd4:	c9                   	leave  
80102bd5:	c3                   	ret    

80102bd6 <ioapicenable>:

void
ioapicenable(int irq, int cpunum)
{
80102bd6:	f3 0f 1e fb          	endbr32 
80102bda:	55                   	push   %ebp
80102bdb:	89 e5                	mov    %esp,%ebp
  if(!ismp)
80102bdd:	a1 64 33 11 80       	mov    0x80113364,%eax
80102be2:	85 c0                	test   %eax,%eax
80102be4:	74 39                	je     80102c1f <ioapicenable+0x49>
    return;

  // Mark interrupt edge-triggered, active high,
  // enabled, and routed to the given cpunum,
  // which happens to be that cpu's APIC ID.
  ioapicwrite(REG_TABLE+2*irq, T_IRQ0 + irq);
80102be6:	8b 45 08             	mov    0x8(%ebp),%eax
80102be9:	83 c0 20             	add    $0x20,%eax
80102bec:	89 c2                	mov    %eax,%edx
80102bee:	8b 45 08             	mov    0x8(%ebp),%eax
80102bf1:	83 c0 08             	add    $0x8,%eax
80102bf4:	01 c0                	add    %eax,%eax
80102bf6:	52                   	push   %edx
80102bf7:	50                   	push   %eax
80102bf8:	e8 00 ff ff ff       	call   80102afd <ioapicwrite>
80102bfd:	83 c4 08             	add    $0x8,%esp
  ioapicwrite(REG_TABLE+2*irq+1, cpunum << 24);
80102c00:	8b 45 0c             	mov    0xc(%ebp),%eax
80102c03:	c1 e0 18             	shl    $0x18,%eax
80102c06:	89 c2                	mov    %eax,%edx
80102c08:	8b 45 08             	mov    0x8(%ebp),%eax
80102c0b:	83 c0 08             	add    $0x8,%eax
80102c0e:	01 c0                	add    %eax,%eax
80102c10:	83 c0 01             	add    $0x1,%eax
80102c13:	52                   	push   %edx
80102c14:	50                   	push   %eax
80102c15:	e8 e3 fe ff ff       	call   80102afd <ioapicwrite>
80102c1a:	83 c4 08             	add    $0x8,%esp
80102c1d:	eb 01                	jmp    80102c20 <ioapicenable+0x4a>
    return;
80102c1f:	90                   	nop
}
80102c20:	c9                   	leave  
80102c21:	c3                   	ret    

80102c22 <v2p>:
#define KERNBASE 0x80000000         // First kernel virtual address
#define KERNLINK (KERNBASE+EXTMEM)  // Address where kernel is linked

#ifndef __ASSEMBLER__

static inline uint v2p(void *a) { return ((uint) (a))  - KERNBASE; }
80102c22:	55                   	push   %ebp
80102c23:	89 e5                	mov    %esp,%ebp
80102c25:	8b 45 08             	mov    0x8(%ebp),%eax
80102c28:	05 00 00 00 80       	add    $0x80000000,%eax
80102c2d:	5d                   	pop    %ebp
80102c2e:	c3                   	ret    

80102c2f <kinit1>:
// the pages mapped by entrypgdir on free list.
// 2. main() calls kinit2() with the rest of the physical pages
// after installing a full page table that maps them on all cores.
void
kinit1(void *vstart, void *vend)
{
80102c2f:	f3 0f 1e fb          	endbr32 
80102c33:	55                   	push   %ebp
80102c34:	89 e5                	mov    %esp,%ebp
80102c36:	83 ec 08             	sub    $0x8,%esp
  initlock(&kmem.lock, "kmem");
80102c39:	83 ec 08             	sub    $0x8,%esp
80102c3c:	68 9e 8c 10 80       	push   $0x80108c9e
80102c41:	68 40 32 11 80       	push   $0x80113240
80102c46:	e8 37 26 00 00       	call   80105282 <initlock>
80102c4b:	83 c4 10             	add    $0x10,%esp
  kmem.use_lock = 0;
80102c4e:	c7 05 74 32 11 80 00 	movl   $0x0,0x80113274
80102c55:	00 00 00 
  freerange(vstart, vend);
80102c58:	83 ec 08             	sub    $0x8,%esp
80102c5b:	ff 75 0c             	pushl  0xc(%ebp)
80102c5e:	ff 75 08             	pushl  0x8(%ebp)
80102c61:	e8 2e 00 00 00       	call   80102c94 <freerange>
80102c66:	83 c4 10             	add    $0x10,%esp
}
80102c69:	90                   	nop
80102c6a:	c9                   	leave  
80102c6b:	c3                   	ret    

80102c6c <kinit2>:

void
kinit2(void *vstart, void *vend)
{
80102c6c:	f3 0f 1e fb          	endbr32 
80102c70:	55                   	push   %ebp
80102c71:	89 e5                	mov    %esp,%ebp
80102c73:	83 ec 08             	sub    $0x8,%esp
  freerange(vstart, vend);
80102c76:	83 ec 08             	sub    $0x8,%esp
80102c79:	ff 75 0c             	pushl  0xc(%ebp)
80102c7c:	ff 75 08             	pushl  0x8(%ebp)
80102c7f:	e8 10 00 00 00       	call   80102c94 <freerange>
80102c84:	83 c4 10             	add    $0x10,%esp
  kmem.use_lock = 1;
80102c87:	c7 05 74 32 11 80 01 	movl   $0x1,0x80113274
80102c8e:	00 00 00 
}
80102c91:	90                   	nop
80102c92:	c9                   	leave  
80102c93:	c3                   	ret    

80102c94 <freerange>:

void
freerange(void *vstart, void *vend)
{
80102c94:	f3 0f 1e fb          	endbr32 
80102c98:	55                   	push   %ebp
80102c99:	89 e5                	mov    %esp,%ebp
80102c9b:	83 ec 18             	sub    $0x18,%esp
  char *p;
  p = (char*)PGROUNDUP((uint)vstart);
80102c9e:	8b 45 08             	mov    0x8(%ebp),%eax
80102ca1:	05 ff 0f 00 00       	add    $0xfff,%eax
80102ca6:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80102cab:	89 45 f4             	mov    %eax,-0xc(%ebp)
  for(; p + PGSIZE <= (char*)vend; p += PGSIZE)
80102cae:	eb 15                	jmp    80102cc5 <freerange+0x31>
    kfree(p);
80102cb0:	83 ec 0c             	sub    $0xc,%esp
80102cb3:	ff 75 f4             	pushl  -0xc(%ebp)
80102cb6:	e8 1b 00 00 00       	call   80102cd6 <kfree>
80102cbb:	83 c4 10             	add    $0x10,%esp
  for(; p + PGSIZE <= (char*)vend; p += PGSIZE)
80102cbe:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80102cc5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102cc8:	05 00 10 00 00       	add    $0x1000,%eax
80102ccd:	39 45 0c             	cmp    %eax,0xc(%ebp)
80102cd0:	73 de                	jae    80102cb0 <freerange+0x1c>
}
80102cd2:	90                   	nop
80102cd3:	90                   	nop
80102cd4:	c9                   	leave  
80102cd5:	c3                   	ret    

80102cd6 <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(char *v)
{
80102cd6:	f3 0f 1e fb          	endbr32 
80102cda:	55                   	push   %ebp
80102cdb:	89 e5                	mov    %esp,%ebp
80102cdd:	83 ec 18             	sub    $0x18,%esp
  struct run *r;

  if((uint)v % PGSIZE || v < end || v2p(v) >= PHYSTOP)
80102ce0:	8b 45 08             	mov    0x8(%ebp),%eax
80102ce3:	25 ff 0f 00 00       	and    $0xfff,%eax
80102ce8:	85 c0                	test   %eax,%eax
80102cea:	75 1b                	jne    80102d07 <kfree+0x31>
80102cec:	81 7d 08 5c 61 11 80 	cmpl   $0x8011615c,0x8(%ebp)
80102cf3:	72 12                	jb     80102d07 <kfree+0x31>
80102cf5:	ff 75 08             	pushl  0x8(%ebp)
80102cf8:	e8 25 ff ff ff       	call   80102c22 <v2p>
80102cfd:	83 c4 04             	add    $0x4,%esp
80102d00:	3d ff ff ff 0d       	cmp    $0xdffffff,%eax
80102d05:	76 0d                	jbe    80102d14 <kfree+0x3e>
    panic("kfree");
80102d07:	83 ec 0c             	sub    $0xc,%esp
80102d0a:	68 a3 8c 10 80       	push   $0x80108ca3
80102d0f:	e8 83 d8 ff ff       	call   80100597 <panic>

  // Fill with junk to catch dangling refs.
  memset(v, 1, PGSIZE);
80102d14:	83 ec 04             	sub    $0x4,%esp
80102d17:	68 00 10 00 00       	push   $0x1000
80102d1c:	6a 01                	push   $0x1
80102d1e:	ff 75 08             	pushl  0x8(%ebp)
80102d21:	e8 fe 27 00 00       	call   80105524 <memset>
80102d26:	83 c4 10             	add    $0x10,%esp

  if(kmem.use_lock)
80102d29:	a1 74 32 11 80       	mov    0x80113274,%eax
80102d2e:	85 c0                	test   %eax,%eax
80102d30:	74 10                	je     80102d42 <kfree+0x6c>
    acquire(&kmem.lock);
80102d32:	83 ec 0c             	sub    $0xc,%esp
80102d35:	68 40 32 11 80       	push   $0x80113240
80102d3a:	e8 69 25 00 00       	call   801052a8 <acquire>
80102d3f:	83 c4 10             	add    $0x10,%esp
  r = (struct run*)v;
80102d42:	8b 45 08             	mov    0x8(%ebp),%eax
80102d45:	89 45 f4             	mov    %eax,-0xc(%ebp)
  r->next = kmem.freelist;
80102d48:	8b 15 78 32 11 80    	mov    0x80113278,%edx
80102d4e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102d51:	89 10                	mov    %edx,(%eax)
  kmem.freelist = r;
80102d53:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102d56:	a3 78 32 11 80       	mov    %eax,0x80113278
  free_frame_cnt++; // CPS3250
80102d5b:	a1 5c c6 10 80       	mov    0x8010c65c,%eax
80102d60:	83 c0 01             	add    $0x1,%eax
80102d63:	a3 5c c6 10 80       	mov    %eax,0x8010c65c
  if(kmem.use_lock)
80102d68:	a1 74 32 11 80       	mov    0x80113274,%eax
80102d6d:	85 c0                	test   %eax,%eax
80102d6f:	74 10                	je     80102d81 <kfree+0xab>
    release(&kmem.lock);
80102d71:	83 ec 0c             	sub    $0xc,%esp
80102d74:	68 40 32 11 80       	push   $0x80113240
80102d79:	e8 95 25 00 00       	call   80105313 <release>
80102d7e:	83 c4 10             	add    $0x10,%esp
}
80102d81:	90                   	nop
80102d82:	c9                   	leave  
80102d83:	c3                   	ret    

80102d84 <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
char*
kalloc(void)
{
80102d84:	f3 0f 1e fb          	endbr32 
80102d88:	55                   	push   %ebp
80102d89:	89 e5                	mov    %esp,%ebp
80102d8b:	83 ec 18             	sub    $0x18,%esp
  struct run *r;

  if(kmem.use_lock)
80102d8e:	a1 74 32 11 80       	mov    0x80113274,%eax
80102d93:	85 c0                	test   %eax,%eax
80102d95:	74 10                	je     80102da7 <kalloc+0x23>
    acquire(&kmem.lock);
80102d97:	83 ec 0c             	sub    $0xc,%esp
80102d9a:	68 40 32 11 80       	push   $0x80113240
80102d9f:	e8 04 25 00 00       	call   801052a8 <acquire>
80102da4:	83 c4 10             	add    $0x10,%esp
  r = kmem.freelist;
80102da7:	a1 78 32 11 80       	mov    0x80113278,%eax
80102dac:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(r)
80102daf:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80102db3:	74 17                	je     80102dcc <kalloc+0x48>
  {
    free_frame_cnt--; // CPS3250
80102db5:	a1 5c c6 10 80       	mov    0x8010c65c,%eax
80102dba:	83 e8 01             	sub    $0x1,%eax
80102dbd:	a3 5c c6 10 80       	mov    %eax,0x8010c65c
    kmem.freelist = r->next;
80102dc2:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102dc5:	8b 00                	mov    (%eax),%eax
80102dc7:	a3 78 32 11 80       	mov    %eax,0x80113278
  }
  if(kmem.use_lock)
80102dcc:	a1 74 32 11 80       	mov    0x80113274,%eax
80102dd1:	85 c0                	test   %eax,%eax
80102dd3:	74 10                	je     80102de5 <kalloc+0x61>
    release(&kmem.lock);
80102dd5:	83 ec 0c             	sub    $0xc,%esp
80102dd8:	68 40 32 11 80       	push   $0x80113240
80102ddd:	e8 31 25 00 00       	call   80105313 <release>
80102de2:	83 c4 10             	add    $0x10,%esp
  return (char*)r;
80102de5:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80102de8:	c9                   	leave  
80102de9:	c3                   	ret    

80102dea <inb>:
{
80102dea:	55                   	push   %ebp
80102deb:	89 e5                	mov    %esp,%ebp
80102ded:	83 ec 14             	sub    $0x14,%esp
80102df0:	8b 45 08             	mov    0x8(%ebp),%eax
80102df3:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80102df7:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
80102dfb:	89 c2                	mov    %eax,%edx
80102dfd:	ec                   	in     (%dx),%al
80102dfe:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80102e01:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
80102e05:	c9                   	leave  
80102e06:	c3                   	ret    

80102e07 <kbdgetc>:
#include "defs.h"
#include "kbd.h"

int
kbdgetc(void)
{
80102e07:	f3 0f 1e fb          	endbr32 
80102e0b:	55                   	push   %ebp
80102e0c:	89 e5                	mov    %esp,%ebp
80102e0e:	83 ec 10             	sub    $0x10,%esp
  static uchar *charcode[4] = {
    normalmap, shiftmap, ctlmap, ctlmap
  };
  uint st, data, c;

  st = inb(KBSTATP);
80102e11:	6a 64                	push   $0x64
80102e13:	e8 d2 ff ff ff       	call   80102dea <inb>
80102e18:	83 c4 04             	add    $0x4,%esp
80102e1b:	0f b6 c0             	movzbl %al,%eax
80102e1e:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if((st & KBS_DIB) == 0)
80102e21:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102e24:	83 e0 01             	and    $0x1,%eax
80102e27:	85 c0                	test   %eax,%eax
80102e29:	75 0a                	jne    80102e35 <kbdgetc+0x2e>
    return -1;
80102e2b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80102e30:	e9 23 01 00 00       	jmp    80102f58 <kbdgetc+0x151>
  data = inb(KBDATAP);
80102e35:	6a 60                	push   $0x60
80102e37:	e8 ae ff ff ff       	call   80102dea <inb>
80102e3c:	83 c4 04             	add    $0x4,%esp
80102e3f:	0f b6 c0             	movzbl %al,%eax
80102e42:	89 45 fc             	mov    %eax,-0x4(%ebp)

  if(data == 0xE0){
80102e45:	81 7d fc e0 00 00 00 	cmpl   $0xe0,-0x4(%ebp)
80102e4c:	75 17                	jne    80102e65 <kbdgetc+0x5e>
    shift |= E0ESC;
80102e4e:	a1 60 c6 10 80       	mov    0x8010c660,%eax
80102e53:	83 c8 40             	or     $0x40,%eax
80102e56:	a3 60 c6 10 80       	mov    %eax,0x8010c660
    return 0;
80102e5b:	b8 00 00 00 00       	mov    $0x0,%eax
80102e60:	e9 f3 00 00 00       	jmp    80102f58 <kbdgetc+0x151>
  } else if(data & 0x80){
80102e65:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102e68:	25 80 00 00 00       	and    $0x80,%eax
80102e6d:	85 c0                	test   %eax,%eax
80102e6f:	74 45                	je     80102eb6 <kbdgetc+0xaf>
    // Key released
    data = (shift & E0ESC ? data : data & 0x7F);
80102e71:	a1 60 c6 10 80       	mov    0x8010c660,%eax
80102e76:	83 e0 40             	and    $0x40,%eax
80102e79:	85 c0                	test   %eax,%eax
80102e7b:	75 08                	jne    80102e85 <kbdgetc+0x7e>
80102e7d:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102e80:	83 e0 7f             	and    $0x7f,%eax
80102e83:	eb 03                	jmp    80102e88 <kbdgetc+0x81>
80102e85:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102e88:	89 45 fc             	mov    %eax,-0x4(%ebp)
    shift &= ~(shiftcode[data] | E0ESC);
80102e8b:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102e8e:	05 20 a0 10 80       	add    $0x8010a020,%eax
80102e93:	0f b6 00             	movzbl (%eax),%eax
80102e96:	83 c8 40             	or     $0x40,%eax
80102e99:	0f b6 c0             	movzbl %al,%eax
80102e9c:	f7 d0                	not    %eax
80102e9e:	89 c2                	mov    %eax,%edx
80102ea0:	a1 60 c6 10 80       	mov    0x8010c660,%eax
80102ea5:	21 d0                	and    %edx,%eax
80102ea7:	a3 60 c6 10 80       	mov    %eax,0x8010c660
    return 0;
80102eac:	b8 00 00 00 00       	mov    $0x0,%eax
80102eb1:	e9 a2 00 00 00       	jmp    80102f58 <kbdgetc+0x151>
  } else if(shift & E0ESC){
80102eb6:	a1 60 c6 10 80       	mov    0x8010c660,%eax
80102ebb:	83 e0 40             	and    $0x40,%eax
80102ebe:	85 c0                	test   %eax,%eax
80102ec0:	74 14                	je     80102ed6 <kbdgetc+0xcf>
    // Last character was an E0 escape; or with 0x80
    data |= 0x80;
80102ec2:	81 4d fc 80 00 00 00 	orl    $0x80,-0x4(%ebp)
    shift &= ~E0ESC;
80102ec9:	a1 60 c6 10 80       	mov    0x8010c660,%eax
80102ece:	83 e0 bf             	and    $0xffffffbf,%eax
80102ed1:	a3 60 c6 10 80       	mov    %eax,0x8010c660
  }

  shift |= shiftcode[data];
80102ed6:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102ed9:	05 20 a0 10 80       	add    $0x8010a020,%eax
80102ede:	0f b6 00             	movzbl (%eax),%eax
80102ee1:	0f b6 d0             	movzbl %al,%edx
80102ee4:	a1 60 c6 10 80       	mov    0x8010c660,%eax
80102ee9:	09 d0                	or     %edx,%eax
80102eeb:	a3 60 c6 10 80       	mov    %eax,0x8010c660
  shift ^= togglecode[data];
80102ef0:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102ef3:	05 20 a1 10 80       	add    $0x8010a120,%eax
80102ef8:	0f b6 00             	movzbl (%eax),%eax
80102efb:	0f b6 d0             	movzbl %al,%edx
80102efe:	a1 60 c6 10 80       	mov    0x8010c660,%eax
80102f03:	31 d0                	xor    %edx,%eax
80102f05:	a3 60 c6 10 80       	mov    %eax,0x8010c660
  c = charcode[shift & (CTL | SHIFT)][data];
80102f0a:	a1 60 c6 10 80       	mov    0x8010c660,%eax
80102f0f:	83 e0 03             	and    $0x3,%eax
80102f12:	8b 14 85 20 a5 10 80 	mov    -0x7fef5ae0(,%eax,4),%edx
80102f19:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102f1c:	01 d0                	add    %edx,%eax
80102f1e:	0f b6 00             	movzbl (%eax),%eax
80102f21:	0f b6 c0             	movzbl %al,%eax
80102f24:	89 45 f8             	mov    %eax,-0x8(%ebp)
  if(shift & CAPSLOCK){
80102f27:	a1 60 c6 10 80       	mov    0x8010c660,%eax
80102f2c:	83 e0 08             	and    $0x8,%eax
80102f2f:	85 c0                	test   %eax,%eax
80102f31:	74 22                	je     80102f55 <kbdgetc+0x14e>
    if('a' <= c && c <= 'z')
80102f33:	83 7d f8 60          	cmpl   $0x60,-0x8(%ebp)
80102f37:	76 0c                	jbe    80102f45 <kbdgetc+0x13e>
80102f39:	83 7d f8 7a          	cmpl   $0x7a,-0x8(%ebp)
80102f3d:	77 06                	ja     80102f45 <kbdgetc+0x13e>
      c += 'A' - 'a';
80102f3f:	83 6d f8 20          	subl   $0x20,-0x8(%ebp)
80102f43:	eb 10                	jmp    80102f55 <kbdgetc+0x14e>
    else if('A' <= c && c <= 'Z')
80102f45:	83 7d f8 40          	cmpl   $0x40,-0x8(%ebp)
80102f49:	76 0a                	jbe    80102f55 <kbdgetc+0x14e>
80102f4b:	83 7d f8 5a          	cmpl   $0x5a,-0x8(%ebp)
80102f4f:	77 04                	ja     80102f55 <kbdgetc+0x14e>
      c += 'a' - 'A';
80102f51:	83 45 f8 20          	addl   $0x20,-0x8(%ebp)
  }
  return c;
80102f55:	8b 45 f8             	mov    -0x8(%ebp),%eax
}
80102f58:	c9                   	leave  
80102f59:	c3                   	ret    

80102f5a <kbdintr>:

void
kbdintr(void)
{
80102f5a:	f3 0f 1e fb          	endbr32 
80102f5e:	55                   	push   %ebp
80102f5f:	89 e5                	mov    %esp,%ebp
80102f61:	83 ec 08             	sub    $0x8,%esp
  consoleintr(kbdgetc);
80102f64:	83 ec 0c             	sub    $0xc,%esp
80102f67:	68 07 2e 10 80       	push   $0x80102e07
80102f6c:	e8 cd d8 ff ff       	call   8010083e <consoleintr>
80102f71:	83 c4 10             	add    $0x10,%esp
}
80102f74:	90                   	nop
80102f75:	c9                   	leave  
80102f76:	c3                   	ret    

80102f77 <inb>:
{
80102f77:	55                   	push   %ebp
80102f78:	89 e5                	mov    %esp,%ebp
80102f7a:	83 ec 14             	sub    $0x14,%esp
80102f7d:	8b 45 08             	mov    0x8(%ebp),%eax
80102f80:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80102f84:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
80102f88:	89 c2                	mov    %eax,%edx
80102f8a:	ec                   	in     (%dx),%al
80102f8b:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80102f8e:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
80102f92:	c9                   	leave  
80102f93:	c3                   	ret    

80102f94 <outb>:
{
80102f94:	55                   	push   %ebp
80102f95:	89 e5                	mov    %esp,%ebp
80102f97:	83 ec 08             	sub    $0x8,%esp
80102f9a:	8b 45 08             	mov    0x8(%ebp),%eax
80102f9d:	8b 55 0c             	mov    0xc(%ebp),%edx
80102fa0:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
80102fa4:	89 d0                	mov    %edx,%eax
80102fa6:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80102fa9:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
80102fad:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
80102fb1:	ee                   	out    %al,(%dx)
}
80102fb2:	90                   	nop
80102fb3:	c9                   	leave  
80102fb4:	c3                   	ret    

80102fb5 <readeflags>:
{
80102fb5:	55                   	push   %ebp
80102fb6:	89 e5                	mov    %esp,%ebp
80102fb8:	83 ec 10             	sub    $0x10,%esp
  asm volatile("pushfl; popl %0" : "=r" (eflags));
80102fbb:	9c                   	pushf  
80102fbc:	58                   	pop    %eax
80102fbd:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return eflags;
80102fc0:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80102fc3:	c9                   	leave  
80102fc4:	c3                   	ret    

80102fc5 <lapicw>:

volatile uint *lapic;  // Initialized in mp.c

static void
lapicw(int index, int value)
{
80102fc5:	f3 0f 1e fb          	endbr32 
80102fc9:	55                   	push   %ebp
80102fca:	89 e5                	mov    %esp,%ebp
  lapic[index] = value;
80102fcc:	a1 7c 32 11 80       	mov    0x8011327c,%eax
80102fd1:	8b 55 08             	mov    0x8(%ebp),%edx
80102fd4:	c1 e2 02             	shl    $0x2,%edx
80102fd7:	01 c2                	add    %eax,%edx
80102fd9:	8b 45 0c             	mov    0xc(%ebp),%eax
80102fdc:	89 02                	mov    %eax,(%edx)
  lapic[ID];  // wait for write to finish, by reading
80102fde:	a1 7c 32 11 80       	mov    0x8011327c,%eax
80102fe3:	83 c0 20             	add    $0x20,%eax
80102fe6:	8b 00                	mov    (%eax),%eax
}
80102fe8:	90                   	nop
80102fe9:	5d                   	pop    %ebp
80102fea:	c3                   	ret    

80102feb <lapicinit>:
//PAGEBREAK!

void
lapicinit(void)
{
80102feb:	f3 0f 1e fb          	endbr32 
80102fef:	55                   	push   %ebp
80102ff0:	89 e5                	mov    %esp,%ebp
  if(!lapic) 
80102ff2:	a1 7c 32 11 80       	mov    0x8011327c,%eax
80102ff7:	85 c0                	test   %eax,%eax
80102ff9:	0f 84 0c 01 00 00    	je     8010310b <lapicinit+0x120>
    return;

  // Enable local APIC; set spurious interrupt vector.
  lapicw(SVR, ENABLE | (T_IRQ0 + IRQ_SPURIOUS));
80102fff:	68 3f 01 00 00       	push   $0x13f
80103004:	6a 3c                	push   $0x3c
80103006:	e8 ba ff ff ff       	call   80102fc5 <lapicw>
8010300b:	83 c4 08             	add    $0x8,%esp

  // The timer repeatedly counts down at bus frequency
  // from lapic[TICR] and then issues an interrupt.  
  // If xv6 cared more about precise timekeeping,
  // TICR would be calibrated using an external time source.
  lapicw(TDCR, X1);
8010300e:	6a 0b                	push   $0xb
80103010:	68 f8 00 00 00       	push   $0xf8
80103015:	e8 ab ff ff ff       	call   80102fc5 <lapicw>
8010301a:	83 c4 08             	add    $0x8,%esp
  lapicw(TIMER, PERIODIC | (T_IRQ0 + IRQ_TIMER));
8010301d:	68 20 00 02 00       	push   $0x20020
80103022:	68 c8 00 00 00       	push   $0xc8
80103027:	e8 99 ff ff ff       	call   80102fc5 <lapicw>
8010302c:	83 c4 08             	add    $0x8,%esp
  lapicw(TICR, 10000000); 
8010302f:	68 80 96 98 00       	push   $0x989680
80103034:	68 e0 00 00 00       	push   $0xe0
80103039:	e8 87 ff ff ff       	call   80102fc5 <lapicw>
8010303e:	83 c4 08             	add    $0x8,%esp

  // Disable logical interrupt lines.
  lapicw(LINT0, MASKED);
80103041:	68 00 00 01 00       	push   $0x10000
80103046:	68 d4 00 00 00       	push   $0xd4
8010304b:	e8 75 ff ff ff       	call   80102fc5 <lapicw>
80103050:	83 c4 08             	add    $0x8,%esp
  lapicw(LINT1, MASKED);
80103053:	68 00 00 01 00       	push   $0x10000
80103058:	68 d8 00 00 00       	push   $0xd8
8010305d:	e8 63 ff ff ff       	call   80102fc5 <lapicw>
80103062:	83 c4 08             	add    $0x8,%esp

  // Disable performance counter overflow interrupts
  // on machines that provide that interrupt entry.
  if(((lapic[VER]>>16) & 0xFF) >= 4)
80103065:	a1 7c 32 11 80       	mov    0x8011327c,%eax
8010306a:	83 c0 30             	add    $0x30,%eax
8010306d:	8b 00                	mov    (%eax),%eax
8010306f:	c1 e8 10             	shr    $0x10,%eax
80103072:	25 fc 00 00 00       	and    $0xfc,%eax
80103077:	85 c0                	test   %eax,%eax
80103079:	74 12                	je     8010308d <lapicinit+0xa2>
    lapicw(PCINT, MASKED);
8010307b:	68 00 00 01 00       	push   $0x10000
80103080:	68 d0 00 00 00       	push   $0xd0
80103085:	e8 3b ff ff ff       	call   80102fc5 <lapicw>
8010308a:	83 c4 08             	add    $0x8,%esp

  // Map error interrupt to IRQ_ERROR.
  lapicw(ERROR, T_IRQ0 + IRQ_ERROR);
8010308d:	6a 33                	push   $0x33
8010308f:	68 dc 00 00 00       	push   $0xdc
80103094:	e8 2c ff ff ff       	call   80102fc5 <lapicw>
80103099:	83 c4 08             	add    $0x8,%esp

  // Clear error status register (requires back-to-back writes).
  lapicw(ESR, 0);
8010309c:	6a 00                	push   $0x0
8010309e:	68 a0 00 00 00       	push   $0xa0
801030a3:	e8 1d ff ff ff       	call   80102fc5 <lapicw>
801030a8:	83 c4 08             	add    $0x8,%esp
  lapicw(ESR, 0);
801030ab:	6a 00                	push   $0x0
801030ad:	68 a0 00 00 00       	push   $0xa0
801030b2:	e8 0e ff ff ff       	call   80102fc5 <lapicw>
801030b7:	83 c4 08             	add    $0x8,%esp

  // Ack any outstanding interrupts.
  lapicw(EOI, 0);
801030ba:	6a 00                	push   $0x0
801030bc:	6a 2c                	push   $0x2c
801030be:	e8 02 ff ff ff       	call   80102fc5 <lapicw>
801030c3:	83 c4 08             	add    $0x8,%esp

  // Send an Init Level De-Assert to synchronise arbitration ID's.
  lapicw(ICRHI, 0);
801030c6:	6a 00                	push   $0x0
801030c8:	68 c4 00 00 00       	push   $0xc4
801030cd:	e8 f3 fe ff ff       	call   80102fc5 <lapicw>
801030d2:	83 c4 08             	add    $0x8,%esp
  lapicw(ICRLO, BCAST | INIT | LEVEL);
801030d5:	68 00 85 08 00       	push   $0x88500
801030da:	68 c0 00 00 00       	push   $0xc0
801030df:	e8 e1 fe ff ff       	call   80102fc5 <lapicw>
801030e4:	83 c4 08             	add    $0x8,%esp
  while(lapic[ICRLO] & DELIVS)
801030e7:	90                   	nop
801030e8:	a1 7c 32 11 80       	mov    0x8011327c,%eax
801030ed:	05 00 03 00 00       	add    $0x300,%eax
801030f2:	8b 00                	mov    (%eax),%eax
801030f4:	25 00 10 00 00       	and    $0x1000,%eax
801030f9:	85 c0                	test   %eax,%eax
801030fb:	75 eb                	jne    801030e8 <lapicinit+0xfd>
    ;

  // Enable interrupts on the APIC (but not on the processor).
  lapicw(TPR, 0);
801030fd:	6a 00                	push   $0x0
801030ff:	6a 20                	push   $0x20
80103101:	e8 bf fe ff ff       	call   80102fc5 <lapicw>
80103106:	83 c4 08             	add    $0x8,%esp
80103109:	eb 01                	jmp    8010310c <lapicinit+0x121>
    return;
8010310b:	90                   	nop
}
8010310c:	c9                   	leave  
8010310d:	c3                   	ret    

8010310e <cpunum>:

int
cpunum(void)
{
8010310e:	f3 0f 1e fb          	endbr32 
80103112:	55                   	push   %ebp
80103113:	89 e5                	mov    %esp,%ebp
80103115:	83 ec 08             	sub    $0x8,%esp
  // Cannot call cpu when interrupts are enabled:
  // result not guaranteed to last long enough to be used!
  // Would prefer to panic but even printing is chancy here:
  // almost everything, including cprintf and panic, calls cpu,
  // often indirectly through acquire and release.
  if(readeflags()&FL_IF){
80103118:	e8 98 fe ff ff       	call   80102fb5 <readeflags>
8010311d:	25 00 02 00 00       	and    $0x200,%eax
80103122:	85 c0                	test   %eax,%eax
80103124:	74 26                	je     8010314c <cpunum+0x3e>
    static int n;
    if(n++ == 0)
80103126:	a1 64 c6 10 80       	mov    0x8010c664,%eax
8010312b:	8d 50 01             	lea    0x1(%eax),%edx
8010312e:	89 15 64 c6 10 80    	mov    %edx,0x8010c664
80103134:	85 c0                	test   %eax,%eax
80103136:	75 14                	jne    8010314c <cpunum+0x3e>
      cprintf("cpu called from %x with interrupts enabled\n",
80103138:	8b 45 04             	mov    0x4(%ebp),%eax
8010313b:	83 ec 08             	sub    $0x8,%esp
8010313e:	50                   	push   %eax
8010313f:	68 ac 8c 10 80       	push   $0x80108cac
80103144:	e8 95 d2 ff ff       	call   801003de <cprintf>
80103149:	83 c4 10             	add    $0x10,%esp
        __builtin_return_address(0));
  }

  if(lapic)
8010314c:	a1 7c 32 11 80       	mov    0x8011327c,%eax
80103151:	85 c0                	test   %eax,%eax
80103153:	74 0f                	je     80103164 <cpunum+0x56>
    return lapic[ID]>>24;
80103155:	a1 7c 32 11 80       	mov    0x8011327c,%eax
8010315a:	83 c0 20             	add    $0x20,%eax
8010315d:	8b 00                	mov    (%eax),%eax
8010315f:	c1 e8 18             	shr    $0x18,%eax
80103162:	eb 05                	jmp    80103169 <cpunum+0x5b>
  return 0;
80103164:	b8 00 00 00 00       	mov    $0x0,%eax
}
80103169:	c9                   	leave  
8010316a:	c3                   	ret    

8010316b <lapiceoi>:

// Acknowledge interrupt.
void
lapiceoi(void)
{
8010316b:	f3 0f 1e fb          	endbr32 
8010316f:	55                   	push   %ebp
80103170:	89 e5                	mov    %esp,%ebp
  if(lapic)
80103172:	a1 7c 32 11 80       	mov    0x8011327c,%eax
80103177:	85 c0                	test   %eax,%eax
80103179:	74 0c                	je     80103187 <lapiceoi+0x1c>
    lapicw(EOI, 0);
8010317b:	6a 00                	push   $0x0
8010317d:	6a 2c                	push   $0x2c
8010317f:	e8 41 fe ff ff       	call   80102fc5 <lapicw>
80103184:	83 c4 08             	add    $0x8,%esp
}
80103187:	90                   	nop
80103188:	c9                   	leave  
80103189:	c3                   	ret    

8010318a <microdelay>:

// Spin for a given number of microseconds.
// On real hardware would want to tune this dynamically.
void
microdelay(int us)
{
8010318a:	f3 0f 1e fb          	endbr32 
8010318e:	55                   	push   %ebp
8010318f:	89 e5                	mov    %esp,%ebp
}
80103191:	90                   	nop
80103192:	5d                   	pop    %ebp
80103193:	c3                   	ret    

80103194 <lapicstartap>:

// Start additional processor running entry code at addr.
// See Appendix B of MultiProcessor Specification.
void
lapicstartap(uchar apicid, uint addr)
{
80103194:	f3 0f 1e fb          	endbr32 
80103198:	55                   	push   %ebp
80103199:	89 e5                	mov    %esp,%ebp
8010319b:	83 ec 14             	sub    $0x14,%esp
8010319e:	8b 45 08             	mov    0x8(%ebp),%eax
801031a1:	88 45 ec             	mov    %al,-0x14(%ebp)
  ushort *wrv;
  
  // "The BSP must initialize CMOS shutdown code to 0AH
  // and the warm reset vector (DWORD based at 40:67) to point at
  // the AP startup code prior to the [universal startup algorithm]."
  outb(CMOS_PORT, 0xF);  // offset 0xF is shutdown code
801031a4:	6a 0f                	push   $0xf
801031a6:	6a 70                	push   $0x70
801031a8:	e8 e7 fd ff ff       	call   80102f94 <outb>
801031ad:	83 c4 08             	add    $0x8,%esp
  outb(CMOS_PORT+1, 0x0A);
801031b0:	6a 0a                	push   $0xa
801031b2:	6a 71                	push   $0x71
801031b4:	e8 db fd ff ff       	call   80102f94 <outb>
801031b9:	83 c4 08             	add    $0x8,%esp
  wrv = (ushort*)P2V((0x40<<4 | 0x67));  // Warm reset vector
801031bc:	c7 45 f8 67 04 00 80 	movl   $0x80000467,-0x8(%ebp)
  wrv[0] = 0;
801031c3:	8b 45 f8             	mov    -0x8(%ebp),%eax
801031c6:	66 c7 00 00 00       	movw   $0x0,(%eax)
  wrv[1] = addr >> 4;
801031cb:	8b 45 0c             	mov    0xc(%ebp),%eax
801031ce:	c1 e8 04             	shr    $0x4,%eax
801031d1:	89 c2                	mov    %eax,%edx
801031d3:	8b 45 f8             	mov    -0x8(%ebp),%eax
801031d6:	83 c0 02             	add    $0x2,%eax
801031d9:	66 89 10             	mov    %dx,(%eax)

  // "Universal startup algorithm."
  // Send INIT (level-triggered) interrupt to reset other CPU.
  lapicw(ICRHI, apicid<<24);
801031dc:	0f b6 45 ec          	movzbl -0x14(%ebp),%eax
801031e0:	c1 e0 18             	shl    $0x18,%eax
801031e3:	50                   	push   %eax
801031e4:	68 c4 00 00 00       	push   $0xc4
801031e9:	e8 d7 fd ff ff       	call   80102fc5 <lapicw>
801031ee:	83 c4 08             	add    $0x8,%esp
  lapicw(ICRLO, INIT | LEVEL | ASSERT);
801031f1:	68 00 c5 00 00       	push   $0xc500
801031f6:	68 c0 00 00 00       	push   $0xc0
801031fb:	e8 c5 fd ff ff       	call   80102fc5 <lapicw>
80103200:	83 c4 08             	add    $0x8,%esp
  microdelay(200);
80103203:	68 c8 00 00 00       	push   $0xc8
80103208:	e8 7d ff ff ff       	call   8010318a <microdelay>
8010320d:	83 c4 04             	add    $0x4,%esp
  lapicw(ICRLO, INIT | LEVEL);
80103210:	68 00 85 00 00       	push   $0x8500
80103215:	68 c0 00 00 00       	push   $0xc0
8010321a:	e8 a6 fd ff ff       	call   80102fc5 <lapicw>
8010321f:	83 c4 08             	add    $0x8,%esp
  microdelay(100);    // should be 10ms, but too slow in Bochs!
80103222:	6a 64                	push   $0x64
80103224:	e8 61 ff ff ff       	call   8010318a <microdelay>
80103229:	83 c4 04             	add    $0x4,%esp
  // Send startup IPI (twice!) to enter code.
  // Regular hardware is supposed to only accept a STARTUP
  // when it is in the halted state due to an INIT.  So the second
  // should be ignored, but it is part of the official Intel algorithm.
  // Bochs complains about the second one.  Too bad for Bochs.
  for(i = 0; i < 2; i++){
8010322c:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
80103233:	eb 3d                	jmp    80103272 <lapicstartap+0xde>
    lapicw(ICRHI, apicid<<24);
80103235:	0f b6 45 ec          	movzbl -0x14(%ebp),%eax
80103239:	c1 e0 18             	shl    $0x18,%eax
8010323c:	50                   	push   %eax
8010323d:	68 c4 00 00 00       	push   $0xc4
80103242:	e8 7e fd ff ff       	call   80102fc5 <lapicw>
80103247:	83 c4 08             	add    $0x8,%esp
    lapicw(ICRLO, STARTUP | (addr>>12));
8010324a:	8b 45 0c             	mov    0xc(%ebp),%eax
8010324d:	c1 e8 0c             	shr    $0xc,%eax
80103250:	80 cc 06             	or     $0x6,%ah
80103253:	50                   	push   %eax
80103254:	68 c0 00 00 00       	push   $0xc0
80103259:	e8 67 fd ff ff       	call   80102fc5 <lapicw>
8010325e:	83 c4 08             	add    $0x8,%esp
    microdelay(200);
80103261:	68 c8 00 00 00       	push   $0xc8
80103266:	e8 1f ff ff ff       	call   8010318a <microdelay>
8010326b:	83 c4 04             	add    $0x4,%esp
  for(i = 0; i < 2; i++){
8010326e:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
80103272:	83 7d fc 01          	cmpl   $0x1,-0x4(%ebp)
80103276:	7e bd                	jle    80103235 <lapicstartap+0xa1>
  }
}
80103278:	90                   	nop
80103279:	90                   	nop
8010327a:	c9                   	leave  
8010327b:	c3                   	ret    

8010327c <cmos_read>:
#define DAY     0x07
#define MONTH   0x08
#define YEAR    0x09

static uint cmos_read(uint reg)
{
8010327c:	f3 0f 1e fb          	endbr32 
80103280:	55                   	push   %ebp
80103281:	89 e5                	mov    %esp,%ebp
  outb(CMOS_PORT,  reg);
80103283:	8b 45 08             	mov    0x8(%ebp),%eax
80103286:	0f b6 c0             	movzbl %al,%eax
80103289:	50                   	push   %eax
8010328a:	6a 70                	push   $0x70
8010328c:	e8 03 fd ff ff       	call   80102f94 <outb>
80103291:	83 c4 08             	add    $0x8,%esp
  microdelay(200);
80103294:	68 c8 00 00 00       	push   $0xc8
80103299:	e8 ec fe ff ff       	call   8010318a <microdelay>
8010329e:	83 c4 04             	add    $0x4,%esp

  return inb(CMOS_RETURN);
801032a1:	6a 71                	push   $0x71
801032a3:	e8 cf fc ff ff       	call   80102f77 <inb>
801032a8:	83 c4 04             	add    $0x4,%esp
801032ab:	0f b6 c0             	movzbl %al,%eax
}
801032ae:	c9                   	leave  
801032af:	c3                   	ret    

801032b0 <fill_rtcdate>:

static void fill_rtcdate(struct rtcdate *r)
{
801032b0:	f3 0f 1e fb          	endbr32 
801032b4:	55                   	push   %ebp
801032b5:	89 e5                	mov    %esp,%ebp
  r->second = cmos_read(SECS);
801032b7:	6a 00                	push   $0x0
801032b9:	e8 be ff ff ff       	call   8010327c <cmos_read>
801032be:	83 c4 04             	add    $0x4,%esp
801032c1:	8b 55 08             	mov    0x8(%ebp),%edx
801032c4:	89 02                	mov    %eax,(%edx)
  r->minute = cmos_read(MINS);
801032c6:	6a 02                	push   $0x2
801032c8:	e8 af ff ff ff       	call   8010327c <cmos_read>
801032cd:	83 c4 04             	add    $0x4,%esp
801032d0:	8b 55 08             	mov    0x8(%ebp),%edx
801032d3:	89 42 04             	mov    %eax,0x4(%edx)
  r->hour   = cmos_read(HOURS);
801032d6:	6a 04                	push   $0x4
801032d8:	e8 9f ff ff ff       	call   8010327c <cmos_read>
801032dd:	83 c4 04             	add    $0x4,%esp
801032e0:	8b 55 08             	mov    0x8(%ebp),%edx
801032e3:	89 42 08             	mov    %eax,0x8(%edx)
  r->day    = cmos_read(DAY);
801032e6:	6a 07                	push   $0x7
801032e8:	e8 8f ff ff ff       	call   8010327c <cmos_read>
801032ed:	83 c4 04             	add    $0x4,%esp
801032f0:	8b 55 08             	mov    0x8(%ebp),%edx
801032f3:	89 42 0c             	mov    %eax,0xc(%edx)
  r->month  = cmos_read(MONTH);
801032f6:	6a 08                	push   $0x8
801032f8:	e8 7f ff ff ff       	call   8010327c <cmos_read>
801032fd:	83 c4 04             	add    $0x4,%esp
80103300:	8b 55 08             	mov    0x8(%ebp),%edx
80103303:	89 42 10             	mov    %eax,0x10(%edx)
  r->year   = cmos_read(YEAR);
80103306:	6a 09                	push   $0x9
80103308:	e8 6f ff ff ff       	call   8010327c <cmos_read>
8010330d:	83 c4 04             	add    $0x4,%esp
80103310:	8b 55 08             	mov    0x8(%ebp),%edx
80103313:	89 42 14             	mov    %eax,0x14(%edx)
}
80103316:	90                   	nop
80103317:	c9                   	leave  
80103318:	c3                   	ret    

80103319 <cmostime>:

// qemu seems to use 24-hour GWT and the values are BCD encoded
void cmostime(struct rtcdate *r)
{
80103319:	f3 0f 1e fb          	endbr32 
8010331d:	55                   	push   %ebp
8010331e:	89 e5                	mov    %esp,%ebp
80103320:	83 ec 48             	sub    $0x48,%esp
  struct rtcdate t1, t2;
  int sb, bcd;

  sb = cmos_read(CMOS_STATB);
80103323:	6a 0b                	push   $0xb
80103325:	e8 52 ff ff ff       	call   8010327c <cmos_read>
8010332a:	83 c4 04             	add    $0x4,%esp
8010332d:	89 45 f4             	mov    %eax,-0xc(%ebp)

  bcd = (sb & (1 << 2)) == 0;
80103330:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103333:	83 e0 04             	and    $0x4,%eax
80103336:	85 c0                	test   %eax,%eax
80103338:	0f 94 c0             	sete   %al
8010333b:	0f b6 c0             	movzbl %al,%eax
8010333e:	89 45 f0             	mov    %eax,-0x10(%ebp)

  // make sure CMOS doesn't modify time while we read it
  for (;;) {
    fill_rtcdate(&t1);
80103341:	8d 45 d8             	lea    -0x28(%ebp),%eax
80103344:	50                   	push   %eax
80103345:	e8 66 ff ff ff       	call   801032b0 <fill_rtcdate>
8010334a:	83 c4 04             	add    $0x4,%esp
    if (cmos_read(CMOS_STATA) & CMOS_UIP)
8010334d:	6a 0a                	push   $0xa
8010334f:	e8 28 ff ff ff       	call   8010327c <cmos_read>
80103354:	83 c4 04             	add    $0x4,%esp
80103357:	25 80 00 00 00       	and    $0x80,%eax
8010335c:	85 c0                	test   %eax,%eax
8010335e:	75 27                	jne    80103387 <cmostime+0x6e>
        continue;
    fill_rtcdate(&t2);
80103360:	8d 45 c0             	lea    -0x40(%ebp),%eax
80103363:	50                   	push   %eax
80103364:	e8 47 ff ff ff       	call   801032b0 <fill_rtcdate>
80103369:	83 c4 04             	add    $0x4,%esp
    if (memcmp(&t1, &t2, sizeof(t1)) == 0)
8010336c:	83 ec 04             	sub    $0x4,%esp
8010336f:	6a 18                	push   $0x18
80103371:	8d 45 c0             	lea    -0x40(%ebp),%eax
80103374:	50                   	push   %eax
80103375:	8d 45 d8             	lea    -0x28(%ebp),%eax
80103378:	50                   	push   %eax
80103379:	e8 11 22 00 00       	call   8010558f <memcmp>
8010337e:	83 c4 10             	add    $0x10,%esp
80103381:	85 c0                	test   %eax,%eax
80103383:	74 05                	je     8010338a <cmostime+0x71>
80103385:	eb ba                	jmp    80103341 <cmostime+0x28>
        continue;
80103387:	90                   	nop
    fill_rtcdate(&t1);
80103388:	eb b7                	jmp    80103341 <cmostime+0x28>
      break;
8010338a:	90                   	nop
  }

  // convert
  if (bcd) {
8010338b:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
8010338f:	0f 84 b4 00 00 00    	je     80103449 <cmostime+0x130>
#define    CONV(x)     (t1.x = ((t1.x >> 4) * 10) + (t1.x & 0xf))
    CONV(second);
80103395:	8b 45 d8             	mov    -0x28(%ebp),%eax
80103398:	c1 e8 04             	shr    $0x4,%eax
8010339b:	89 c2                	mov    %eax,%edx
8010339d:	89 d0                	mov    %edx,%eax
8010339f:	c1 e0 02             	shl    $0x2,%eax
801033a2:	01 d0                	add    %edx,%eax
801033a4:	01 c0                	add    %eax,%eax
801033a6:	89 c2                	mov    %eax,%edx
801033a8:	8b 45 d8             	mov    -0x28(%ebp),%eax
801033ab:	83 e0 0f             	and    $0xf,%eax
801033ae:	01 d0                	add    %edx,%eax
801033b0:	89 45 d8             	mov    %eax,-0x28(%ebp)
    CONV(minute);
801033b3:	8b 45 dc             	mov    -0x24(%ebp),%eax
801033b6:	c1 e8 04             	shr    $0x4,%eax
801033b9:	89 c2                	mov    %eax,%edx
801033bb:	89 d0                	mov    %edx,%eax
801033bd:	c1 e0 02             	shl    $0x2,%eax
801033c0:	01 d0                	add    %edx,%eax
801033c2:	01 c0                	add    %eax,%eax
801033c4:	89 c2                	mov    %eax,%edx
801033c6:	8b 45 dc             	mov    -0x24(%ebp),%eax
801033c9:	83 e0 0f             	and    $0xf,%eax
801033cc:	01 d0                	add    %edx,%eax
801033ce:	89 45 dc             	mov    %eax,-0x24(%ebp)
    CONV(hour  );
801033d1:	8b 45 e0             	mov    -0x20(%ebp),%eax
801033d4:	c1 e8 04             	shr    $0x4,%eax
801033d7:	89 c2                	mov    %eax,%edx
801033d9:	89 d0                	mov    %edx,%eax
801033db:	c1 e0 02             	shl    $0x2,%eax
801033de:	01 d0                	add    %edx,%eax
801033e0:	01 c0                	add    %eax,%eax
801033e2:	89 c2                	mov    %eax,%edx
801033e4:	8b 45 e0             	mov    -0x20(%ebp),%eax
801033e7:	83 e0 0f             	and    $0xf,%eax
801033ea:	01 d0                	add    %edx,%eax
801033ec:	89 45 e0             	mov    %eax,-0x20(%ebp)
    CONV(day   );
801033ef:	8b 45 e4             	mov    -0x1c(%ebp),%eax
801033f2:	c1 e8 04             	shr    $0x4,%eax
801033f5:	89 c2                	mov    %eax,%edx
801033f7:	89 d0                	mov    %edx,%eax
801033f9:	c1 e0 02             	shl    $0x2,%eax
801033fc:	01 d0                	add    %edx,%eax
801033fe:	01 c0                	add    %eax,%eax
80103400:	89 c2                	mov    %eax,%edx
80103402:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80103405:	83 e0 0f             	and    $0xf,%eax
80103408:	01 d0                	add    %edx,%eax
8010340a:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    CONV(month );
8010340d:	8b 45 e8             	mov    -0x18(%ebp),%eax
80103410:	c1 e8 04             	shr    $0x4,%eax
80103413:	89 c2                	mov    %eax,%edx
80103415:	89 d0                	mov    %edx,%eax
80103417:	c1 e0 02             	shl    $0x2,%eax
8010341a:	01 d0                	add    %edx,%eax
8010341c:	01 c0                	add    %eax,%eax
8010341e:	89 c2                	mov    %eax,%edx
80103420:	8b 45 e8             	mov    -0x18(%ebp),%eax
80103423:	83 e0 0f             	and    $0xf,%eax
80103426:	01 d0                	add    %edx,%eax
80103428:	89 45 e8             	mov    %eax,-0x18(%ebp)
    CONV(year  );
8010342b:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010342e:	c1 e8 04             	shr    $0x4,%eax
80103431:	89 c2                	mov    %eax,%edx
80103433:	89 d0                	mov    %edx,%eax
80103435:	c1 e0 02             	shl    $0x2,%eax
80103438:	01 d0                	add    %edx,%eax
8010343a:	01 c0                	add    %eax,%eax
8010343c:	89 c2                	mov    %eax,%edx
8010343e:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103441:	83 e0 0f             	and    $0xf,%eax
80103444:	01 d0                	add    %edx,%eax
80103446:	89 45 ec             	mov    %eax,-0x14(%ebp)
#undef     CONV
  }

  *r = t1;
80103449:	8b 45 08             	mov    0x8(%ebp),%eax
8010344c:	8b 55 d8             	mov    -0x28(%ebp),%edx
8010344f:	89 10                	mov    %edx,(%eax)
80103451:	8b 55 dc             	mov    -0x24(%ebp),%edx
80103454:	89 50 04             	mov    %edx,0x4(%eax)
80103457:	8b 55 e0             	mov    -0x20(%ebp),%edx
8010345a:	89 50 08             	mov    %edx,0x8(%eax)
8010345d:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80103460:	89 50 0c             	mov    %edx,0xc(%eax)
80103463:	8b 55 e8             	mov    -0x18(%ebp),%edx
80103466:	89 50 10             	mov    %edx,0x10(%eax)
80103469:	8b 55 ec             	mov    -0x14(%ebp),%edx
8010346c:	89 50 14             	mov    %edx,0x14(%eax)
  r->year += 2000;
8010346f:	8b 45 08             	mov    0x8(%ebp),%eax
80103472:	8b 40 14             	mov    0x14(%eax),%eax
80103475:	8d 90 d0 07 00 00    	lea    0x7d0(%eax),%edx
8010347b:	8b 45 08             	mov    0x8(%ebp),%eax
8010347e:	89 50 14             	mov    %edx,0x14(%eax)
}
80103481:	90                   	nop
80103482:	c9                   	leave  
80103483:	c3                   	ret    

80103484 <initlog>:
static void recover_from_log(void);
static void commit();

void
initlog(int dev)
{
80103484:	f3 0f 1e fb          	endbr32 
80103488:	55                   	push   %ebp
80103489:	89 e5                	mov    %esp,%ebp
8010348b:	83 ec 28             	sub    $0x28,%esp
  if (sizeof(struct logheader) >= BSIZE)
    panic("initlog: too big logheader");

  struct superblock sb;
  initlock(&log.lock, "log");
8010348e:	83 ec 08             	sub    $0x8,%esp
80103491:	68 d8 8c 10 80       	push   $0x80108cd8
80103496:	68 80 32 11 80       	push   $0x80113280
8010349b:	e8 e2 1d 00 00       	call   80105282 <initlock>
801034a0:	83 c4 10             	add    $0x10,%esp
  readsb(dev, &sb);
801034a3:	83 ec 08             	sub    $0x8,%esp
801034a6:	8d 45 dc             	lea    -0x24(%ebp),%eax
801034a9:	50                   	push   %eax
801034aa:	ff 75 08             	pushl  0x8(%ebp)
801034ad:	e8 55 df ff ff       	call   80101407 <readsb>
801034b2:	83 c4 10             	add    $0x10,%esp
  log.start = sb.logstart;
801034b5:	8b 45 ec             	mov    -0x14(%ebp),%eax
801034b8:	a3 b4 32 11 80       	mov    %eax,0x801132b4
  log.size = sb.nlog;
801034bd:	8b 45 e8             	mov    -0x18(%ebp),%eax
801034c0:	a3 b8 32 11 80       	mov    %eax,0x801132b8
  log.dev = dev;
801034c5:	8b 45 08             	mov    0x8(%ebp),%eax
801034c8:	a3 c4 32 11 80       	mov    %eax,0x801132c4
  recover_from_log();
801034cd:	e8 bf 01 00 00       	call   80103691 <recover_from_log>
}
801034d2:	90                   	nop
801034d3:	c9                   	leave  
801034d4:	c3                   	ret    

801034d5 <install_trans>:

// Copy committed blocks from log to their home location
static void 
install_trans(void)
{
801034d5:	f3 0f 1e fb          	endbr32 
801034d9:	55                   	push   %ebp
801034da:	89 e5                	mov    %esp,%ebp
801034dc:	83 ec 18             	sub    $0x18,%esp
  int tail;

  for (tail = 0; tail < log.lh.n; tail++) {
801034df:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801034e6:	e9 95 00 00 00       	jmp    80103580 <install_trans+0xab>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
801034eb:	8b 15 b4 32 11 80    	mov    0x801132b4,%edx
801034f1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801034f4:	01 d0                	add    %edx,%eax
801034f6:	83 c0 01             	add    $0x1,%eax
801034f9:	89 c2                	mov    %eax,%edx
801034fb:	a1 c4 32 11 80       	mov    0x801132c4,%eax
80103500:	83 ec 08             	sub    $0x8,%esp
80103503:	52                   	push   %edx
80103504:	50                   	push   %eax
80103505:	e8 b5 cc ff ff       	call   801001bf <bread>
8010350a:	83 c4 10             	add    $0x10,%esp
8010350d:	89 45 f0             	mov    %eax,-0x10(%ebp)
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
80103510:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103513:	83 c0 10             	add    $0x10,%eax
80103516:	8b 04 85 8c 32 11 80 	mov    -0x7feecd74(,%eax,4),%eax
8010351d:	89 c2                	mov    %eax,%edx
8010351f:	a1 c4 32 11 80       	mov    0x801132c4,%eax
80103524:	83 ec 08             	sub    $0x8,%esp
80103527:	52                   	push   %edx
80103528:	50                   	push   %eax
80103529:	e8 91 cc ff ff       	call   801001bf <bread>
8010352e:	83 c4 10             	add    $0x10,%esp
80103531:	89 45 ec             	mov    %eax,-0x14(%ebp)
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
80103534:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103537:	8d 50 18             	lea    0x18(%eax),%edx
8010353a:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010353d:	83 c0 18             	add    $0x18,%eax
80103540:	83 ec 04             	sub    $0x4,%esp
80103543:	68 00 02 00 00       	push   $0x200
80103548:	52                   	push   %edx
80103549:	50                   	push   %eax
8010354a:	e8 9c 20 00 00       	call   801055eb <memmove>
8010354f:	83 c4 10             	add    $0x10,%esp
    bwrite(dbuf);  // write dst to disk
80103552:	83 ec 0c             	sub    $0xc,%esp
80103555:	ff 75 ec             	pushl  -0x14(%ebp)
80103558:	e8 9f cc ff ff       	call   801001fc <bwrite>
8010355d:	83 c4 10             	add    $0x10,%esp
    brelse(lbuf); 
80103560:	83 ec 0c             	sub    $0xc,%esp
80103563:	ff 75 f0             	pushl  -0x10(%ebp)
80103566:	e8 d4 cc ff ff       	call   8010023f <brelse>
8010356b:	83 c4 10             	add    $0x10,%esp
    brelse(dbuf);
8010356e:	83 ec 0c             	sub    $0xc,%esp
80103571:	ff 75 ec             	pushl  -0x14(%ebp)
80103574:	e8 c6 cc ff ff       	call   8010023f <brelse>
80103579:	83 c4 10             	add    $0x10,%esp
  for (tail = 0; tail < log.lh.n; tail++) {
8010357c:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80103580:	a1 c8 32 11 80       	mov    0x801132c8,%eax
80103585:	39 45 f4             	cmp    %eax,-0xc(%ebp)
80103588:	0f 8c 5d ff ff ff    	jl     801034eb <install_trans+0x16>
  }
}
8010358e:	90                   	nop
8010358f:	90                   	nop
80103590:	c9                   	leave  
80103591:	c3                   	ret    

80103592 <read_head>:

// Read the log header from disk into the in-memory log header
static void
read_head(void)
{
80103592:	f3 0f 1e fb          	endbr32 
80103596:	55                   	push   %ebp
80103597:	89 e5                	mov    %esp,%ebp
80103599:	83 ec 18             	sub    $0x18,%esp
  struct buf *buf = bread(log.dev, log.start);
8010359c:	a1 b4 32 11 80       	mov    0x801132b4,%eax
801035a1:	89 c2                	mov    %eax,%edx
801035a3:	a1 c4 32 11 80       	mov    0x801132c4,%eax
801035a8:	83 ec 08             	sub    $0x8,%esp
801035ab:	52                   	push   %edx
801035ac:	50                   	push   %eax
801035ad:	e8 0d cc ff ff       	call   801001bf <bread>
801035b2:	83 c4 10             	add    $0x10,%esp
801035b5:	89 45 f0             	mov    %eax,-0x10(%ebp)
  struct logheader *lh = (struct logheader *) (buf->data);
801035b8:	8b 45 f0             	mov    -0x10(%ebp),%eax
801035bb:	83 c0 18             	add    $0x18,%eax
801035be:	89 45 ec             	mov    %eax,-0x14(%ebp)
  int i;
  log.lh.n = lh->n;
801035c1:	8b 45 ec             	mov    -0x14(%ebp),%eax
801035c4:	8b 00                	mov    (%eax),%eax
801035c6:	a3 c8 32 11 80       	mov    %eax,0x801132c8
  for (i = 0; i < log.lh.n; i++) {
801035cb:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801035d2:	eb 1b                	jmp    801035ef <read_head+0x5d>
    log.lh.block[i] = lh->block[i];
801035d4:	8b 45 ec             	mov    -0x14(%ebp),%eax
801035d7:	8b 55 f4             	mov    -0xc(%ebp),%edx
801035da:	8b 44 90 04          	mov    0x4(%eax,%edx,4),%eax
801035de:	8b 55 f4             	mov    -0xc(%ebp),%edx
801035e1:	83 c2 10             	add    $0x10,%edx
801035e4:	89 04 95 8c 32 11 80 	mov    %eax,-0x7feecd74(,%edx,4)
  for (i = 0; i < log.lh.n; i++) {
801035eb:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801035ef:	a1 c8 32 11 80       	mov    0x801132c8,%eax
801035f4:	39 45 f4             	cmp    %eax,-0xc(%ebp)
801035f7:	7c db                	jl     801035d4 <read_head+0x42>
  }
  brelse(buf);
801035f9:	83 ec 0c             	sub    $0xc,%esp
801035fc:	ff 75 f0             	pushl  -0x10(%ebp)
801035ff:	e8 3b cc ff ff       	call   8010023f <brelse>
80103604:	83 c4 10             	add    $0x10,%esp
}
80103607:	90                   	nop
80103608:	c9                   	leave  
80103609:	c3                   	ret    

8010360a <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
8010360a:	f3 0f 1e fb          	endbr32 
8010360e:	55                   	push   %ebp
8010360f:	89 e5                	mov    %esp,%ebp
80103611:	83 ec 18             	sub    $0x18,%esp
  struct buf *buf = bread(log.dev, log.start);
80103614:	a1 b4 32 11 80       	mov    0x801132b4,%eax
80103619:	89 c2                	mov    %eax,%edx
8010361b:	a1 c4 32 11 80       	mov    0x801132c4,%eax
80103620:	83 ec 08             	sub    $0x8,%esp
80103623:	52                   	push   %edx
80103624:	50                   	push   %eax
80103625:	e8 95 cb ff ff       	call   801001bf <bread>
8010362a:	83 c4 10             	add    $0x10,%esp
8010362d:	89 45 f0             	mov    %eax,-0x10(%ebp)
  struct logheader *hb = (struct logheader *) (buf->data);
80103630:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103633:	83 c0 18             	add    $0x18,%eax
80103636:	89 45 ec             	mov    %eax,-0x14(%ebp)
  int i;
  hb->n = log.lh.n;
80103639:	8b 15 c8 32 11 80    	mov    0x801132c8,%edx
8010363f:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103642:	89 10                	mov    %edx,(%eax)
  for (i = 0; i < log.lh.n; i++) {
80103644:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010364b:	eb 1b                	jmp    80103668 <write_head+0x5e>
    hb->block[i] = log.lh.block[i];
8010364d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103650:	83 c0 10             	add    $0x10,%eax
80103653:	8b 0c 85 8c 32 11 80 	mov    -0x7feecd74(,%eax,4),%ecx
8010365a:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010365d:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103660:	89 4c 90 04          	mov    %ecx,0x4(%eax,%edx,4)
  for (i = 0; i < log.lh.n; i++) {
80103664:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80103668:	a1 c8 32 11 80       	mov    0x801132c8,%eax
8010366d:	39 45 f4             	cmp    %eax,-0xc(%ebp)
80103670:	7c db                	jl     8010364d <write_head+0x43>
  }
  bwrite(buf);
80103672:	83 ec 0c             	sub    $0xc,%esp
80103675:	ff 75 f0             	pushl  -0x10(%ebp)
80103678:	e8 7f cb ff ff       	call   801001fc <bwrite>
8010367d:	83 c4 10             	add    $0x10,%esp
  brelse(buf);
80103680:	83 ec 0c             	sub    $0xc,%esp
80103683:	ff 75 f0             	pushl  -0x10(%ebp)
80103686:	e8 b4 cb ff ff       	call   8010023f <brelse>
8010368b:	83 c4 10             	add    $0x10,%esp
}
8010368e:	90                   	nop
8010368f:	c9                   	leave  
80103690:	c3                   	ret    

80103691 <recover_from_log>:

static void
recover_from_log(void)
{
80103691:	f3 0f 1e fb          	endbr32 
80103695:	55                   	push   %ebp
80103696:	89 e5                	mov    %esp,%ebp
80103698:	83 ec 08             	sub    $0x8,%esp
  read_head();      
8010369b:	e8 f2 fe ff ff       	call   80103592 <read_head>
  install_trans(); // if committed, copy from log to disk
801036a0:	e8 30 fe ff ff       	call   801034d5 <install_trans>
  log.lh.n = 0;
801036a5:	c7 05 c8 32 11 80 00 	movl   $0x0,0x801132c8
801036ac:	00 00 00 
  write_head(); // clear the log
801036af:	e8 56 ff ff ff       	call   8010360a <write_head>
}
801036b4:	90                   	nop
801036b5:	c9                   	leave  
801036b6:	c3                   	ret    

801036b7 <begin_op>:

// called at the start of each FS system call.
void
begin_op(void)
{
801036b7:	f3 0f 1e fb          	endbr32 
801036bb:	55                   	push   %ebp
801036bc:	89 e5                	mov    %esp,%ebp
801036be:	83 ec 08             	sub    $0x8,%esp
  acquire(&log.lock);
801036c1:	83 ec 0c             	sub    $0xc,%esp
801036c4:	68 80 32 11 80       	push   $0x80113280
801036c9:	e8 da 1b 00 00       	call   801052a8 <acquire>
801036ce:	83 c4 10             	add    $0x10,%esp
  while(1){
    if(log.committing){
801036d1:	a1 c0 32 11 80       	mov    0x801132c0,%eax
801036d6:	85 c0                	test   %eax,%eax
801036d8:	74 17                	je     801036f1 <begin_op+0x3a>
      sleep(&log, &log.lock);
801036da:	83 ec 08             	sub    $0x8,%esp
801036dd:	68 80 32 11 80       	push   $0x80113280
801036e2:	68 80 32 11 80       	push   $0x80113280
801036e7:	e8 a9 18 00 00       	call   80104f95 <sleep>
801036ec:	83 c4 10             	add    $0x10,%esp
801036ef:	eb e0                	jmp    801036d1 <begin_op+0x1a>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
801036f1:	8b 0d c8 32 11 80    	mov    0x801132c8,%ecx
801036f7:	a1 bc 32 11 80       	mov    0x801132bc,%eax
801036fc:	8d 50 01             	lea    0x1(%eax),%edx
801036ff:	89 d0                	mov    %edx,%eax
80103701:	c1 e0 02             	shl    $0x2,%eax
80103704:	01 d0                	add    %edx,%eax
80103706:	01 c0                	add    %eax,%eax
80103708:	01 c8                	add    %ecx,%eax
8010370a:	83 f8 1e             	cmp    $0x1e,%eax
8010370d:	7e 17                	jle    80103726 <begin_op+0x6f>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
8010370f:	83 ec 08             	sub    $0x8,%esp
80103712:	68 80 32 11 80       	push   $0x80113280
80103717:	68 80 32 11 80       	push   $0x80113280
8010371c:	e8 74 18 00 00       	call   80104f95 <sleep>
80103721:	83 c4 10             	add    $0x10,%esp
80103724:	eb ab                	jmp    801036d1 <begin_op+0x1a>
    } else {
      log.outstanding += 1;
80103726:	a1 bc 32 11 80       	mov    0x801132bc,%eax
8010372b:	83 c0 01             	add    $0x1,%eax
8010372e:	a3 bc 32 11 80       	mov    %eax,0x801132bc
      release(&log.lock);
80103733:	83 ec 0c             	sub    $0xc,%esp
80103736:	68 80 32 11 80       	push   $0x80113280
8010373b:	e8 d3 1b 00 00       	call   80105313 <release>
80103740:	83 c4 10             	add    $0x10,%esp
      break;
80103743:	90                   	nop
    }
  }
}
80103744:	90                   	nop
80103745:	c9                   	leave  
80103746:	c3                   	ret    

80103747 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
80103747:	f3 0f 1e fb          	endbr32 
8010374b:	55                   	push   %ebp
8010374c:	89 e5                	mov    %esp,%ebp
8010374e:	83 ec 18             	sub    $0x18,%esp
  int do_commit = 0;
80103751:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)

  acquire(&log.lock);
80103758:	83 ec 0c             	sub    $0xc,%esp
8010375b:	68 80 32 11 80       	push   $0x80113280
80103760:	e8 43 1b 00 00       	call   801052a8 <acquire>
80103765:	83 c4 10             	add    $0x10,%esp
  log.outstanding -= 1;
80103768:	a1 bc 32 11 80       	mov    0x801132bc,%eax
8010376d:	83 e8 01             	sub    $0x1,%eax
80103770:	a3 bc 32 11 80       	mov    %eax,0x801132bc
  if(log.committing)
80103775:	a1 c0 32 11 80       	mov    0x801132c0,%eax
8010377a:	85 c0                	test   %eax,%eax
8010377c:	74 0d                	je     8010378b <end_op+0x44>
    panic("log.committing");
8010377e:	83 ec 0c             	sub    $0xc,%esp
80103781:	68 dc 8c 10 80       	push   $0x80108cdc
80103786:	e8 0c ce ff ff       	call   80100597 <panic>
  if(log.outstanding == 0){
8010378b:	a1 bc 32 11 80       	mov    0x801132bc,%eax
80103790:	85 c0                	test   %eax,%eax
80103792:	75 13                	jne    801037a7 <end_op+0x60>
    do_commit = 1;
80103794:	c7 45 f4 01 00 00 00 	movl   $0x1,-0xc(%ebp)
    log.committing = 1;
8010379b:	c7 05 c0 32 11 80 01 	movl   $0x1,0x801132c0
801037a2:	00 00 00 
801037a5:	eb 10                	jmp    801037b7 <end_op+0x70>
  } else {
    // begin_op() may be waiting for log space.
    wakeup(&log);
801037a7:	83 ec 0c             	sub    $0xc,%esp
801037aa:	68 80 32 11 80       	push   $0x80113280
801037af:	e8 d5 18 00 00       	call   80105089 <wakeup>
801037b4:	83 c4 10             	add    $0x10,%esp
  }
  release(&log.lock);
801037b7:	83 ec 0c             	sub    $0xc,%esp
801037ba:	68 80 32 11 80       	push   $0x80113280
801037bf:	e8 4f 1b 00 00       	call   80105313 <release>
801037c4:	83 c4 10             	add    $0x10,%esp

  if(do_commit){
801037c7:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801037cb:	74 3f                	je     8010380c <end_op+0xc5>
    // call commit w/o holding locks, since not allowed
    // to sleep with locks.
    commit();
801037cd:	e8 fa 00 00 00       	call   801038cc <commit>
    acquire(&log.lock);
801037d2:	83 ec 0c             	sub    $0xc,%esp
801037d5:	68 80 32 11 80       	push   $0x80113280
801037da:	e8 c9 1a 00 00       	call   801052a8 <acquire>
801037df:	83 c4 10             	add    $0x10,%esp
    log.committing = 0;
801037e2:	c7 05 c0 32 11 80 00 	movl   $0x0,0x801132c0
801037e9:	00 00 00 
    wakeup(&log);
801037ec:	83 ec 0c             	sub    $0xc,%esp
801037ef:	68 80 32 11 80       	push   $0x80113280
801037f4:	e8 90 18 00 00       	call   80105089 <wakeup>
801037f9:	83 c4 10             	add    $0x10,%esp
    release(&log.lock);
801037fc:	83 ec 0c             	sub    $0xc,%esp
801037ff:	68 80 32 11 80       	push   $0x80113280
80103804:	e8 0a 1b 00 00       	call   80105313 <release>
80103809:	83 c4 10             	add    $0x10,%esp
  }
}
8010380c:	90                   	nop
8010380d:	c9                   	leave  
8010380e:	c3                   	ret    

8010380f <write_log>:

// Copy modified blocks from cache to log.
static void 
write_log(void)
{
8010380f:	f3 0f 1e fb          	endbr32 
80103813:	55                   	push   %ebp
80103814:	89 e5                	mov    %esp,%ebp
80103816:	83 ec 18             	sub    $0x18,%esp
  int tail;

  for (tail = 0; tail < log.lh.n; tail++) {
80103819:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80103820:	e9 95 00 00 00       	jmp    801038ba <write_log+0xab>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
80103825:	8b 15 b4 32 11 80    	mov    0x801132b4,%edx
8010382b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010382e:	01 d0                	add    %edx,%eax
80103830:	83 c0 01             	add    $0x1,%eax
80103833:	89 c2                	mov    %eax,%edx
80103835:	a1 c4 32 11 80       	mov    0x801132c4,%eax
8010383a:	83 ec 08             	sub    $0x8,%esp
8010383d:	52                   	push   %edx
8010383e:	50                   	push   %eax
8010383f:	e8 7b c9 ff ff       	call   801001bf <bread>
80103844:	83 c4 10             	add    $0x10,%esp
80103847:	89 45 f0             	mov    %eax,-0x10(%ebp)
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
8010384a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010384d:	83 c0 10             	add    $0x10,%eax
80103850:	8b 04 85 8c 32 11 80 	mov    -0x7feecd74(,%eax,4),%eax
80103857:	89 c2                	mov    %eax,%edx
80103859:	a1 c4 32 11 80       	mov    0x801132c4,%eax
8010385e:	83 ec 08             	sub    $0x8,%esp
80103861:	52                   	push   %edx
80103862:	50                   	push   %eax
80103863:	e8 57 c9 ff ff       	call   801001bf <bread>
80103868:	83 c4 10             	add    $0x10,%esp
8010386b:	89 45 ec             	mov    %eax,-0x14(%ebp)
    memmove(to->data, from->data, BSIZE);
8010386e:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103871:	8d 50 18             	lea    0x18(%eax),%edx
80103874:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103877:	83 c0 18             	add    $0x18,%eax
8010387a:	83 ec 04             	sub    $0x4,%esp
8010387d:	68 00 02 00 00       	push   $0x200
80103882:	52                   	push   %edx
80103883:	50                   	push   %eax
80103884:	e8 62 1d 00 00       	call   801055eb <memmove>
80103889:	83 c4 10             	add    $0x10,%esp
    bwrite(to);  // write the log
8010388c:	83 ec 0c             	sub    $0xc,%esp
8010388f:	ff 75 f0             	pushl  -0x10(%ebp)
80103892:	e8 65 c9 ff ff       	call   801001fc <bwrite>
80103897:	83 c4 10             	add    $0x10,%esp
    brelse(from); 
8010389a:	83 ec 0c             	sub    $0xc,%esp
8010389d:	ff 75 ec             	pushl  -0x14(%ebp)
801038a0:	e8 9a c9 ff ff       	call   8010023f <brelse>
801038a5:	83 c4 10             	add    $0x10,%esp
    brelse(to);
801038a8:	83 ec 0c             	sub    $0xc,%esp
801038ab:	ff 75 f0             	pushl  -0x10(%ebp)
801038ae:	e8 8c c9 ff ff       	call   8010023f <brelse>
801038b3:	83 c4 10             	add    $0x10,%esp
  for (tail = 0; tail < log.lh.n; tail++) {
801038b6:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801038ba:	a1 c8 32 11 80       	mov    0x801132c8,%eax
801038bf:	39 45 f4             	cmp    %eax,-0xc(%ebp)
801038c2:	0f 8c 5d ff ff ff    	jl     80103825 <write_log+0x16>
  }
}
801038c8:	90                   	nop
801038c9:	90                   	nop
801038ca:	c9                   	leave  
801038cb:	c3                   	ret    

801038cc <commit>:

static void
commit()
{
801038cc:	f3 0f 1e fb          	endbr32 
801038d0:	55                   	push   %ebp
801038d1:	89 e5                	mov    %esp,%ebp
801038d3:	83 ec 08             	sub    $0x8,%esp
  if (log.lh.n > 0) {
801038d6:	a1 c8 32 11 80       	mov    0x801132c8,%eax
801038db:	85 c0                	test   %eax,%eax
801038dd:	7e 1e                	jle    801038fd <commit+0x31>
    write_log();     // Write modified blocks from cache to log
801038df:	e8 2b ff ff ff       	call   8010380f <write_log>
    write_head();    // Write header to disk -- the real commit
801038e4:	e8 21 fd ff ff       	call   8010360a <write_head>
    install_trans(); // Now install writes to home locations
801038e9:	e8 e7 fb ff ff       	call   801034d5 <install_trans>
    log.lh.n = 0; 
801038ee:	c7 05 c8 32 11 80 00 	movl   $0x0,0x801132c8
801038f5:	00 00 00 
    write_head();    // Erase the transaction from the log
801038f8:	e8 0d fd ff ff       	call   8010360a <write_head>
  }
}
801038fd:	90                   	nop
801038fe:	c9                   	leave  
801038ff:	c3                   	ret    

80103900 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
80103900:	f3 0f 1e fb          	endbr32 
80103904:	55                   	push   %ebp
80103905:	89 e5                	mov    %esp,%ebp
80103907:	83 ec 18             	sub    $0x18,%esp
  int i;

  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
8010390a:	a1 c8 32 11 80       	mov    0x801132c8,%eax
8010390f:	83 f8 1d             	cmp    $0x1d,%eax
80103912:	7f 12                	jg     80103926 <log_write+0x26>
80103914:	a1 c8 32 11 80       	mov    0x801132c8,%eax
80103919:	8b 15 b8 32 11 80    	mov    0x801132b8,%edx
8010391f:	83 ea 01             	sub    $0x1,%edx
80103922:	39 d0                	cmp    %edx,%eax
80103924:	7c 0d                	jl     80103933 <log_write+0x33>
    panic("too big a transaction");
80103926:	83 ec 0c             	sub    $0xc,%esp
80103929:	68 eb 8c 10 80       	push   $0x80108ceb
8010392e:	e8 64 cc ff ff       	call   80100597 <panic>
  if (log.outstanding < 1)
80103933:	a1 bc 32 11 80       	mov    0x801132bc,%eax
80103938:	85 c0                	test   %eax,%eax
8010393a:	7f 0d                	jg     80103949 <log_write+0x49>
    panic("log_write outside of trans");
8010393c:	83 ec 0c             	sub    $0xc,%esp
8010393f:	68 01 8d 10 80       	push   $0x80108d01
80103944:	e8 4e cc ff ff       	call   80100597 <panic>

  acquire(&log.lock);
80103949:	83 ec 0c             	sub    $0xc,%esp
8010394c:	68 80 32 11 80       	push   $0x80113280
80103951:	e8 52 19 00 00       	call   801052a8 <acquire>
80103956:	83 c4 10             	add    $0x10,%esp
  for (i = 0; i < log.lh.n; i++) {
80103959:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80103960:	eb 1d                	jmp    8010397f <log_write+0x7f>
    if (log.lh.block[i] == b->blockno)   // log absorbtion
80103962:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103965:	83 c0 10             	add    $0x10,%eax
80103968:	8b 04 85 8c 32 11 80 	mov    -0x7feecd74(,%eax,4),%eax
8010396f:	89 c2                	mov    %eax,%edx
80103971:	8b 45 08             	mov    0x8(%ebp),%eax
80103974:	8b 40 08             	mov    0x8(%eax),%eax
80103977:	39 c2                	cmp    %eax,%edx
80103979:	74 10                	je     8010398b <log_write+0x8b>
  for (i = 0; i < log.lh.n; i++) {
8010397b:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010397f:	a1 c8 32 11 80       	mov    0x801132c8,%eax
80103984:	39 45 f4             	cmp    %eax,-0xc(%ebp)
80103987:	7c d9                	jl     80103962 <log_write+0x62>
80103989:	eb 01                	jmp    8010398c <log_write+0x8c>
      break;
8010398b:	90                   	nop
  }
  log.lh.block[i] = b->blockno;
8010398c:	8b 45 08             	mov    0x8(%ebp),%eax
8010398f:	8b 40 08             	mov    0x8(%eax),%eax
80103992:	89 c2                	mov    %eax,%edx
80103994:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103997:	83 c0 10             	add    $0x10,%eax
8010399a:	89 14 85 8c 32 11 80 	mov    %edx,-0x7feecd74(,%eax,4)
  if (i == log.lh.n)
801039a1:	a1 c8 32 11 80       	mov    0x801132c8,%eax
801039a6:	39 45 f4             	cmp    %eax,-0xc(%ebp)
801039a9:	75 0d                	jne    801039b8 <log_write+0xb8>
    log.lh.n++;
801039ab:	a1 c8 32 11 80       	mov    0x801132c8,%eax
801039b0:	83 c0 01             	add    $0x1,%eax
801039b3:	a3 c8 32 11 80       	mov    %eax,0x801132c8
  b->flags |= B_DIRTY; // prevent eviction
801039b8:	8b 45 08             	mov    0x8(%ebp),%eax
801039bb:	8b 00                	mov    (%eax),%eax
801039bd:	83 c8 04             	or     $0x4,%eax
801039c0:	89 c2                	mov    %eax,%edx
801039c2:	8b 45 08             	mov    0x8(%ebp),%eax
801039c5:	89 10                	mov    %edx,(%eax)
  release(&log.lock);
801039c7:	83 ec 0c             	sub    $0xc,%esp
801039ca:	68 80 32 11 80       	push   $0x80113280
801039cf:	e8 3f 19 00 00       	call   80105313 <release>
801039d4:	83 c4 10             	add    $0x10,%esp
}
801039d7:	90                   	nop
801039d8:	c9                   	leave  
801039d9:	c3                   	ret    

801039da <v2p>:
801039da:	55                   	push   %ebp
801039db:	89 e5                	mov    %esp,%ebp
801039dd:	8b 45 08             	mov    0x8(%ebp),%eax
801039e0:	05 00 00 00 80       	add    $0x80000000,%eax
801039e5:	5d                   	pop    %ebp
801039e6:	c3                   	ret    

801039e7 <p2v>:
static inline void *p2v(uint a) { return (void *) ((a) + KERNBASE); }
801039e7:	55                   	push   %ebp
801039e8:	89 e5                	mov    %esp,%ebp
801039ea:	8b 45 08             	mov    0x8(%ebp),%eax
801039ed:	05 00 00 00 80       	add    $0x80000000,%eax
801039f2:	5d                   	pop    %ebp
801039f3:	c3                   	ret    

801039f4 <xchg>:
  asm volatile("sti");
}

static inline uint
xchg(volatile uint *addr, uint newval)
{
801039f4:	55                   	push   %ebp
801039f5:	89 e5                	mov    %esp,%ebp
801039f7:	83 ec 10             	sub    $0x10,%esp
  uint result;
  
  // The + in "+m" denotes a read-modify-write operand.
  asm volatile("lock; xchgl %0, %1" :
801039fa:	8b 55 08             	mov    0x8(%ebp),%edx
801039fd:	8b 45 0c             	mov    0xc(%ebp),%eax
80103a00:	8b 4d 08             	mov    0x8(%ebp),%ecx
80103a03:	f0 87 02             	lock xchg %eax,(%edx)
80103a06:	89 45 fc             	mov    %eax,-0x4(%ebp)
               "+m" (*addr), "=a" (result) :
               "1" (newval) :
               "cc");
  return result;
80103a09:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80103a0c:	c9                   	leave  
80103a0d:	c3                   	ret    

80103a0e <main>:
// Bootstrap processor starts running C code here.
// Allocate a real stack and switch to it, first
// doing some setup required for memory allocator to work.
int
main(void)
{
80103a0e:	f3 0f 1e fb          	endbr32 
80103a12:	8d 4c 24 04          	lea    0x4(%esp),%ecx
80103a16:	83 e4 f0             	and    $0xfffffff0,%esp
80103a19:	ff 71 fc             	pushl  -0x4(%ecx)
80103a1c:	55                   	push   %ebp
80103a1d:	89 e5                	mov    %esp,%ebp
80103a1f:	51                   	push   %ecx
80103a20:	83 ec 04             	sub    $0x4,%esp
  kinit1(end, P2V(4*1024*1024)); // phys page allocator
80103a23:	83 ec 08             	sub    $0x8,%esp
80103a26:	68 00 00 40 80       	push   $0x80400000
80103a2b:	68 5c 61 11 80       	push   $0x8011615c
80103a30:	e8 fa f1 ff ff       	call   80102c2f <kinit1>
80103a35:	83 c4 10             	add    $0x10,%esp
  kvmalloc();      // kernel page table
80103a38:	e8 81 48 00 00       	call   801082be <kvmalloc>
  mpinit();        // collect info about this machine
80103a3d:	e8 5a 04 00 00       	call   80103e9c <mpinit>
  lapicinit();
80103a42:	e8 a4 f5 ff ff       	call   80102feb <lapicinit>
  seginit();       // set up segments
80103a47:	e8 0b 42 00 00       	call   80107c57 <seginit>
  cprintf("\ncpu%d: starting xv6\n\n", cpu->id);
80103a4c:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80103a52:	0f b6 00             	movzbl (%eax),%eax
80103a55:	0f b6 c0             	movzbl %al,%eax
80103a58:	83 ec 08             	sub    $0x8,%esp
80103a5b:	50                   	push   %eax
80103a5c:	68 1c 8d 10 80       	push   $0x80108d1c
80103a61:	e8 78 c9 ff ff       	call   801003de <cprintf>
80103a66:	83 c4 10             	add    $0x10,%esp
  picinit();       // interrupt controller
80103a69:	e8 b6 06 00 00       	call   80104124 <picinit>
  ioapicinit();    // another interrupt controller
80103a6e:	e8 a9 f0 ff ff       	call   80102b1c <ioapicinit>
  consoleinit();   // I/O devices & their interrupts
80103a73:	e8 00 d1 ff ff       	call   80100b78 <consoleinit>
  uartinit();      // serial port
80103a78:	e8 26 35 00 00       	call   80106fa3 <uartinit>
  pinit();         // process table
80103a7d:	e8 ba 0b 00 00       	call   8010463c <pinit>
  tvinit();        // trap vectors
80103a82:	e8 16 30 00 00       	call   80106a9d <tvinit>
  binit();         // buffer cache
80103a87:	e8 a8 c5 ff ff       	call   80100034 <binit>
  fileinit();      // file table
80103a8c:	e8 4b d5 ff ff       	call   80100fdc <fileinit>
  ideinit();       // disk
80103a91:	e8 76 ec ff ff       	call   8010270c <ideinit>
  if(!ismp)
80103a96:	a1 64 33 11 80       	mov    0x80113364,%eax
80103a9b:	85 c0                	test   %eax,%eax
80103a9d:	75 05                	jne    80103aa4 <main+0x96>
    timerinit();   // uniprocessor timer
80103a9f:	e8 45 2f 00 00       	call   801069e9 <timerinit>
  startothers();   // start other processors
80103aa4:	e8 87 00 00 00       	call   80103b30 <startothers>
  kinit2(P2V(4*1024*1024), P2V(PHYSTOP)); // must come after startothers()
80103aa9:	83 ec 08             	sub    $0x8,%esp
80103aac:	68 00 00 00 8e       	push   $0x8e000000
80103ab1:	68 00 00 40 80       	push   $0x80400000
80103ab6:	e8 b1 f1 ff ff       	call   80102c6c <kinit2>
80103abb:	83 c4 10             	add    $0x10,%esp
  userinit();      // first user process
80103abe:	e8 a7 0c 00 00       	call   8010476a <userinit>
  // Finish setting up this processor in mpmain.
  mpmain();
80103ac3:	e8 1e 00 00 00       	call   80103ae6 <mpmain>

80103ac8 <mpenter>:
}

// Other CPUs jump here from entryother.S.
static void
mpenter(void)
{
80103ac8:	f3 0f 1e fb          	endbr32 
80103acc:	55                   	push   %ebp
80103acd:	89 e5                	mov    %esp,%ebp
80103acf:	83 ec 08             	sub    $0x8,%esp
  switchkvm(); 
80103ad2:	e8 03 48 00 00       	call   801082da <switchkvm>
  seginit();
80103ad7:	e8 7b 41 00 00       	call   80107c57 <seginit>
  lapicinit();
80103adc:	e8 0a f5 ff ff       	call   80102feb <lapicinit>
  mpmain();
80103ae1:	e8 00 00 00 00       	call   80103ae6 <mpmain>

80103ae6 <mpmain>:
}

// Common CPU setup code.
static void
mpmain(void)
{
80103ae6:	f3 0f 1e fb          	endbr32 
80103aea:	55                   	push   %ebp
80103aeb:	89 e5                	mov    %esp,%ebp
80103aed:	83 ec 08             	sub    $0x8,%esp
  cprintf("cpu%d: starting\n", cpu->id);
80103af0:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80103af6:	0f b6 00             	movzbl (%eax),%eax
80103af9:	0f b6 c0             	movzbl %al,%eax
80103afc:	83 ec 08             	sub    $0x8,%esp
80103aff:	50                   	push   %eax
80103b00:	68 33 8d 10 80       	push   $0x80108d33
80103b05:	e8 d4 c8 ff ff       	call   801003de <cprintf>
80103b0a:	83 c4 10             	add    $0x10,%esp
  idtinit();       // load idt register
80103b0d:	e8 05 31 00 00       	call   80106c17 <idtinit>
  xchg(&cpu->started, 1); // tell startothers() we're up
80103b12:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80103b18:	05 a8 00 00 00       	add    $0xa8,%eax
80103b1d:	83 ec 08             	sub    $0x8,%esp
80103b20:	6a 01                	push   $0x1
80103b22:	50                   	push   %eax
80103b23:	e8 cc fe ff ff       	call   801039f4 <xchg>
80103b28:	83 c4 10             	add    $0x10,%esp
  scheduler();     // start running processes
80103b2b:	e8 4f 12 00 00       	call   80104d7f <scheduler>

80103b30 <startothers>:
pde_t entrypgdir[];  // For entry.S

// Start the non-boot (AP) processors.
static void
startothers(void)
{
80103b30:	f3 0f 1e fb          	endbr32 
80103b34:	55                   	push   %ebp
80103b35:	89 e5                	mov    %esp,%ebp
80103b37:	83 ec 18             	sub    $0x18,%esp
  char *stack;

  // Write entry code to unused memory at 0x7000.
  // The linker has placed the image of entryother.S in
  // _binary_entryother_start.
  code = p2v(0x7000);
80103b3a:	68 00 70 00 00       	push   $0x7000
80103b3f:	e8 a3 fe ff ff       	call   801039e7 <p2v>
80103b44:	83 c4 04             	add    $0x4,%esp
80103b47:	89 45 f0             	mov    %eax,-0x10(%ebp)
  memmove(code, _binary_entryother_start, (uint)_binary_entryother_size);
80103b4a:	b8 8a 00 00 00       	mov    $0x8a,%eax
80103b4f:	83 ec 04             	sub    $0x4,%esp
80103b52:	50                   	push   %eax
80103b53:	68 2c c5 10 80       	push   $0x8010c52c
80103b58:	ff 75 f0             	pushl  -0x10(%ebp)
80103b5b:	e8 8b 1a 00 00       	call   801055eb <memmove>
80103b60:	83 c4 10             	add    $0x10,%esp

  for(c = cpus; c < cpus+ncpu; c++){
80103b63:	c7 45 f4 80 33 11 80 	movl   $0x80113380,-0xc(%ebp)
80103b6a:	e9 8e 00 00 00       	jmp    80103bfd <startothers+0xcd>
    if(c == cpus+cpunum())  // We've started already.
80103b6f:	e8 9a f5 ff ff       	call   8010310e <cpunum>
80103b74:	69 c0 bc 00 00 00    	imul   $0xbc,%eax,%eax
80103b7a:	05 80 33 11 80       	add    $0x80113380,%eax
80103b7f:	39 45 f4             	cmp    %eax,-0xc(%ebp)
80103b82:	74 71                	je     80103bf5 <startothers+0xc5>
      continue;

    // Tell entryother.S what stack to use, where to enter, and what 
    // pgdir to use. We cannot use kpgdir yet, because the AP processor
    // is running in low  memory, so we use entrypgdir for the APs too.
    stack = kalloc();
80103b84:	e8 fb f1 ff ff       	call   80102d84 <kalloc>
80103b89:	89 45 ec             	mov    %eax,-0x14(%ebp)
    *(void**)(code-4) = stack + KSTACKSIZE;
80103b8c:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103b8f:	83 e8 04             	sub    $0x4,%eax
80103b92:	8b 55 ec             	mov    -0x14(%ebp),%edx
80103b95:	81 c2 00 10 00 00    	add    $0x1000,%edx
80103b9b:	89 10                	mov    %edx,(%eax)
    *(void**)(code-8) = mpenter;
80103b9d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103ba0:	83 e8 08             	sub    $0x8,%eax
80103ba3:	c7 00 c8 3a 10 80    	movl   $0x80103ac8,(%eax)
    *(int**)(code-12) = (void *) v2p(entrypgdir);
80103ba9:	83 ec 0c             	sub    $0xc,%esp
80103bac:	68 00 b0 10 80       	push   $0x8010b000
80103bb1:	e8 24 fe ff ff       	call   801039da <v2p>
80103bb6:	83 c4 10             	add    $0x10,%esp
80103bb9:	8b 55 f0             	mov    -0x10(%ebp),%edx
80103bbc:	83 ea 0c             	sub    $0xc,%edx
80103bbf:	89 02                	mov    %eax,(%edx)

    lapicstartap(c->id, v2p(code));
80103bc1:	83 ec 0c             	sub    $0xc,%esp
80103bc4:	ff 75 f0             	pushl  -0x10(%ebp)
80103bc7:	e8 0e fe ff ff       	call   801039da <v2p>
80103bcc:	83 c4 10             	add    $0x10,%esp
80103bcf:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103bd2:	0f b6 12             	movzbl (%edx),%edx
80103bd5:	0f b6 d2             	movzbl %dl,%edx
80103bd8:	83 ec 08             	sub    $0x8,%esp
80103bdb:	50                   	push   %eax
80103bdc:	52                   	push   %edx
80103bdd:	e8 b2 f5 ff ff       	call   80103194 <lapicstartap>
80103be2:	83 c4 10             	add    $0x10,%esp

    // wait for cpu to finish mpmain()
    while(c->started == 0)
80103be5:	90                   	nop
80103be6:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103be9:	8b 80 a8 00 00 00    	mov    0xa8(%eax),%eax
80103bef:	85 c0                	test   %eax,%eax
80103bf1:	74 f3                	je     80103be6 <startothers+0xb6>
80103bf3:	eb 01                	jmp    80103bf6 <startothers+0xc6>
      continue;
80103bf5:	90                   	nop
  for(c = cpus; c < cpus+ncpu; c++){
80103bf6:	81 45 f4 bc 00 00 00 	addl   $0xbc,-0xc(%ebp)
80103bfd:	a1 60 39 11 80       	mov    0x80113960,%eax
80103c02:	69 c0 bc 00 00 00    	imul   $0xbc,%eax,%eax
80103c08:	05 80 33 11 80       	add    $0x80113380,%eax
80103c0d:	39 45 f4             	cmp    %eax,-0xc(%ebp)
80103c10:	0f 82 59 ff ff ff    	jb     80103b6f <startothers+0x3f>
      ;
  }
}
80103c16:	90                   	nop
80103c17:	90                   	nop
80103c18:	c9                   	leave  
80103c19:	c3                   	ret    

80103c1a <p2v>:
80103c1a:	55                   	push   %ebp
80103c1b:	89 e5                	mov    %esp,%ebp
80103c1d:	8b 45 08             	mov    0x8(%ebp),%eax
80103c20:	05 00 00 00 80       	add    $0x80000000,%eax
80103c25:	5d                   	pop    %ebp
80103c26:	c3                   	ret    

80103c27 <inb>:
{
80103c27:	55                   	push   %ebp
80103c28:	89 e5                	mov    %esp,%ebp
80103c2a:	83 ec 14             	sub    $0x14,%esp
80103c2d:	8b 45 08             	mov    0x8(%ebp),%eax
80103c30:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80103c34:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
80103c38:	89 c2                	mov    %eax,%edx
80103c3a:	ec                   	in     (%dx),%al
80103c3b:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80103c3e:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
80103c42:	c9                   	leave  
80103c43:	c3                   	ret    

80103c44 <outb>:
{
80103c44:	55                   	push   %ebp
80103c45:	89 e5                	mov    %esp,%ebp
80103c47:	83 ec 08             	sub    $0x8,%esp
80103c4a:	8b 45 08             	mov    0x8(%ebp),%eax
80103c4d:	8b 55 0c             	mov    0xc(%ebp),%edx
80103c50:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
80103c54:	89 d0                	mov    %edx,%eax
80103c56:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80103c59:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
80103c5d:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
80103c61:	ee                   	out    %al,(%dx)
}
80103c62:	90                   	nop
80103c63:	c9                   	leave  
80103c64:	c3                   	ret    

80103c65 <mpbcpu>:
int ncpu;
uchar ioapicid;

int
mpbcpu(void)
{
80103c65:	f3 0f 1e fb          	endbr32 
80103c69:	55                   	push   %ebp
80103c6a:	89 e5                	mov    %esp,%ebp
  return bcpu-cpus;
80103c6c:	a1 68 c6 10 80       	mov    0x8010c668,%eax
80103c71:	2d 80 33 11 80       	sub    $0x80113380,%eax
80103c76:	c1 f8 02             	sar    $0x2,%eax
80103c79:	69 c0 cf 46 7d 67    	imul   $0x677d46cf,%eax,%eax
}
80103c7f:	5d                   	pop    %ebp
80103c80:	c3                   	ret    

80103c81 <sum>:

static uchar
sum(uchar *addr, int len)
{
80103c81:	f3 0f 1e fb          	endbr32 
80103c85:	55                   	push   %ebp
80103c86:	89 e5                	mov    %esp,%ebp
80103c88:	83 ec 10             	sub    $0x10,%esp
  int i, sum;
  
  sum = 0;
80103c8b:	c7 45 f8 00 00 00 00 	movl   $0x0,-0x8(%ebp)
  for(i=0; i<len; i++)
80103c92:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
80103c99:	eb 15                	jmp    80103cb0 <sum+0x2f>
    sum += addr[i];
80103c9b:	8b 55 fc             	mov    -0x4(%ebp),%edx
80103c9e:	8b 45 08             	mov    0x8(%ebp),%eax
80103ca1:	01 d0                	add    %edx,%eax
80103ca3:	0f b6 00             	movzbl (%eax),%eax
80103ca6:	0f b6 c0             	movzbl %al,%eax
80103ca9:	01 45 f8             	add    %eax,-0x8(%ebp)
  for(i=0; i<len; i++)
80103cac:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
80103cb0:	8b 45 fc             	mov    -0x4(%ebp),%eax
80103cb3:	3b 45 0c             	cmp    0xc(%ebp),%eax
80103cb6:	7c e3                	jl     80103c9b <sum+0x1a>
  return sum;
80103cb8:	8b 45 f8             	mov    -0x8(%ebp),%eax
}
80103cbb:	c9                   	leave  
80103cbc:	c3                   	ret    

80103cbd <mpsearch1>:

// Look for an MP structure in the len bytes at addr.
static struct mp*
mpsearch1(uint a, int len)
{
80103cbd:	f3 0f 1e fb          	endbr32 
80103cc1:	55                   	push   %ebp
80103cc2:	89 e5                	mov    %esp,%ebp
80103cc4:	83 ec 18             	sub    $0x18,%esp
  uchar *e, *p, *addr;

  addr = p2v(a);
80103cc7:	ff 75 08             	pushl  0x8(%ebp)
80103cca:	e8 4b ff ff ff       	call   80103c1a <p2v>
80103ccf:	83 c4 04             	add    $0x4,%esp
80103cd2:	89 45 f0             	mov    %eax,-0x10(%ebp)
  e = addr+len;
80103cd5:	8b 55 0c             	mov    0xc(%ebp),%edx
80103cd8:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103cdb:	01 d0                	add    %edx,%eax
80103cdd:	89 45 ec             	mov    %eax,-0x14(%ebp)
  for(p = addr; p < e; p += sizeof(struct mp))
80103ce0:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103ce3:	89 45 f4             	mov    %eax,-0xc(%ebp)
80103ce6:	eb 36                	jmp    80103d1e <mpsearch1+0x61>
    if(memcmp(p, "_MP_", 4) == 0 && sum(p, sizeof(struct mp)) == 0)
80103ce8:	83 ec 04             	sub    $0x4,%esp
80103ceb:	6a 04                	push   $0x4
80103ced:	68 44 8d 10 80       	push   $0x80108d44
80103cf2:	ff 75 f4             	pushl  -0xc(%ebp)
80103cf5:	e8 95 18 00 00       	call   8010558f <memcmp>
80103cfa:	83 c4 10             	add    $0x10,%esp
80103cfd:	85 c0                	test   %eax,%eax
80103cff:	75 19                	jne    80103d1a <mpsearch1+0x5d>
80103d01:	83 ec 08             	sub    $0x8,%esp
80103d04:	6a 10                	push   $0x10
80103d06:	ff 75 f4             	pushl  -0xc(%ebp)
80103d09:	e8 73 ff ff ff       	call   80103c81 <sum>
80103d0e:	83 c4 10             	add    $0x10,%esp
80103d11:	84 c0                	test   %al,%al
80103d13:	75 05                	jne    80103d1a <mpsearch1+0x5d>
      return (struct mp*)p;
80103d15:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103d18:	eb 11                	jmp    80103d2b <mpsearch1+0x6e>
  for(p = addr; p < e; p += sizeof(struct mp))
80103d1a:	83 45 f4 10          	addl   $0x10,-0xc(%ebp)
80103d1e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103d21:	3b 45 ec             	cmp    -0x14(%ebp),%eax
80103d24:	72 c2                	jb     80103ce8 <mpsearch1+0x2b>
  return 0;
80103d26:	b8 00 00 00 00       	mov    $0x0,%eax
}
80103d2b:	c9                   	leave  
80103d2c:	c3                   	ret    

80103d2d <mpsearch>:
// 1) in the first KB of the EBDA;
// 2) in the last KB of system base memory;
// 3) in the BIOS ROM between 0xE0000 and 0xFFFFF.
static struct mp*
mpsearch(void)
{
80103d2d:	f3 0f 1e fb          	endbr32 
80103d31:	55                   	push   %ebp
80103d32:	89 e5                	mov    %esp,%ebp
80103d34:	83 ec 18             	sub    $0x18,%esp
  uchar *bda;
  uint p;
  struct mp *mp;

  bda = (uchar *) P2V(0x400);
80103d37:	c7 45 f4 00 04 00 80 	movl   $0x80000400,-0xc(%ebp)
  if((p = ((bda[0x0F]<<8)| bda[0x0E]) << 4)){
80103d3e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103d41:	83 c0 0f             	add    $0xf,%eax
80103d44:	0f b6 00             	movzbl (%eax),%eax
80103d47:	0f b6 c0             	movzbl %al,%eax
80103d4a:	c1 e0 08             	shl    $0x8,%eax
80103d4d:	89 c2                	mov    %eax,%edx
80103d4f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103d52:	83 c0 0e             	add    $0xe,%eax
80103d55:	0f b6 00             	movzbl (%eax),%eax
80103d58:	0f b6 c0             	movzbl %al,%eax
80103d5b:	09 d0                	or     %edx,%eax
80103d5d:	c1 e0 04             	shl    $0x4,%eax
80103d60:	89 45 f0             	mov    %eax,-0x10(%ebp)
80103d63:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80103d67:	74 21                	je     80103d8a <mpsearch+0x5d>
    if((mp = mpsearch1(p, 1024)))
80103d69:	83 ec 08             	sub    $0x8,%esp
80103d6c:	68 00 04 00 00       	push   $0x400
80103d71:	ff 75 f0             	pushl  -0x10(%ebp)
80103d74:	e8 44 ff ff ff       	call   80103cbd <mpsearch1>
80103d79:	83 c4 10             	add    $0x10,%esp
80103d7c:	89 45 ec             	mov    %eax,-0x14(%ebp)
80103d7f:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80103d83:	74 51                	je     80103dd6 <mpsearch+0xa9>
      return mp;
80103d85:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103d88:	eb 61                	jmp    80103deb <mpsearch+0xbe>
  } else {
    p = ((bda[0x14]<<8)|bda[0x13])*1024;
80103d8a:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103d8d:	83 c0 14             	add    $0x14,%eax
80103d90:	0f b6 00             	movzbl (%eax),%eax
80103d93:	0f b6 c0             	movzbl %al,%eax
80103d96:	c1 e0 08             	shl    $0x8,%eax
80103d99:	89 c2                	mov    %eax,%edx
80103d9b:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103d9e:	83 c0 13             	add    $0x13,%eax
80103da1:	0f b6 00             	movzbl (%eax),%eax
80103da4:	0f b6 c0             	movzbl %al,%eax
80103da7:	09 d0                	or     %edx,%eax
80103da9:	c1 e0 0a             	shl    $0xa,%eax
80103dac:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if((mp = mpsearch1(p-1024, 1024)))
80103daf:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103db2:	2d 00 04 00 00       	sub    $0x400,%eax
80103db7:	83 ec 08             	sub    $0x8,%esp
80103dba:	68 00 04 00 00       	push   $0x400
80103dbf:	50                   	push   %eax
80103dc0:	e8 f8 fe ff ff       	call   80103cbd <mpsearch1>
80103dc5:	83 c4 10             	add    $0x10,%esp
80103dc8:	89 45 ec             	mov    %eax,-0x14(%ebp)
80103dcb:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80103dcf:	74 05                	je     80103dd6 <mpsearch+0xa9>
      return mp;
80103dd1:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103dd4:	eb 15                	jmp    80103deb <mpsearch+0xbe>
  }
  return mpsearch1(0xF0000, 0x10000);
80103dd6:	83 ec 08             	sub    $0x8,%esp
80103dd9:	68 00 00 01 00       	push   $0x10000
80103dde:	68 00 00 0f 00       	push   $0xf0000
80103de3:	e8 d5 fe ff ff       	call   80103cbd <mpsearch1>
80103de8:	83 c4 10             	add    $0x10,%esp
}
80103deb:	c9                   	leave  
80103dec:	c3                   	ret    

80103ded <mpconfig>:
// Check for correct signature, calculate the checksum and,
// if correct, check the version.
// To do: check extended table checksum.
static struct mpconf*
mpconfig(struct mp **pmp)
{
80103ded:	f3 0f 1e fb          	endbr32 
80103df1:	55                   	push   %ebp
80103df2:	89 e5                	mov    %esp,%ebp
80103df4:	83 ec 18             	sub    $0x18,%esp
  struct mpconf *conf;
  struct mp *mp;

  if((mp = mpsearch()) == 0 || mp->physaddr == 0)
80103df7:	e8 31 ff ff ff       	call   80103d2d <mpsearch>
80103dfc:	89 45 f4             	mov    %eax,-0xc(%ebp)
80103dff:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80103e03:	74 0a                	je     80103e0f <mpconfig+0x22>
80103e05:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103e08:	8b 40 04             	mov    0x4(%eax),%eax
80103e0b:	85 c0                	test   %eax,%eax
80103e0d:	75 0a                	jne    80103e19 <mpconfig+0x2c>
    return 0;
80103e0f:	b8 00 00 00 00       	mov    $0x0,%eax
80103e14:	e9 81 00 00 00       	jmp    80103e9a <mpconfig+0xad>
  conf = (struct mpconf*) p2v((uint) mp->physaddr);
80103e19:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103e1c:	8b 40 04             	mov    0x4(%eax),%eax
80103e1f:	83 ec 0c             	sub    $0xc,%esp
80103e22:	50                   	push   %eax
80103e23:	e8 f2 fd ff ff       	call   80103c1a <p2v>
80103e28:	83 c4 10             	add    $0x10,%esp
80103e2b:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(memcmp(conf, "PCMP", 4) != 0)
80103e2e:	83 ec 04             	sub    $0x4,%esp
80103e31:	6a 04                	push   $0x4
80103e33:	68 49 8d 10 80       	push   $0x80108d49
80103e38:	ff 75 f0             	pushl  -0x10(%ebp)
80103e3b:	e8 4f 17 00 00       	call   8010558f <memcmp>
80103e40:	83 c4 10             	add    $0x10,%esp
80103e43:	85 c0                	test   %eax,%eax
80103e45:	74 07                	je     80103e4e <mpconfig+0x61>
    return 0;
80103e47:	b8 00 00 00 00       	mov    $0x0,%eax
80103e4c:	eb 4c                	jmp    80103e9a <mpconfig+0xad>
  if(conf->version != 1 && conf->version != 4)
80103e4e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103e51:	0f b6 40 06          	movzbl 0x6(%eax),%eax
80103e55:	3c 01                	cmp    $0x1,%al
80103e57:	74 12                	je     80103e6b <mpconfig+0x7e>
80103e59:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103e5c:	0f b6 40 06          	movzbl 0x6(%eax),%eax
80103e60:	3c 04                	cmp    $0x4,%al
80103e62:	74 07                	je     80103e6b <mpconfig+0x7e>
    return 0;
80103e64:	b8 00 00 00 00       	mov    $0x0,%eax
80103e69:	eb 2f                	jmp    80103e9a <mpconfig+0xad>
  if(sum((uchar*)conf, conf->length) != 0)
80103e6b:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103e6e:	0f b7 40 04          	movzwl 0x4(%eax),%eax
80103e72:	0f b7 c0             	movzwl %ax,%eax
80103e75:	83 ec 08             	sub    $0x8,%esp
80103e78:	50                   	push   %eax
80103e79:	ff 75 f0             	pushl  -0x10(%ebp)
80103e7c:	e8 00 fe ff ff       	call   80103c81 <sum>
80103e81:	83 c4 10             	add    $0x10,%esp
80103e84:	84 c0                	test   %al,%al
80103e86:	74 07                	je     80103e8f <mpconfig+0xa2>
    return 0;
80103e88:	b8 00 00 00 00       	mov    $0x0,%eax
80103e8d:	eb 0b                	jmp    80103e9a <mpconfig+0xad>
  *pmp = mp;
80103e8f:	8b 45 08             	mov    0x8(%ebp),%eax
80103e92:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103e95:	89 10                	mov    %edx,(%eax)
  return conf;
80103e97:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
80103e9a:	c9                   	leave  
80103e9b:	c3                   	ret    

80103e9c <mpinit>:

void
mpinit(void)
{
80103e9c:	f3 0f 1e fb          	endbr32 
80103ea0:	55                   	push   %ebp
80103ea1:	89 e5                	mov    %esp,%ebp
80103ea3:	83 ec 28             	sub    $0x28,%esp
  struct mp *mp;
  struct mpconf *conf;
  struct mpproc *proc;
  struct mpioapic *ioapic;

  bcpu = &cpus[0];
80103ea6:	c7 05 68 c6 10 80 80 	movl   $0x80113380,0x8010c668
80103ead:	33 11 80 
  if((conf = mpconfig(&mp)) == 0)
80103eb0:	83 ec 0c             	sub    $0xc,%esp
80103eb3:	8d 45 e0             	lea    -0x20(%ebp),%eax
80103eb6:	50                   	push   %eax
80103eb7:	e8 31 ff ff ff       	call   80103ded <mpconfig>
80103ebc:	83 c4 10             	add    $0x10,%esp
80103ebf:	89 45 f0             	mov    %eax,-0x10(%ebp)
80103ec2:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80103ec6:	0f 84 ba 01 00 00    	je     80104086 <mpinit+0x1ea>
    return;
  ismp = 1;
80103ecc:	c7 05 64 33 11 80 01 	movl   $0x1,0x80113364
80103ed3:	00 00 00 
  lapic = (uint*)conf->lapicaddr;
80103ed6:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103ed9:	8b 40 24             	mov    0x24(%eax),%eax
80103edc:	a3 7c 32 11 80       	mov    %eax,0x8011327c
  for(p=(uchar*)(conf+1), e=(uchar*)conf+conf->length; p<e; ){
80103ee1:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103ee4:	83 c0 2c             	add    $0x2c,%eax
80103ee7:	89 45 f4             	mov    %eax,-0xc(%ebp)
80103eea:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103eed:	0f b7 40 04          	movzwl 0x4(%eax),%eax
80103ef1:	0f b7 d0             	movzwl %ax,%edx
80103ef4:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103ef7:	01 d0                	add    %edx,%eax
80103ef9:	89 45 ec             	mov    %eax,-0x14(%ebp)
80103efc:	e9 16 01 00 00       	jmp    80104017 <mpinit+0x17b>
    switch(*p){
80103f01:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103f04:	0f b6 00             	movzbl (%eax),%eax
80103f07:	0f b6 c0             	movzbl %al,%eax
80103f0a:	83 f8 04             	cmp    $0x4,%eax
80103f0d:	0f 8f e0 00 00 00    	jg     80103ff3 <mpinit+0x157>
80103f13:	83 f8 03             	cmp    $0x3,%eax
80103f16:	0f 8d d1 00 00 00    	jge    80103fed <mpinit+0x151>
80103f1c:	83 f8 02             	cmp    $0x2,%eax
80103f1f:	0f 84 b0 00 00 00    	je     80103fd5 <mpinit+0x139>
80103f25:	83 f8 02             	cmp    $0x2,%eax
80103f28:	0f 8f c5 00 00 00    	jg     80103ff3 <mpinit+0x157>
80103f2e:	85 c0                	test   %eax,%eax
80103f30:	74 0e                	je     80103f40 <mpinit+0xa4>
80103f32:	83 f8 01             	cmp    $0x1,%eax
80103f35:	0f 84 b2 00 00 00    	je     80103fed <mpinit+0x151>
80103f3b:	e9 b3 00 00 00       	jmp    80103ff3 <mpinit+0x157>
    case MPPROC:
      proc = (struct mpproc*)p;
80103f40:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103f43:	89 45 e4             	mov    %eax,-0x1c(%ebp)
      if(ncpu != proc->apicid){
80103f46:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80103f49:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80103f4d:	0f b6 d0             	movzbl %al,%edx
80103f50:	a1 60 39 11 80       	mov    0x80113960,%eax
80103f55:	39 c2                	cmp    %eax,%edx
80103f57:	74 2b                	je     80103f84 <mpinit+0xe8>
        cprintf("mpinit: ncpu=%d apicid=%d\n", ncpu, proc->apicid);
80103f59:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80103f5c:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80103f60:	0f b6 d0             	movzbl %al,%edx
80103f63:	a1 60 39 11 80       	mov    0x80113960,%eax
80103f68:	83 ec 04             	sub    $0x4,%esp
80103f6b:	52                   	push   %edx
80103f6c:	50                   	push   %eax
80103f6d:	68 4e 8d 10 80       	push   $0x80108d4e
80103f72:	e8 67 c4 ff ff       	call   801003de <cprintf>
80103f77:	83 c4 10             	add    $0x10,%esp
        ismp = 0;
80103f7a:	c7 05 64 33 11 80 00 	movl   $0x0,0x80113364
80103f81:	00 00 00 
      }
      if(proc->flags & MPBOOT)
80103f84:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80103f87:	0f b6 40 03          	movzbl 0x3(%eax),%eax
80103f8b:	0f b6 c0             	movzbl %al,%eax
80103f8e:	83 e0 02             	and    $0x2,%eax
80103f91:	85 c0                	test   %eax,%eax
80103f93:	74 15                	je     80103faa <mpinit+0x10e>
        bcpu = &cpus[ncpu];
80103f95:	a1 60 39 11 80       	mov    0x80113960,%eax
80103f9a:	69 c0 bc 00 00 00    	imul   $0xbc,%eax,%eax
80103fa0:	05 80 33 11 80       	add    $0x80113380,%eax
80103fa5:	a3 68 c6 10 80       	mov    %eax,0x8010c668
      cpus[ncpu].id = ncpu;
80103faa:	8b 15 60 39 11 80    	mov    0x80113960,%edx
80103fb0:	a1 60 39 11 80       	mov    0x80113960,%eax
80103fb5:	69 c0 bc 00 00 00    	imul   $0xbc,%eax,%eax
80103fbb:	05 80 33 11 80       	add    $0x80113380,%eax
80103fc0:	88 10                	mov    %dl,(%eax)
      ncpu++;
80103fc2:	a1 60 39 11 80       	mov    0x80113960,%eax
80103fc7:	83 c0 01             	add    $0x1,%eax
80103fca:	a3 60 39 11 80       	mov    %eax,0x80113960
      p += sizeof(struct mpproc);
80103fcf:	83 45 f4 14          	addl   $0x14,-0xc(%ebp)
      continue;
80103fd3:	eb 42                	jmp    80104017 <mpinit+0x17b>
    case MPIOAPIC:
      ioapic = (struct mpioapic*)p;
80103fd5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103fd8:	89 45 e8             	mov    %eax,-0x18(%ebp)
      ioapicid = ioapic->apicno;
80103fdb:	8b 45 e8             	mov    -0x18(%ebp),%eax
80103fde:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80103fe2:	a2 60 33 11 80       	mov    %al,0x80113360
      p += sizeof(struct mpioapic);
80103fe7:	83 45 f4 08          	addl   $0x8,-0xc(%ebp)
      continue;
80103feb:	eb 2a                	jmp    80104017 <mpinit+0x17b>
    case MPBUS:
    case MPIOINTR:
    case MPLINTR:
      p += 8;
80103fed:	83 45 f4 08          	addl   $0x8,-0xc(%ebp)
      continue;
80103ff1:	eb 24                	jmp    80104017 <mpinit+0x17b>
    default:
      cprintf("mpinit: unknown config type %x\n", *p);
80103ff3:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103ff6:	0f b6 00             	movzbl (%eax),%eax
80103ff9:	0f b6 c0             	movzbl %al,%eax
80103ffc:	83 ec 08             	sub    $0x8,%esp
80103fff:	50                   	push   %eax
80104000:	68 6c 8d 10 80       	push   $0x80108d6c
80104005:	e8 d4 c3 ff ff       	call   801003de <cprintf>
8010400a:	83 c4 10             	add    $0x10,%esp
      ismp = 0;
8010400d:	c7 05 64 33 11 80 00 	movl   $0x0,0x80113364
80104014:	00 00 00 
  for(p=(uchar*)(conf+1), e=(uchar*)conf+conf->length; p<e; ){
80104017:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010401a:	3b 45 ec             	cmp    -0x14(%ebp),%eax
8010401d:	0f 82 de fe ff ff    	jb     80103f01 <mpinit+0x65>
    }
  }
  if(!ismp){
80104023:	a1 64 33 11 80       	mov    0x80113364,%eax
80104028:	85 c0                	test   %eax,%eax
8010402a:	75 1d                	jne    80104049 <mpinit+0x1ad>
    // Didn't like what we found; fall back to no MP.
    ncpu = 1;
8010402c:	c7 05 60 39 11 80 01 	movl   $0x1,0x80113960
80104033:	00 00 00 
    lapic = 0;
80104036:	c7 05 7c 32 11 80 00 	movl   $0x0,0x8011327c
8010403d:	00 00 00 
    ioapicid = 0;
80104040:	c6 05 60 33 11 80 00 	movb   $0x0,0x80113360
    return;
80104047:	eb 3e                	jmp    80104087 <mpinit+0x1eb>
  }

  if(mp->imcrp){
80104049:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010404c:	0f b6 40 0c          	movzbl 0xc(%eax),%eax
80104050:	84 c0                	test   %al,%al
80104052:	74 33                	je     80104087 <mpinit+0x1eb>
    // Bochs doesn't support IMCR, so this doesn't run on Bochs.
    // But it would on real hardware.
    outb(0x22, 0x70);   // Select IMCR
80104054:	83 ec 08             	sub    $0x8,%esp
80104057:	6a 70                	push   $0x70
80104059:	6a 22                	push   $0x22
8010405b:	e8 e4 fb ff ff       	call   80103c44 <outb>
80104060:	83 c4 10             	add    $0x10,%esp
    outb(0x23, inb(0x23) | 1);  // Mask external interrupts.
80104063:	83 ec 0c             	sub    $0xc,%esp
80104066:	6a 23                	push   $0x23
80104068:	e8 ba fb ff ff       	call   80103c27 <inb>
8010406d:	83 c4 10             	add    $0x10,%esp
80104070:	83 c8 01             	or     $0x1,%eax
80104073:	0f b6 c0             	movzbl %al,%eax
80104076:	83 ec 08             	sub    $0x8,%esp
80104079:	50                   	push   %eax
8010407a:	6a 23                	push   $0x23
8010407c:	e8 c3 fb ff ff       	call   80103c44 <outb>
80104081:	83 c4 10             	add    $0x10,%esp
80104084:	eb 01                	jmp    80104087 <mpinit+0x1eb>
    return;
80104086:	90                   	nop
  }
}
80104087:	c9                   	leave  
80104088:	c3                   	ret    

80104089 <outb>:
{
80104089:	55                   	push   %ebp
8010408a:	89 e5                	mov    %esp,%ebp
8010408c:	83 ec 08             	sub    $0x8,%esp
8010408f:	8b 45 08             	mov    0x8(%ebp),%eax
80104092:	8b 55 0c             	mov    0xc(%ebp),%edx
80104095:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
80104099:	89 d0                	mov    %edx,%eax
8010409b:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
8010409e:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
801040a2:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
801040a6:	ee                   	out    %al,(%dx)
}
801040a7:	90                   	nop
801040a8:	c9                   	leave  
801040a9:	c3                   	ret    

801040aa <picsetmask>:
// Initial IRQ mask has interrupt 2 enabled (for slave 8259A).
static ushort irqmask = 0xFFFF & ~(1<<IRQ_SLAVE);

static void
picsetmask(ushort mask)
{
801040aa:	f3 0f 1e fb          	endbr32 
801040ae:	55                   	push   %ebp
801040af:	89 e5                	mov    %esp,%ebp
801040b1:	83 ec 04             	sub    $0x4,%esp
801040b4:	8b 45 08             	mov    0x8(%ebp),%eax
801040b7:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  irqmask = mask;
801040bb:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
801040bf:	66 a3 00 c0 10 80    	mov    %ax,0x8010c000
  outb(IO_PIC1+1, mask);
801040c5:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
801040c9:	0f b6 c0             	movzbl %al,%eax
801040cc:	50                   	push   %eax
801040cd:	6a 21                	push   $0x21
801040cf:	e8 b5 ff ff ff       	call   80104089 <outb>
801040d4:	83 c4 08             	add    $0x8,%esp
  outb(IO_PIC2+1, mask >> 8);
801040d7:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
801040db:	66 c1 e8 08          	shr    $0x8,%ax
801040df:	0f b6 c0             	movzbl %al,%eax
801040e2:	50                   	push   %eax
801040e3:	68 a1 00 00 00       	push   $0xa1
801040e8:	e8 9c ff ff ff       	call   80104089 <outb>
801040ed:	83 c4 08             	add    $0x8,%esp
}
801040f0:	90                   	nop
801040f1:	c9                   	leave  
801040f2:	c3                   	ret    

801040f3 <picenable>:

void
picenable(int irq)
{
801040f3:	f3 0f 1e fb          	endbr32 
801040f7:	55                   	push   %ebp
801040f8:	89 e5                	mov    %esp,%ebp
  picsetmask(irqmask & ~(1<<irq));
801040fa:	8b 45 08             	mov    0x8(%ebp),%eax
801040fd:	ba 01 00 00 00       	mov    $0x1,%edx
80104102:	89 c1                	mov    %eax,%ecx
80104104:	d3 e2                	shl    %cl,%edx
80104106:	89 d0                	mov    %edx,%eax
80104108:	f7 d0                	not    %eax
8010410a:	89 c2                	mov    %eax,%edx
8010410c:	0f b7 05 00 c0 10 80 	movzwl 0x8010c000,%eax
80104113:	21 d0                	and    %edx,%eax
80104115:	0f b7 c0             	movzwl %ax,%eax
80104118:	50                   	push   %eax
80104119:	e8 8c ff ff ff       	call   801040aa <picsetmask>
8010411e:	83 c4 04             	add    $0x4,%esp
}
80104121:	90                   	nop
80104122:	c9                   	leave  
80104123:	c3                   	ret    

80104124 <picinit>:

// Initialize the 8259A interrupt controllers.
void
picinit(void)
{
80104124:	f3 0f 1e fb          	endbr32 
80104128:	55                   	push   %ebp
80104129:	89 e5                	mov    %esp,%ebp
  // mask all interrupts
  outb(IO_PIC1+1, 0xFF);
8010412b:	68 ff 00 00 00       	push   $0xff
80104130:	6a 21                	push   $0x21
80104132:	e8 52 ff ff ff       	call   80104089 <outb>
80104137:	83 c4 08             	add    $0x8,%esp
  outb(IO_PIC2+1, 0xFF);
8010413a:	68 ff 00 00 00       	push   $0xff
8010413f:	68 a1 00 00 00       	push   $0xa1
80104144:	e8 40 ff ff ff       	call   80104089 <outb>
80104149:	83 c4 08             	add    $0x8,%esp

  // ICW1:  0001g0hi
  //    g:  0 = edge triggering, 1 = level triggering
  //    h:  0 = cascaded PICs, 1 = master only
  //    i:  0 = no ICW4, 1 = ICW4 required
  outb(IO_PIC1, 0x11);
8010414c:	6a 11                	push   $0x11
8010414e:	6a 20                	push   $0x20
80104150:	e8 34 ff ff ff       	call   80104089 <outb>
80104155:	83 c4 08             	add    $0x8,%esp

  // ICW2:  Vector offset
  outb(IO_PIC1+1, T_IRQ0);
80104158:	6a 20                	push   $0x20
8010415a:	6a 21                	push   $0x21
8010415c:	e8 28 ff ff ff       	call   80104089 <outb>
80104161:	83 c4 08             	add    $0x8,%esp

  // ICW3:  (master PIC) bit mask of IR lines connected to slaves
  //        (slave PIC) 3-bit # of slave's connection to master
  outb(IO_PIC1+1, 1<<IRQ_SLAVE);
80104164:	6a 04                	push   $0x4
80104166:	6a 21                	push   $0x21
80104168:	e8 1c ff ff ff       	call   80104089 <outb>
8010416d:	83 c4 08             	add    $0x8,%esp
  //    m:  0 = slave PIC, 1 = master PIC
  //      (ignored when b is 0, as the master/slave role
  //      can be hardwired).
  //    a:  1 = Automatic EOI mode
  //    p:  0 = MCS-80/85 mode, 1 = intel x86 mode
  outb(IO_PIC1+1, 0x3);
80104170:	6a 03                	push   $0x3
80104172:	6a 21                	push   $0x21
80104174:	e8 10 ff ff ff       	call   80104089 <outb>
80104179:	83 c4 08             	add    $0x8,%esp

  // Set up slave (8259A-2)
  outb(IO_PIC2, 0x11);                  // ICW1
8010417c:	6a 11                	push   $0x11
8010417e:	68 a0 00 00 00       	push   $0xa0
80104183:	e8 01 ff ff ff       	call   80104089 <outb>
80104188:	83 c4 08             	add    $0x8,%esp
  outb(IO_PIC2+1, T_IRQ0 + 8);      // ICW2
8010418b:	6a 28                	push   $0x28
8010418d:	68 a1 00 00 00       	push   $0xa1
80104192:	e8 f2 fe ff ff       	call   80104089 <outb>
80104197:	83 c4 08             	add    $0x8,%esp
  outb(IO_PIC2+1, IRQ_SLAVE);           // ICW3
8010419a:	6a 02                	push   $0x2
8010419c:	68 a1 00 00 00       	push   $0xa1
801041a1:	e8 e3 fe ff ff       	call   80104089 <outb>
801041a6:	83 c4 08             	add    $0x8,%esp
  // NB Automatic EOI mode doesn't tend to work on the slave.
  // Linux source code says it's "to be investigated".
  outb(IO_PIC2+1, 0x3);                 // ICW4
801041a9:	6a 03                	push   $0x3
801041ab:	68 a1 00 00 00       	push   $0xa1
801041b0:	e8 d4 fe ff ff       	call   80104089 <outb>
801041b5:	83 c4 08             	add    $0x8,%esp

  // OCW3:  0ef01prs
  //   ef:  0x = NOP, 10 = clear specific mask, 11 = set specific mask
  //    p:  0 = no polling, 1 = polling mode
  //   rs:  0x = NOP, 10 = read IRR, 11 = read ISR
  outb(IO_PIC1, 0x68);             // clear specific mask
801041b8:	6a 68                	push   $0x68
801041ba:	6a 20                	push   $0x20
801041bc:	e8 c8 fe ff ff       	call   80104089 <outb>
801041c1:	83 c4 08             	add    $0x8,%esp
  outb(IO_PIC1, 0x0a);             // read IRR by default
801041c4:	6a 0a                	push   $0xa
801041c6:	6a 20                	push   $0x20
801041c8:	e8 bc fe ff ff       	call   80104089 <outb>
801041cd:	83 c4 08             	add    $0x8,%esp

  outb(IO_PIC2, 0x68);             // OCW3
801041d0:	6a 68                	push   $0x68
801041d2:	68 a0 00 00 00       	push   $0xa0
801041d7:	e8 ad fe ff ff       	call   80104089 <outb>
801041dc:	83 c4 08             	add    $0x8,%esp
  outb(IO_PIC2, 0x0a);             // OCW3
801041df:	6a 0a                	push   $0xa
801041e1:	68 a0 00 00 00       	push   $0xa0
801041e6:	e8 9e fe ff ff       	call   80104089 <outb>
801041eb:	83 c4 08             	add    $0x8,%esp

  if(irqmask != 0xFFFF)
801041ee:	0f b7 05 00 c0 10 80 	movzwl 0x8010c000,%eax
801041f5:	66 83 f8 ff          	cmp    $0xffff,%ax
801041f9:	74 13                	je     8010420e <picinit+0xea>
    picsetmask(irqmask);
801041fb:	0f b7 05 00 c0 10 80 	movzwl 0x8010c000,%eax
80104202:	0f b7 c0             	movzwl %ax,%eax
80104205:	50                   	push   %eax
80104206:	e8 9f fe ff ff       	call   801040aa <picsetmask>
8010420b:	83 c4 04             	add    $0x4,%esp
}
8010420e:	90                   	nop
8010420f:	c9                   	leave  
80104210:	c3                   	ret    

80104211 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
80104211:	f3 0f 1e fb          	endbr32 
80104215:	55                   	push   %ebp
80104216:	89 e5                	mov    %esp,%ebp
80104218:	83 ec 18             	sub    $0x18,%esp
  struct pipe *p;

  p = 0;
8010421b:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  *f0 = *f1 = 0;
80104222:	8b 45 0c             	mov    0xc(%ebp),%eax
80104225:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
8010422b:	8b 45 0c             	mov    0xc(%ebp),%eax
8010422e:	8b 10                	mov    (%eax),%edx
80104230:	8b 45 08             	mov    0x8(%ebp),%eax
80104233:	89 10                	mov    %edx,(%eax)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
80104235:	e8 c4 cd ff ff       	call   80100ffe <filealloc>
8010423a:	8b 55 08             	mov    0x8(%ebp),%edx
8010423d:	89 02                	mov    %eax,(%edx)
8010423f:	8b 45 08             	mov    0x8(%ebp),%eax
80104242:	8b 00                	mov    (%eax),%eax
80104244:	85 c0                	test   %eax,%eax
80104246:	0f 84 c8 00 00 00    	je     80104314 <pipealloc+0x103>
8010424c:	e8 ad cd ff ff       	call   80100ffe <filealloc>
80104251:	8b 55 0c             	mov    0xc(%ebp),%edx
80104254:	89 02                	mov    %eax,(%edx)
80104256:	8b 45 0c             	mov    0xc(%ebp),%eax
80104259:	8b 00                	mov    (%eax),%eax
8010425b:	85 c0                	test   %eax,%eax
8010425d:	0f 84 b1 00 00 00    	je     80104314 <pipealloc+0x103>
    goto bad;
  if((p = (struct pipe*)kalloc()) == 0)
80104263:	e8 1c eb ff ff       	call   80102d84 <kalloc>
80104268:	89 45 f4             	mov    %eax,-0xc(%ebp)
8010426b:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010426f:	0f 84 a2 00 00 00    	je     80104317 <pipealloc+0x106>
    goto bad;
  p->readopen = 1;
80104275:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104278:	c7 80 3c 02 00 00 01 	movl   $0x1,0x23c(%eax)
8010427f:	00 00 00 
  p->writeopen = 1;
80104282:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104285:	c7 80 40 02 00 00 01 	movl   $0x1,0x240(%eax)
8010428c:	00 00 00 
  p->nwrite = 0;
8010428f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104292:	c7 80 38 02 00 00 00 	movl   $0x0,0x238(%eax)
80104299:	00 00 00 
  p->nread = 0;
8010429c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010429f:	c7 80 34 02 00 00 00 	movl   $0x0,0x234(%eax)
801042a6:	00 00 00 
  initlock(&p->lock, "pipe");
801042a9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801042ac:	83 ec 08             	sub    $0x8,%esp
801042af:	68 8c 8d 10 80       	push   $0x80108d8c
801042b4:	50                   	push   %eax
801042b5:	e8 c8 0f 00 00       	call   80105282 <initlock>
801042ba:	83 c4 10             	add    $0x10,%esp
  (*f0)->type = FD_PIPE;
801042bd:	8b 45 08             	mov    0x8(%ebp),%eax
801042c0:	8b 00                	mov    (%eax),%eax
801042c2:	c7 00 01 00 00 00    	movl   $0x1,(%eax)
  (*f0)->readable = 1;
801042c8:	8b 45 08             	mov    0x8(%ebp),%eax
801042cb:	8b 00                	mov    (%eax),%eax
801042cd:	c6 40 08 01          	movb   $0x1,0x8(%eax)
  (*f0)->writable = 0;
801042d1:	8b 45 08             	mov    0x8(%ebp),%eax
801042d4:	8b 00                	mov    (%eax),%eax
801042d6:	c6 40 09 00          	movb   $0x0,0x9(%eax)
  (*f0)->pipe = p;
801042da:	8b 45 08             	mov    0x8(%ebp),%eax
801042dd:	8b 00                	mov    (%eax),%eax
801042df:	8b 55 f4             	mov    -0xc(%ebp),%edx
801042e2:	89 50 0c             	mov    %edx,0xc(%eax)
  (*f1)->type = FD_PIPE;
801042e5:	8b 45 0c             	mov    0xc(%ebp),%eax
801042e8:	8b 00                	mov    (%eax),%eax
801042ea:	c7 00 01 00 00 00    	movl   $0x1,(%eax)
  (*f1)->readable = 0;
801042f0:	8b 45 0c             	mov    0xc(%ebp),%eax
801042f3:	8b 00                	mov    (%eax),%eax
801042f5:	c6 40 08 00          	movb   $0x0,0x8(%eax)
  (*f1)->writable = 1;
801042f9:	8b 45 0c             	mov    0xc(%ebp),%eax
801042fc:	8b 00                	mov    (%eax),%eax
801042fe:	c6 40 09 01          	movb   $0x1,0x9(%eax)
  (*f1)->pipe = p;
80104302:	8b 45 0c             	mov    0xc(%ebp),%eax
80104305:	8b 00                	mov    (%eax),%eax
80104307:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010430a:	89 50 0c             	mov    %edx,0xc(%eax)
  return 0;
8010430d:	b8 00 00 00 00       	mov    $0x0,%eax
80104312:	eb 51                	jmp    80104365 <pipealloc+0x154>
    goto bad;
80104314:	90                   	nop
80104315:	eb 01                	jmp    80104318 <pipealloc+0x107>
    goto bad;
80104317:	90                   	nop

//PAGEBREAK: 20
 bad:
  if(p)
80104318:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010431c:	74 0e                	je     8010432c <pipealloc+0x11b>
    kfree((char*)p);
8010431e:	83 ec 0c             	sub    $0xc,%esp
80104321:	ff 75 f4             	pushl  -0xc(%ebp)
80104324:	e8 ad e9 ff ff       	call   80102cd6 <kfree>
80104329:	83 c4 10             	add    $0x10,%esp
  if(*f0)
8010432c:	8b 45 08             	mov    0x8(%ebp),%eax
8010432f:	8b 00                	mov    (%eax),%eax
80104331:	85 c0                	test   %eax,%eax
80104333:	74 11                	je     80104346 <pipealloc+0x135>
    fileclose(*f0);
80104335:	8b 45 08             	mov    0x8(%ebp),%eax
80104338:	8b 00                	mov    (%eax),%eax
8010433a:	83 ec 0c             	sub    $0xc,%esp
8010433d:	50                   	push   %eax
8010433e:	e8 81 cd ff ff       	call   801010c4 <fileclose>
80104343:	83 c4 10             	add    $0x10,%esp
  if(*f1)
80104346:	8b 45 0c             	mov    0xc(%ebp),%eax
80104349:	8b 00                	mov    (%eax),%eax
8010434b:	85 c0                	test   %eax,%eax
8010434d:	74 11                	je     80104360 <pipealloc+0x14f>
    fileclose(*f1);
8010434f:	8b 45 0c             	mov    0xc(%ebp),%eax
80104352:	8b 00                	mov    (%eax),%eax
80104354:	83 ec 0c             	sub    $0xc,%esp
80104357:	50                   	push   %eax
80104358:	e8 67 cd ff ff       	call   801010c4 <fileclose>
8010435d:	83 c4 10             	add    $0x10,%esp
  return -1;
80104360:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80104365:	c9                   	leave  
80104366:	c3                   	ret    

80104367 <pipeclose>:

void
pipeclose(struct pipe *p, int writable)
{
80104367:	f3 0f 1e fb          	endbr32 
8010436b:	55                   	push   %ebp
8010436c:	89 e5                	mov    %esp,%ebp
8010436e:	83 ec 08             	sub    $0x8,%esp
  acquire(&p->lock);
80104371:	8b 45 08             	mov    0x8(%ebp),%eax
80104374:	83 ec 0c             	sub    $0xc,%esp
80104377:	50                   	push   %eax
80104378:	e8 2b 0f 00 00       	call   801052a8 <acquire>
8010437d:	83 c4 10             	add    $0x10,%esp
  if(writable){
80104380:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
80104384:	74 23                	je     801043a9 <pipeclose+0x42>
    p->writeopen = 0;
80104386:	8b 45 08             	mov    0x8(%ebp),%eax
80104389:	c7 80 40 02 00 00 00 	movl   $0x0,0x240(%eax)
80104390:	00 00 00 
    wakeup(&p->nread);
80104393:	8b 45 08             	mov    0x8(%ebp),%eax
80104396:	05 34 02 00 00       	add    $0x234,%eax
8010439b:	83 ec 0c             	sub    $0xc,%esp
8010439e:	50                   	push   %eax
8010439f:	e8 e5 0c 00 00       	call   80105089 <wakeup>
801043a4:	83 c4 10             	add    $0x10,%esp
801043a7:	eb 21                	jmp    801043ca <pipeclose+0x63>
  } else {
    p->readopen = 0;
801043a9:	8b 45 08             	mov    0x8(%ebp),%eax
801043ac:	c7 80 3c 02 00 00 00 	movl   $0x0,0x23c(%eax)
801043b3:	00 00 00 
    wakeup(&p->nwrite);
801043b6:	8b 45 08             	mov    0x8(%ebp),%eax
801043b9:	05 38 02 00 00       	add    $0x238,%eax
801043be:	83 ec 0c             	sub    $0xc,%esp
801043c1:	50                   	push   %eax
801043c2:	e8 c2 0c 00 00       	call   80105089 <wakeup>
801043c7:	83 c4 10             	add    $0x10,%esp
  }
  if(p->readopen == 0 && p->writeopen == 0){
801043ca:	8b 45 08             	mov    0x8(%ebp),%eax
801043cd:	8b 80 3c 02 00 00    	mov    0x23c(%eax),%eax
801043d3:	85 c0                	test   %eax,%eax
801043d5:	75 2c                	jne    80104403 <pipeclose+0x9c>
801043d7:	8b 45 08             	mov    0x8(%ebp),%eax
801043da:	8b 80 40 02 00 00    	mov    0x240(%eax),%eax
801043e0:	85 c0                	test   %eax,%eax
801043e2:	75 1f                	jne    80104403 <pipeclose+0x9c>
    release(&p->lock);
801043e4:	8b 45 08             	mov    0x8(%ebp),%eax
801043e7:	83 ec 0c             	sub    $0xc,%esp
801043ea:	50                   	push   %eax
801043eb:	e8 23 0f 00 00       	call   80105313 <release>
801043f0:	83 c4 10             	add    $0x10,%esp
    kfree((char*)p);
801043f3:	83 ec 0c             	sub    $0xc,%esp
801043f6:	ff 75 08             	pushl  0x8(%ebp)
801043f9:	e8 d8 e8 ff ff       	call   80102cd6 <kfree>
801043fe:	83 c4 10             	add    $0x10,%esp
80104401:	eb 10                	jmp    80104413 <pipeclose+0xac>
  } else
    release(&p->lock);
80104403:	8b 45 08             	mov    0x8(%ebp),%eax
80104406:	83 ec 0c             	sub    $0xc,%esp
80104409:	50                   	push   %eax
8010440a:	e8 04 0f 00 00       	call   80105313 <release>
8010440f:	83 c4 10             	add    $0x10,%esp
}
80104412:	90                   	nop
80104413:	90                   	nop
80104414:	c9                   	leave  
80104415:	c3                   	ret    

80104416 <pipewrite>:

//PAGEBREAK: 40
int
pipewrite(struct pipe *p, char *addr, int n)
{
80104416:	f3 0f 1e fb          	endbr32 
8010441a:	55                   	push   %ebp
8010441b:	89 e5                	mov    %esp,%ebp
8010441d:	53                   	push   %ebx
8010441e:	83 ec 14             	sub    $0x14,%esp
  int i;

  acquire(&p->lock);
80104421:	8b 45 08             	mov    0x8(%ebp),%eax
80104424:	83 ec 0c             	sub    $0xc,%esp
80104427:	50                   	push   %eax
80104428:	e8 7b 0e 00 00       	call   801052a8 <acquire>
8010442d:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < n; i++){
80104430:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80104437:	e9 ae 00 00 00       	jmp    801044ea <pipewrite+0xd4>
    while(p->nwrite == p->nread + PIPESIZE){  //DOC: pipewrite-full
      if(p->readopen == 0 || proc->killed){
8010443c:	8b 45 08             	mov    0x8(%ebp),%eax
8010443f:	8b 80 3c 02 00 00    	mov    0x23c(%eax),%eax
80104445:	85 c0                	test   %eax,%eax
80104447:	74 0d                	je     80104456 <pipewrite+0x40>
80104449:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
8010444f:	8b 40 24             	mov    0x24(%eax),%eax
80104452:	85 c0                	test   %eax,%eax
80104454:	74 19                	je     8010446f <pipewrite+0x59>
        release(&p->lock);
80104456:	8b 45 08             	mov    0x8(%ebp),%eax
80104459:	83 ec 0c             	sub    $0xc,%esp
8010445c:	50                   	push   %eax
8010445d:	e8 b1 0e 00 00       	call   80105313 <release>
80104462:	83 c4 10             	add    $0x10,%esp
        return -1;
80104465:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010446a:	e9 a9 00 00 00       	jmp    80104518 <pipewrite+0x102>
      }
      wakeup(&p->nread);
8010446f:	8b 45 08             	mov    0x8(%ebp),%eax
80104472:	05 34 02 00 00       	add    $0x234,%eax
80104477:	83 ec 0c             	sub    $0xc,%esp
8010447a:	50                   	push   %eax
8010447b:	e8 09 0c 00 00       	call   80105089 <wakeup>
80104480:	83 c4 10             	add    $0x10,%esp
      sleep(&p->nwrite, &p->lock);  //DOC: pipewrite-sleep
80104483:	8b 45 08             	mov    0x8(%ebp),%eax
80104486:	8b 55 08             	mov    0x8(%ebp),%edx
80104489:	81 c2 38 02 00 00    	add    $0x238,%edx
8010448f:	83 ec 08             	sub    $0x8,%esp
80104492:	50                   	push   %eax
80104493:	52                   	push   %edx
80104494:	e8 fc 0a 00 00       	call   80104f95 <sleep>
80104499:	83 c4 10             	add    $0x10,%esp
    while(p->nwrite == p->nread + PIPESIZE){  //DOC: pipewrite-full
8010449c:	8b 45 08             	mov    0x8(%ebp),%eax
8010449f:	8b 90 38 02 00 00    	mov    0x238(%eax),%edx
801044a5:	8b 45 08             	mov    0x8(%ebp),%eax
801044a8:	8b 80 34 02 00 00    	mov    0x234(%eax),%eax
801044ae:	05 00 02 00 00       	add    $0x200,%eax
801044b3:	39 c2                	cmp    %eax,%edx
801044b5:	74 85                	je     8010443c <pipewrite+0x26>
    }
    p->data[p->nwrite++ % PIPESIZE] = addr[i];
801044b7:	8b 55 f4             	mov    -0xc(%ebp),%edx
801044ba:	8b 45 0c             	mov    0xc(%ebp),%eax
801044bd:	8d 1c 02             	lea    (%edx,%eax,1),%ebx
801044c0:	8b 45 08             	mov    0x8(%ebp),%eax
801044c3:	8b 80 38 02 00 00    	mov    0x238(%eax),%eax
801044c9:	8d 48 01             	lea    0x1(%eax),%ecx
801044cc:	8b 55 08             	mov    0x8(%ebp),%edx
801044cf:	89 8a 38 02 00 00    	mov    %ecx,0x238(%edx)
801044d5:	25 ff 01 00 00       	and    $0x1ff,%eax
801044da:	89 c1                	mov    %eax,%ecx
801044dc:	0f b6 13             	movzbl (%ebx),%edx
801044df:	8b 45 08             	mov    0x8(%ebp),%eax
801044e2:	88 54 08 34          	mov    %dl,0x34(%eax,%ecx,1)
  for(i = 0; i < n; i++){
801044e6:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801044ea:	8b 45 f4             	mov    -0xc(%ebp),%eax
801044ed:	3b 45 10             	cmp    0x10(%ebp),%eax
801044f0:	7c aa                	jl     8010449c <pipewrite+0x86>
  }
  wakeup(&p->nread);  //DOC: pipewrite-wakeup1
801044f2:	8b 45 08             	mov    0x8(%ebp),%eax
801044f5:	05 34 02 00 00       	add    $0x234,%eax
801044fa:	83 ec 0c             	sub    $0xc,%esp
801044fd:	50                   	push   %eax
801044fe:	e8 86 0b 00 00       	call   80105089 <wakeup>
80104503:	83 c4 10             	add    $0x10,%esp
  release(&p->lock);
80104506:	8b 45 08             	mov    0x8(%ebp),%eax
80104509:	83 ec 0c             	sub    $0xc,%esp
8010450c:	50                   	push   %eax
8010450d:	e8 01 0e 00 00       	call   80105313 <release>
80104512:	83 c4 10             	add    $0x10,%esp
  return n;
80104515:	8b 45 10             	mov    0x10(%ebp),%eax
}
80104518:	8b 5d fc             	mov    -0x4(%ebp),%ebx
8010451b:	c9                   	leave  
8010451c:	c3                   	ret    

8010451d <piperead>:

int
piperead(struct pipe *p, char *addr, int n)
{
8010451d:	f3 0f 1e fb          	endbr32 
80104521:	55                   	push   %ebp
80104522:	89 e5                	mov    %esp,%ebp
80104524:	83 ec 18             	sub    $0x18,%esp
  int i;

  acquire(&p->lock);
80104527:	8b 45 08             	mov    0x8(%ebp),%eax
8010452a:	83 ec 0c             	sub    $0xc,%esp
8010452d:	50                   	push   %eax
8010452e:	e8 75 0d 00 00       	call   801052a8 <acquire>
80104533:	83 c4 10             	add    $0x10,%esp
  while(p->nread == p->nwrite && p->writeopen){  //DOC: pipe-empty
80104536:	eb 3f                	jmp    80104577 <piperead+0x5a>
    if(proc->killed){
80104538:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
8010453e:	8b 40 24             	mov    0x24(%eax),%eax
80104541:	85 c0                	test   %eax,%eax
80104543:	74 19                	je     8010455e <piperead+0x41>
      release(&p->lock);
80104545:	8b 45 08             	mov    0x8(%ebp),%eax
80104548:	83 ec 0c             	sub    $0xc,%esp
8010454b:	50                   	push   %eax
8010454c:	e8 c2 0d 00 00       	call   80105313 <release>
80104551:	83 c4 10             	add    $0x10,%esp
      return -1;
80104554:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80104559:	e9 be 00 00 00       	jmp    8010461c <piperead+0xff>
    }
    sleep(&p->nread, &p->lock); //DOC: piperead-sleep
8010455e:	8b 45 08             	mov    0x8(%ebp),%eax
80104561:	8b 55 08             	mov    0x8(%ebp),%edx
80104564:	81 c2 34 02 00 00    	add    $0x234,%edx
8010456a:	83 ec 08             	sub    $0x8,%esp
8010456d:	50                   	push   %eax
8010456e:	52                   	push   %edx
8010456f:	e8 21 0a 00 00       	call   80104f95 <sleep>
80104574:	83 c4 10             	add    $0x10,%esp
  while(p->nread == p->nwrite && p->writeopen){  //DOC: pipe-empty
80104577:	8b 45 08             	mov    0x8(%ebp),%eax
8010457a:	8b 90 34 02 00 00    	mov    0x234(%eax),%edx
80104580:	8b 45 08             	mov    0x8(%ebp),%eax
80104583:	8b 80 38 02 00 00    	mov    0x238(%eax),%eax
80104589:	39 c2                	cmp    %eax,%edx
8010458b:	75 0d                	jne    8010459a <piperead+0x7d>
8010458d:	8b 45 08             	mov    0x8(%ebp),%eax
80104590:	8b 80 40 02 00 00    	mov    0x240(%eax),%eax
80104596:	85 c0                	test   %eax,%eax
80104598:	75 9e                	jne    80104538 <piperead+0x1b>
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
8010459a:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801045a1:	eb 48                	jmp    801045eb <piperead+0xce>
    if(p->nread == p->nwrite)
801045a3:	8b 45 08             	mov    0x8(%ebp),%eax
801045a6:	8b 90 34 02 00 00    	mov    0x234(%eax),%edx
801045ac:	8b 45 08             	mov    0x8(%ebp),%eax
801045af:	8b 80 38 02 00 00    	mov    0x238(%eax),%eax
801045b5:	39 c2                	cmp    %eax,%edx
801045b7:	74 3c                	je     801045f5 <piperead+0xd8>
      break;
    addr[i] = p->data[p->nread++ % PIPESIZE];
801045b9:	8b 45 08             	mov    0x8(%ebp),%eax
801045bc:	8b 80 34 02 00 00    	mov    0x234(%eax),%eax
801045c2:	8d 48 01             	lea    0x1(%eax),%ecx
801045c5:	8b 55 08             	mov    0x8(%ebp),%edx
801045c8:	89 8a 34 02 00 00    	mov    %ecx,0x234(%edx)
801045ce:	25 ff 01 00 00       	and    $0x1ff,%eax
801045d3:	89 c1                	mov    %eax,%ecx
801045d5:	8b 55 f4             	mov    -0xc(%ebp),%edx
801045d8:	8b 45 0c             	mov    0xc(%ebp),%eax
801045db:	01 c2                	add    %eax,%edx
801045dd:	8b 45 08             	mov    0x8(%ebp),%eax
801045e0:	0f b6 44 08 34       	movzbl 0x34(%eax,%ecx,1),%eax
801045e5:	88 02                	mov    %al,(%edx)
  for(i = 0; i < n; i++){  //DOC: piperead-copy
801045e7:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801045eb:	8b 45 f4             	mov    -0xc(%ebp),%eax
801045ee:	3b 45 10             	cmp    0x10(%ebp),%eax
801045f1:	7c b0                	jl     801045a3 <piperead+0x86>
801045f3:	eb 01                	jmp    801045f6 <piperead+0xd9>
      break;
801045f5:	90                   	nop
  }
  wakeup(&p->nwrite);  //DOC: piperead-wakeup
801045f6:	8b 45 08             	mov    0x8(%ebp),%eax
801045f9:	05 38 02 00 00       	add    $0x238,%eax
801045fe:	83 ec 0c             	sub    $0xc,%esp
80104601:	50                   	push   %eax
80104602:	e8 82 0a 00 00       	call   80105089 <wakeup>
80104607:	83 c4 10             	add    $0x10,%esp
  release(&p->lock);
8010460a:	8b 45 08             	mov    0x8(%ebp),%eax
8010460d:	83 ec 0c             	sub    $0xc,%esp
80104610:	50                   	push   %eax
80104611:	e8 fd 0c 00 00       	call   80105313 <release>
80104616:	83 c4 10             	add    $0x10,%esp
  return i;
80104619:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
8010461c:	c9                   	leave  
8010461d:	c3                   	ret    

8010461e <readeflags>:
{
8010461e:	55                   	push   %ebp
8010461f:	89 e5                	mov    %esp,%ebp
80104621:	83 ec 10             	sub    $0x10,%esp
  asm volatile("pushfl; popl %0" : "=r" (eflags));
80104624:	9c                   	pushf  
80104625:	58                   	pop    %eax
80104626:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return eflags;
80104629:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
8010462c:	c9                   	leave  
8010462d:	c3                   	ret    

8010462e <sti>:
{
8010462e:	55                   	push   %ebp
8010462f:	89 e5                	mov    %esp,%ebp
  asm volatile("sti");
80104631:	fb                   	sti    
}
80104632:	90                   	nop
80104633:	5d                   	pop    %ebp
80104634:	c3                   	ret    

80104635 <halt>:
 * by halting the instructions, putting CPU to sleep
 *
*/
static inline void
halt()
{
80104635:	55                   	push   %ebp
80104636:	89 e5                	mov    %esp,%ebp
    asm volatile("hlt" : : :"memory");
80104638:	f4                   	hlt    
}
80104639:	90                   	nop
8010463a:	5d                   	pop    %ebp
8010463b:	c3                   	ret    

8010463c <pinit>:

static void wakeup1(void *chan);

void
pinit(void)
{
8010463c:	f3 0f 1e fb          	endbr32 
80104640:	55                   	push   %ebp
80104641:	89 e5                	mov    %esp,%ebp
80104643:	83 ec 08             	sub    $0x8,%esp
  initlock(&ptable.lock, "ptable");
80104646:	83 ec 08             	sub    $0x8,%esp
80104649:	68 94 8d 10 80       	push   $0x80108d94
8010464e:	68 80 39 11 80       	push   $0x80113980
80104653:	e8 2a 0c 00 00       	call   80105282 <initlock>
80104658:	83 c4 10             	add    $0x10,%esp
}
8010465b:	90                   	nop
8010465c:	c9                   	leave  
8010465d:	c3                   	ret    

8010465e <allocproc>:
// If found, change state to EMBRYO and initialize
// state required to run in the kernel.
// Otherwise return 0.
static struct proc*
allocproc(void)
{
8010465e:	f3 0f 1e fb          	endbr32 
80104662:	55                   	push   %ebp
80104663:	89 e5                	mov    %esp,%ebp
80104665:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  char *sp;

  acquire(&ptable.lock);
80104668:	83 ec 0c             	sub    $0xc,%esp
8010466b:	68 80 39 11 80       	push   $0x80113980
80104670:	e8 33 0c 00 00       	call   801052a8 <acquire>
80104675:	83 c4 10             	add    $0x10,%esp
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
80104678:	c7 45 f4 b4 39 11 80 	movl   $0x801139b4,-0xc(%ebp)
8010467f:	eb 0e                	jmp    8010468f <allocproc+0x31>
    if(p->state == UNUSED)
80104681:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104684:	8b 40 0c             	mov    0xc(%eax),%eax
80104687:	85 c0                	test   %eax,%eax
80104689:	74 27                	je     801046b2 <allocproc+0x54>
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
8010468b:	83 45 f4 7c          	addl   $0x7c,-0xc(%ebp)
8010468f:	81 7d f4 b4 58 11 80 	cmpl   $0x801158b4,-0xc(%ebp)
80104696:	72 e9                	jb     80104681 <allocproc+0x23>
      goto found;
  release(&ptable.lock);
80104698:	83 ec 0c             	sub    $0xc,%esp
8010469b:	68 80 39 11 80       	push   $0x80113980
801046a0:	e8 6e 0c 00 00       	call   80105313 <release>
801046a5:	83 c4 10             	add    $0x10,%esp
  return 0;
801046a8:	b8 00 00 00 00       	mov    $0x0,%eax
801046ad:	e9 b6 00 00 00       	jmp    80104768 <allocproc+0x10a>
      goto found;
801046b2:	90                   	nop
801046b3:	f3 0f 1e fb          	endbr32 

found:
  p->state = EMBRYO;
801046b7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801046ba:	c7 40 0c 01 00 00 00 	movl   $0x1,0xc(%eax)
  p->pid = nextpid++;
801046c1:	a1 04 c0 10 80       	mov    0x8010c004,%eax
801046c6:	8d 50 01             	lea    0x1(%eax),%edx
801046c9:	89 15 04 c0 10 80    	mov    %edx,0x8010c004
801046cf:	8b 55 f4             	mov    -0xc(%ebp),%edx
801046d2:	89 42 10             	mov    %eax,0x10(%edx)
  release(&ptable.lock);
801046d5:	83 ec 0c             	sub    $0xc,%esp
801046d8:	68 80 39 11 80       	push   $0x80113980
801046dd:	e8 31 0c 00 00       	call   80105313 <release>
801046e2:	83 c4 10             	add    $0x10,%esp

  // Allocate kernel stack.
  if((p->kstack = kalloc()) == 0){
801046e5:	e8 9a e6 ff ff       	call   80102d84 <kalloc>
801046ea:	8b 55 f4             	mov    -0xc(%ebp),%edx
801046ed:	89 42 08             	mov    %eax,0x8(%edx)
801046f0:	8b 45 f4             	mov    -0xc(%ebp),%eax
801046f3:	8b 40 08             	mov    0x8(%eax),%eax
801046f6:	85 c0                	test   %eax,%eax
801046f8:	75 11                	jne    8010470b <allocproc+0xad>
    p->state = UNUSED;
801046fa:	8b 45 f4             	mov    -0xc(%ebp),%eax
801046fd:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
    return 0;
80104704:	b8 00 00 00 00       	mov    $0x0,%eax
80104709:	eb 5d                	jmp    80104768 <allocproc+0x10a>
  }
  sp = p->kstack + KSTACKSIZE;
8010470b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010470e:	8b 40 08             	mov    0x8(%eax),%eax
80104711:	05 00 10 00 00       	add    $0x1000,%eax
80104716:	89 45 f0             	mov    %eax,-0x10(%ebp)
  
  // Leave room for trap frame.
  sp -= sizeof *p->tf;
80104719:	83 6d f0 4c          	subl   $0x4c,-0x10(%ebp)
  p->tf = (struct trapframe*)sp;
8010471d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104720:	8b 55 f0             	mov    -0x10(%ebp),%edx
80104723:	89 50 18             	mov    %edx,0x18(%eax)
  
  // Set up new context to start executing at forkret,
  // which returns to trapret.
  sp -= 4;
80104726:	83 6d f0 04          	subl   $0x4,-0x10(%ebp)
  *(uint*)sp = (uint)trapret;
8010472a:	ba 4a 6a 10 80       	mov    $0x80106a4a,%edx
8010472f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104732:	89 10                	mov    %edx,(%eax)

  sp -= sizeof *p->context;
80104734:	83 6d f0 14          	subl   $0x14,-0x10(%ebp)
  p->context = (struct context*)sp;
80104738:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010473b:	8b 55 f0             	mov    -0x10(%ebp),%edx
8010473e:	89 50 1c             	mov    %edx,0x1c(%eax)
  memset(p->context, 0, sizeof *p->context);
80104741:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104744:	8b 40 1c             	mov    0x1c(%eax),%eax
80104747:	83 ec 04             	sub    $0x4,%esp
8010474a:	6a 14                	push   $0x14
8010474c:	6a 00                	push   $0x0
8010474e:	50                   	push   %eax
8010474f:	e8 d0 0d 00 00       	call   80105524 <memset>
80104754:	83 c4 10             	add    $0x10,%esp
  p->context->eip = (uint)forkret;
80104757:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010475a:	8b 40 1c             	mov    0x1c(%eax),%eax
8010475d:	ba 4b 4f 10 80       	mov    $0x80104f4b,%edx
80104762:	89 50 10             	mov    %edx,0x10(%eax)

  return p;
80104765:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80104768:	c9                   	leave  
80104769:	c3                   	ret    

8010476a <userinit>:

//PAGEBREAK: 32
// Set up first user process.
void
userinit(void)
{
8010476a:	f3 0f 1e fb          	endbr32 
8010476e:	55                   	push   %ebp
8010476f:	89 e5                	mov    %esp,%ebp
80104771:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  extern char _binary_initcode_start[], _binary_initcode_size[];
  
  p = allocproc();
80104774:	e8 e5 fe ff ff       	call   8010465e <allocproc>
80104779:	89 45 f4             	mov    %eax,-0xc(%ebp)
  initproc = p;
8010477c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010477f:	a3 70 c6 10 80       	mov    %eax,0x8010c670
  if((p->pgdir = setupkvm()) == 0)
80104784:	e8 7f 3a 00 00       	call   80108208 <setupkvm>
80104789:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010478c:	89 42 04             	mov    %eax,0x4(%edx)
8010478f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104792:	8b 40 04             	mov    0x4(%eax),%eax
80104795:	85 c0                	test   %eax,%eax
80104797:	75 0d                	jne    801047a6 <userinit+0x3c>
    panic("userinit: out of memory?");
80104799:	83 ec 0c             	sub    $0xc,%esp
8010479c:	68 9b 8d 10 80       	push   $0x80108d9b
801047a1:	e8 f1 bd ff ff       	call   80100597 <panic>
  inituvm(p->pgdir, _binary_initcode_start, (int)_binary_initcode_size);
801047a6:	ba 2c 00 00 00       	mov    $0x2c,%edx
801047ab:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047ae:	8b 40 04             	mov    0x4(%eax),%eax
801047b1:	83 ec 04             	sub    $0x4,%esp
801047b4:	52                   	push   %edx
801047b5:	68 00 c5 10 80       	push   $0x8010c500
801047ba:	50                   	push   %eax
801047bb:	e8 b3 3c 00 00       	call   80108473 <inituvm>
801047c0:	83 c4 10             	add    $0x10,%esp
  p->sz = PGSIZE;
801047c3:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047c6:	c7 00 00 10 00 00    	movl   $0x1000,(%eax)
  memset(p->tf, 0, sizeof(*p->tf));
801047cc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047cf:	8b 40 18             	mov    0x18(%eax),%eax
801047d2:	83 ec 04             	sub    $0x4,%esp
801047d5:	6a 4c                	push   $0x4c
801047d7:	6a 00                	push   $0x0
801047d9:	50                   	push   %eax
801047da:	e8 45 0d 00 00       	call   80105524 <memset>
801047df:	83 c4 10             	add    $0x10,%esp
  p->tf->cs = (SEG_UCODE << 3) | DPL_USER;
801047e2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047e5:	8b 40 18             	mov    0x18(%eax),%eax
801047e8:	66 c7 40 3c 23 00    	movw   $0x23,0x3c(%eax)
  p->tf->ds = (SEG_UDATA << 3) | DPL_USER;
801047ee:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047f1:	8b 40 18             	mov    0x18(%eax),%eax
801047f4:	66 c7 40 2c 2b 00    	movw   $0x2b,0x2c(%eax)
  p->tf->es = p->tf->ds;
801047fa:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047fd:	8b 50 18             	mov    0x18(%eax),%edx
80104800:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104803:	8b 40 18             	mov    0x18(%eax),%eax
80104806:	0f b7 52 2c          	movzwl 0x2c(%edx),%edx
8010480a:	66 89 50 28          	mov    %dx,0x28(%eax)
  p->tf->ss = p->tf->ds;
8010480e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104811:	8b 50 18             	mov    0x18(%eax),%edx
80104814:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104817:	8b 40 18             	mov    0x18(%eax),%eax
8010481a:	0f b7 52 2c          	movzwl 0x2c(%edx),%edx
8010481e:	66 89 50 48          	mov    %dx,0x48(%eax)
  p->tf->eflags = FL_IF;
80104822:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104825:	8b 40 18             	mov    0x18(%eax),%eax
80104828:	c7 40 40 00 02 00 00 	movl   $0x200,0x40(%eax)
  p->tf->esp = PGSIZE;
8010482f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104832:	8b 40 18             	mov    0x18(%eax),%eax
80104835:	c7 40 44 00 10 00 00 	movl   $0x1000,0x44(%eax)
  p->tf->eip = 0;  // beginning of initcode.S
8010483c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010483f:	8b 40 18             	mov    0x18(%eax),%eax
80104842:	c7 40 38 00 00 00 00 	movl   $0x0,0x38(%eax)

  safestrcpy(p->name, "initcode", sizeof(p->name));
80104849:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010484c:	83 c0 6c             	add    $0x6c,%eax
8010484f:	83 ec 04             	sub    $0x4,%esp
80104852:	6a 10                	push   $0x10
80104854:	68 b4 8d 10 80       	push   $0x80108db4
80104859:	50                   	push   %eax
8010485a:	e8 e0 0e 00 00       	call   8010573f <safestrcpy>
8010485f:	83 c4 10             	add    $0x10,%esp
  p->cwd = namei("/");
80104862:	83 ec 0c             	sub    $0xc,%esp
80104865:	68 bd 8d 10 80       	push   $0x80108dbd
8010486a:	e8 8b dd ff ff       	call   801025fa <namei>
8010486f:	83 c4 10             	add    $0x10,%esp
80104872:	8b 55 f4             	mov    -0xc(%ebp),%edx
80104875:	89 42 68             	mov    %eax,0x68(%edx)

  p->state = RUNNABLE;
80104878:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010487b:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
}
80104882:	90                   	nop
80104883:	c9                   	leave  
80104884:	c3                   	ret    

80104885 <growproc>:

// Grow current process's memory by n bytes.
// Return 0 on success, -1 on failure.
int
growproc(int n)
{
80104885:	f3 0f 1e fb          	endbr32 
80104889:	55                   	push   %ebp
8010488a:	89 e5                	mov    %esp,%ebp
8010488c:	83 ec 18             	sub    $0x18,%esp
  uint sz;
  
  sz = proc->sz;
8010488f:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104895:	8b 00                	mov    (%eax),%eax
80104897:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(n > 0){
8010489a:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
8010489e:	7e 7f                	jle    8010491f <growproc+0x9a>
    if(page_allocator_type == 0)
801048a0:	a1 6c c6 10 80       	mov    0x8010c66c,%eax
801048a5:	85 c0                	test   %eax,%eax
801048a7:	75 48                	jne    801048f1 <growproc+0x6c>
    {
      if((sz = allocuvm(proc->pgdir, sz, sz + n)) == 0)
801048a9:	8b 55 08             	mov    0x8(%ebp),%edx
801048ac:	8b 45 f4             	mov    -0xc(%ebp),%eax
801048af:	01 c2                	add    %eax,%edx
801048b1:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801048b7:	8b 40 04             	mov    0x4(%eax),%eax
801048ba:	83 ec 04             	sub    $0x4,%esp
801048bd:	52                   	push   %edx
801048be:	ff 75 f4             	pushl  -0xc(%ebp)
801048c1:	50                   	push   %eax
801048c2:	e8 01 3d 00 00       	call   801085c8 <allocuvm>
801048c7:	83 c4 10             	add    $0x10,%esp
801048ca:	89 45 f4             	mov    %eax,-0xc(%ebp)
801048cd:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801048d1:	0f 85 8f 00 00 00    	jne    80104966 <growproc+0xe1>
      {
        // CPS3250 debug
        cprintf("Page allocation exceeds the heap limit!\n");
801048d7:	83 ec 0c             	sub    $0xc,%esp
801048da:	68 c0 8d 10 80       	push   $0x80108dc0
801048df:	e8 fa ba ff ff       	call   801003de <cprintf>
801048e4:	83 c4 10             	add    $0x10,%esp
        return -1;
801048e7:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801048ec:	e9 97 00 00 00       	jmp    80104988 <growproc+0x103>
      }
    }else if(page_allocator_type == 1)
801048f1:	a1 6c c6 10 80       	mov    0x8010c66c,%eax
801048f6:	83 f8 01             	cmp    $0x1,%eax
801048f9:	75 6b                	jne    80104966 <growproc+0xe1>
    {
      sz = sz + n; 
801048fb:	8b 45 08             	mov    0x8(%ebp),%eax
801048fe:	01 45 f4             	add    %eax,-0xc(%ebp)
      if(sz >= KERNBASE){
80104901:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104904:	85 c0                	test   %eax,%eax
80104906:	79 5e                	jns    80104966 <growproc+0xe1>
        cprintf("Page allocation exceeds the heap limit!\n");
80104908:	83 ec 0c             	sub    $0xc,%esp
8010490b:	68 c0 8d 10 80       	push   $0x80108dc0
80104910:	e8 c9 ba ff ff       	call   801003de <cprintf>
80104915:	83 c4 10             	add    $0x10,%esp
        return -1;
80104918:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010491d:	eb 69                	jmp    80104988 <growproc+0x103>
      }
    }
  } else if(n < 0){
8010491f:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
80104923:	79 41                	jns    80104966 <growproc+0xe1>
    if((sz = deallocuvm(proc->pgdir, sz, sz + n)) == 0)
80104925:	8b 55 08             	mov    0x8(%ebp),%edx
80104928:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010492b:	01 c2                	add    %eax,%edx
8010492d:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104933:	8b 40 04             	mov    0x4(%eax),%eax
80104936:	83 ec 04             	sub    $0x4,%esp
80104939:	52                   	push   %edx
8010493a:	ff 75 f4             	pushl  -0xc(%ebp)
8010493d:	50                   	push   %eax
8010493e:	e8 50 3d 00 00       	call   80108693 <deallocuvm>
80104943:	83 c4 10             	add    $0x10,%esp
80104946:	89 45 f4             	mov    %eax,-0xc(%ebp)
80104949:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010494d:	75 17                	jne    80104966 <growproc+0xe1>
    {
      // CPS3250 debug
      cprintf("Deallocating pages failed!\n");
8010494f:	83 ec 0c             	sub    $0xc,%esp
80104952:	68 e9 8d 10 80       	push   $0x80108de9
80104957:	e8 82 ba ff ff       	call   801003de <cprintf>
8010495c:	83 c4 10             	add    $0x10,%esp
      return -1;
8010495f:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80104964:	eb 22                	jmp    80104988 <growproc+0x103>
    }
  }
  proc->sz = sz;
80104966:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
8010496c:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010496f:	89 10                	mov    %edx,(%eax)
  switchuvm(proc);
80104971:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104977:	83 ec 0c             	sub    $0xc,%esp
8010497a:	50                   	push   %eax
8010497b:	e8 7b 39 00 00       	call   801082fb <switchuvm>
80104980:	83 c4 10             	add    $0x10,%esp
  return 0;
80104983:	b8 00 00 00 00       	mov    $0x0,%eax
}
80104988:	c9                   	leave  
80104989:	c3                   	ret    

8010498a <fork>:
// Create a new process copying p as the parent.
// Sets up stack to return as if from system call.
// Caller must set state of returned proc to RUNNABLE.
int
fork(void)
{
8010498a:	f3 0f 1e fb          	endbr32 
8010498e:	55                   	push   %ebp
8010498f:	89 e5                	mov    %esp,%ebp
80104991:	57                   	push   %edi
80104992:	56                   	push   %esi
80104993:	53                   	push   %ebx
80104994:	83 ec 1c             	sub    $0x1c,%esp
  int i, pid;
  struct proc *np;

  // Allocate process.
  if((np = allocproc()) == 0)
80104997:	e8 c2 fc ff ff       	call   8010465e <allocproc>
8010499c:	89 45 e0             	mov    %eax,-0x20(%ebp)
8010499f:	83 7d e0 00          	cmpl   $0x0,-0x20(%ebp)
801049a3:	75 0a                	jne    801049af <fork+0x25>
    return -1;
801049a5:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801049aa:	e9 64 01 00 00       	jmp    80104b13 <fork+0x189>

  // Copy process state from p.
  if((np->pgdir = copyuvm(proc->pgdir, proc->sz)) == 0){
801049af:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801049b5:	8b 10                	mov    (%eax),%edx
801049b7:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801049bd:	8b 40 04             	mov    0x4(%eax),%eax
801049c0:	83 ec 08             	sub    $0x8,%esp
801049c3:	52                   	push   %edx
801049c4:	50                   	push   %eax
801049c5:	e8 73 3e 00 00       	call   8010883d <copyuvm>
801049ca:	83 c4 10             	add    $0x10,%esp
801049cd:	8b 55 e0             	mov    -0x20(%ebp),%edx
801049d0:	89 42 04             	mov    %eax,0x4(%edx)
801049d3:	8b 45 e0             	mov    -0x20(%ebp),%eax
801049d6:	8b 40 04             	mov    0x4(%eax),%eax
801049d9:	85 c0                	test   %eax,%eax
801049db:	75 30                	jne    80104a0d <fork+0x83>
    kfree(np->kstack);
801049dd:	8b 45 e0             	mov    -0x20(%ebp),%eax
801049e0:	8b 40 08             	mov    0x8(%eax),%eax
801049e3:	83 ec 0c             	sub    $0xc,%esp
801049e6:	50                   	push   %eax
801049e7:	e8 ea e2 ff ff       	call   80102cd6 <kfree>
801049ec:	83 c4 10             	add    $0x10,%esp
    np->kstack = 0;
801049ef:	8b 45 e0             	mov    -0x20(%ebp),%eax
801049f2:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
    np->state = UNUSED;
801049f9:	8b 45 e0             	mov    -0x20(%ebp),%eax
801049fc:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
    return -1;
80104a03:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80104a08:	e9 06 01 00 00       	jmp    80104b13 <fork+0x189>
  }
  np->sz = proc->sz;
80104a0d:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104a13:	8b 10                	mov    (%eax),%edx
80104a15:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104a18:	89 10                	mov    %edx,(%eax)
  np->parent = proc;
80104a1a:	65 8b 15 04 00 00 00 	mov    %gs:0x4,%edx
80104a21:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104a24:	89 50 14             	mov    %edx,0x14(%eax)
  *np->tf = *proc->tf;
80104a27:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104a2d:	8b 48 18             	mov    0x18(%eax),%ecx
80104a30:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104a33:	8b 40 18             	mov    0x18(%eax),%eax
80104a36:	89 c2                	mov    %eax,%edx
80104a38:	89 cb                	mov    %ecx,%ebx
80104a3a:	b8 13 00 00 00       	mov    $0x13,%eax
80104a3f:	89 d7                	mov    %edx,%edi
80104a41:	89 de                	mov    %ebx,%esi
80104a43:	89 c1                	mov    %eax,%ecx
80104a45:	f3 a5                	rep movsl %ds:(%esi),%es:(%edi)

  // Clear %eax so that fork returns 0 in the child.
  np->tf->eax = 0;
80104a47:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104a4a:	8b 40 18             	mov    0x18(%eax),%eax
80104a4d:	c7 40 1c 00 00 00 00 	movl   $0x0,0x1c(%eax)

  for(i = 0; i < NOFILE; i++)
80104a54:	c7 45 e4 00 00 00 00 	movl   $0x0,-0x1c(%ebp)
80104a5b:	eb 41                	jmp    80104a9e <fork+0x114>
    if(proc->ofile[i])
80104a5d:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104a63:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80104a66:	83 c2 08             	add    $0x8,%edx
80104a69:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80104a6d:	85 c0                	test   %eax,%eax
80104a6f:	74 29                	je     80104a9a <fork+0x110>
      np->ofile[i] = filedup(proc->ofile[i]);
80104a71:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104a77:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80104a7a:	83 c2 08             	add    $0x8,%edx
80104a7d:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80104a81:	83 ec 0c             	sub    $0xc,%esp
80104a84:	50                   	push   %eax
80104a85:	e8 e5 c5 ff ff       	call   8010106f <filedup>
80104a8a:	83 c4 10             	add    $0x10,%esp
80104a8d:	8b 55 e0             	mov    -0x20(%ebp),%edx
80104a90:	8b 4d e4             	mov    -0x1c(%ebp),%ecx
80104a93:	83 c1 08             	add    $0x8,%ecx
80104a96:	89 44 8a 08          	mov    %eax,0x8(%edx,%ecx,4)
  for(i = 0; i < NOFILE; i++)
80104a9a:	83 45 e4 01          	addl   $0x1,-0x1c(%ebp)
80104a9e:	83 7d e4 0f          	cmpl   $0xf,-0x1c(%ebp)
80104aa2:	7e b9                	jle    80104a5d <fork+0xd3>
  np->cwd = idup(proc->cwd);
80104aa4:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104aaa:	8b 40 68             	mov    0x68(%eax),%eax
80104aad:	83 ec 0c             	sub    $0xc,%esp
80104ab0:	50                   	push   %eax
80104ab1:	e8 1d cf ff ff       	call   801019d3 <idup>
80104ab6:	83 c4 10             	add    $0x10,%esp
80104ab9:	8b 55 e0             	mov    -0x20(%ebp),%edx
80104abc:	89 42 68             	mov    %eax,0x68(%edx)

  safestrcpy(np->name, proc->name, sizeof(proc->name));
80104abf:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104ac5:	8d 50 6c             	lea    0x6c(%eax),%edx
80104ac8:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104acb:	83 c0 6c             	add    $0x6c,%eax
80104ace:	83 ec 04             	sub    $0x4,%esp
80104ad1:	6a 10                	push   $0x10
80104ad3:	52                   	push   %edx
80104ad4:	50                   	push   %eax
80104ad5:	e8 65 0c 00 00       	call   8010573f <safestrcpy>
80104ada:	83 c4 10             	add    $0x10,%esp
 
  pid = np->pid;
80104add:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104ae0:	8b 40 10             	mov    0x10(%eax),%eax
80104ae3:	89 45 dc             	mov    %eax,-0x24(%ebp)

  // lock to force the compiler to emit the np->state write last.
  acquire(&ptable.lock);
80104ae6:	83 ec 0c             	sub    $0xc,%esp
80104ae9:	68 80 39 11 80       	push   $0x80113980
80104aee:	e8 b5 07 00 00       	call   801052a8 <acquire>
80104af3:	83 c4 10             	add    $0x10,%esp
  np->state = RUNNABLE;
80104af6:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104af9:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
  release(&ptable.lock);
80104b00:	83 ec 0c             	sub    $0xc,%esp
80104b03:	68 80 39 11 80       	push   $0x80113980
80104b08:	e8 06 08 00 00       	call   80105313 <release>
80104b0d:	83 c4 10             	add    $0x10,%esp
  
  return pid;
80104b10:	8b 45 dc             	mov    -0x24(%ebp),%eax
}
80104b13:	8d 65 f4             	lea    -0xc(%ebp),%esp
80104b16:	5b                   	pop    %ebx
80104b17:	5e                   	pop    %esi
80104b18:	5f                   	pop    %edi
80104b19:	5d                   	pop    %ebp
80104b1a:	c3                   	ret    

80104b1b <exit>:
// Exit the current process.  Does not return.
// An exited process remains in the zombie state
// until its parent calls wait() to find out it exited.
void
exit(void)
{
80104b1b:	f3 0f 1e fb          	endbr32 
80104b1f:	55                   	push   %ebp
80104b20:	89 e5                	mov    %esp,%ebp
80104b22:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  int fd;

  if(proc == initproc)
80104b25:	65 8b 15 04 00 00 00 	mov    %gs:0x4,%edx
80104b2c:	a1 70 c6 10 80       	mov    0x8010c670,%eax
80104b31:	39 c2                	cmp    %eax,%edx
80104b33:	75 0d                	jne    80104b42 <exit+0x27>
    panic("init exiting");
80104b35:	83 ec 0c             	sub    $0xc,%esp
80104b38:	68 05 8e 10 80       	push   $0x80108e05
80104b3d:	e8 55 ba ff ff       	call   80100597 <panic>

  // Close all open files.
  for(fd = 0; fd < NOFILE; fd++){
80104b42:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
80104b49:	eb 48                	jmp    80104b93 <exit+0x78>
    if(proc->ofile[fd]){
80104b4b:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104b51:	8b 55 f0             	mov    -0x10(%ebp),%edx
80104b54:	83 c2 08             	add    $0x8,%edx
80104b57:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80104b5b:	85 c0                	test   %eax,%eax
80104b5d:	74 30                	je     80104b8f <exit+0x74>
      fileclose(proc->ofile[fd]);
80104b5f:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104b65:	8b 55 f0             	mov    -0x10(%ebp),%edx
80104b68:	83 c2 08             	add    $0x8,%edx
80104b6b:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80104b6f:	83 ec 0c             	sub    $0xc,%esp
80104b72:	50                   	push   %eax
80104b73:	e8 4c c5 ff ff       	call   801010c4 <fileclose>
80104b78:	83 c4 10             	add    $0x10,%esp
      proc->ofile[fd] = 0;
80104b7b:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104b81:	8b 55 f0             	mov    -0x10(%ebp),%edx
80104b84:	83 c2 08             	add    $0x8,%edx
80104b87:	c7 44 90 08 00 00 00 	movl   $0x0,0x8(%eax,%edx,4)
80104b8e:	00 
  for(fd = 0; fd < NOFILE; fd++){
80104b8f:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
80104b93:	83 7d f0 0f          	cmpl   $0xf,-0x10(%ebp)
80104b97:	7e b2                	jle    80104b4b <exit+0x30>
    }
  }

  begin_op();
80104b99:	e8 19 eb ff ff       	call   801036b7 <begin_op>
  iput(proc->cwd);
80104b9e:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104ba4:	8b 40 68             	mov    0x68(%eax),%eax
80104ba7:	83 ec 0c             	sub    $0xc,%esp
80104baa:	50                   	push   %eax
80104bab:	e8 39 d0 ff ff       	call   80101be9 <iput>
80104bb0:	83 c4 10             	add    $0x10,%esp
  end_op();
80104bb3:	e8 8f eb ff ff       	call   80103747 <end_op>
  proc->cwd = 0;
80104bb8:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104bbe:	c7 40 68 00 00 00 00 	movl   $0x0,0x68(%eax)

  acquire(&ptable.lock);
80104bc5:	83 ec 0c             	sub    $0xc,%esp
80104bc8:	68 80 39 11 80       	push   $0x80113980
80104bcd:	e8 d6 06 00 00       	call   801052a8 <acquire>
80104bd2:	83 c4 10             	add    $0x10,%esp

  // Parent might be sleeping in wait().
  wakeup1(proc->parent);
80104bd5:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104bdb:	8b 40 14             	mov    0x14(%eax),%eax
80104bde:	83 ec 0c             	sub    $0xc,%esp
80104be1:	50                   	push   %eax
80104be2:	e8 5e 04 00 00       	call   80105045 <wakeup1>
80104be7:	83 c4 10             	add    $0x10,%esp

  // Pass abandoned children to init.
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104bea:	c7 45 f4 b4 39 11 80 	movl   $0x801139b4,-0xc(%ebp)
80104bf1:	eb 3c                	jmp    80104c2f <exit+0x114>
    if(p->parent == proc){
80104bf3:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104bf6:	8b 50 14             	mov    0x14(%eax),%edx
80104bf9:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104bff:	39 c2                	cmp    %eax,%edx
80104c01:	75 28                	jne    80104c2b <exit+0x110>
      p->parent = initproc;
80104c03:	8b 15 70 c6 10 80    	mov    0x8010c670,%edx
80104c09:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104c0c:	89 50 14             	mov    %edx,0x14(%eax)
      if(p->state == ZOMBIE)
80104c0f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104c12:	8b 40 0c             	mov    0xc(%eax),%eax
80104c15:	83 f8 05             	cmp    $0x5,%eax
80104c18:	75 11                	jne    80104c2b <exit+0x110>
        wakeup1(initproc);
80104c1a:	a1 70 c6 10 80       	mov    0x8010c670,%eax
80104c1f:	83 ec 0c             	sub    $0xc,%esp
80104c22:	50                   	push   %eax
80104c23:	e8 1d 04 00 00       	call   80105045 <wakeup1>
80104c28:	83 c4 10             	add    $0x10,%esp
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104c2b:	83 45 f4 7c          	addl   $0x7c,-0xc(%ebp)
80104c2f:	81 7d f4 b4 58 11 80 	cmpl   $0x801158b4,-0xc(%ebp)
80104c36:	72 bb                	jb     80104bf3 <exit+0xd8>
    }
  }

  // Jump into the scheduler, never to return.
  proc->state = ZOMBIE;
80104c38:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104c3e:	c7 40 0c 05 00 00 00 	movl   $0x5,0xc(%eax)
  sched();
80104c45:	e8 02 02 00 00       	call   80104e4c <sched>
  panic("zombie exit");
80104c4a:	83 ec 0c             	sub    $0xc,%esp
80104c4d:	68 12 8e 10 80       	push   $0x80108e12
80104c52:	e8 40 b9 ff ff       	call   80100597 <panic>

80104c57 <wait>:

// Wait for a child process to exit and return its pid.
// Return -1 if this process has no children.
int
wait(void)
{
80104c57:	f3 0f 1e fb          	endbr32 
80104c5b:	55                   	push   %ebp
80104c5c:	89 e5                	mov    %esp,%ebp
80104c5e:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  int havekids, pid;

  acquire(&ptable.lock);
80104c61:	83 ec 0c             	sub    $0xc,%esp
80104c64:	68 80 39 11 80       	push   $0x80113980
80104c69:	e8 3a 06 00 00       	call   801052a8 <acquire>
80104c6e:	83 c4 10             	add    $0x10,%esp
  for(;;){
    // Scan through table looking for zombie children.
    havekids = 0;
80104c71:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104c78:	c7 45 f4 b4 39 11 80 	movl   $0x801139b4,-0xc(%ebp)
80104c7f:	e9 a6 00 00 00       	jmp    80104d2a <wait+0xd3>
      if(p->parent != proc)
80104c84:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104c87:	8b 50 14             	mov    0x14(%eax),%edx
80104c8a:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104c90:	39 c2                	cmp    %eax,%edx
80104c92:	0f 85 8d 00 00 00    	jne    80104d25 <wait+0xce>
        continue;
      havekids = 1;
80104c98:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
      if(p->state == ZOMBIE){
80104c9f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104ca2:	8b 40 0c             	mov    0xc(%eax),%eax
80104ca5:	83 f8 05             	cmp    $0x5,%eax
80104ca8:	75 7c                	jne    80104d26 <wait+0xcf>
        // Found one.
        pid = p->pid;
80104caa:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104cad:	8b 40 10             	mov    0x10(%eax),%eax
80104cb0:	89 45 ec             	mov    %eax,-0x14(%ebp)
        kfree(p->kstack);
80104cb3:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104cb6:	8b 40 08             	mov    0x8(%eax),%eax
80104cb9:	83 ec 0c             	sub    $0xc,%esp
80104cbc:	50                   	push   %eax
80104cbd:	e8 14 e0 ff ff       	call   80102cd6 <kfree>
80104cc2:	83 c4 10             	add    $0x10,%esp
        p->kstack = 0;
80104cc5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104cc8:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
        freevm(p->pgdir);
80104ccf:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104cd2:	8b 40 04             	mov    0x4(%eax),%eax
80104cd5:	83 ec 0c             	sub    $0xc,%esp
80104cd8:	50                   	push   %eax
80104cd9:	e8 76 3a 00 00       	call   80108754 <freevm>
80104cde:	83 c4 10             	add    $0x10,%esp
        p->state = UNUSED;
80104ce1:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104ce4:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
        p->pid = 0;
80104ceb:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104cee:	c7 40 10 00 00 00 00 	movl   $0x0,0x10(%eax)
        p->parent = 0;
80104cf5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104cf8:	c7 40 14 00 00 00 00 	movl   $0x0,0x14(%eax)
        p->name[0] = 0;
80104cff:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104d02:	c6 40 6c 00          	movb   $0x0,0x6c(%eax)
        p->killed = 0;
80104d06:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104d09:	c7 40 24 00 00 00 00 	movl   $0x0,0x24(%eax)
        release(&ptable.lock);
80104d10:	83 ec 0c             	sub    $0xc,%esp
80104d13:	68 80 39 11 80       	push   $0x80113980
80104d18:	e8 f6 05 00 00       	call   80105313 <release>
80104d1d:	83 c4 10             	add    $0x10,%esp
        return pid;
80104d20:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104d23:	eb 58                	jmp    80104d7d <wait+0x126>
        continue;
80104d25:	90                   	nop
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104d26:	83 45 f4 7c          	addl   $0x7c,-0xc(%ebp)
80104d2a:	81 7d f4 b4 58 11 80 	cmpl   $0x801158b4,-0xc(%ebp)
80104d31:	0f 82 4d ff ff ff    	jb     80104c84 <wait+0x2d>
      }
    }

    // No point waiting if we don't have any children.
    if(!havekids || proc->killed){
80104d37:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80104d3b:	74 0d                	je     80104d4a <wait+0xf3>
80104d3d:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104d43:	8b 40 24             	mov    0x24(%eax),%eax
80104d46:	85 c0                	test   %eax,%eax
80104d48:	74 17                	je     80104d61 <wait+0x10a>
      release(&ptable.lock);
80104d4a:	83 ec 0c             	sub    $0xc,%esp
80104d4d:	68 80 39 11 80       	push   $0x80113980
80104d52:	e8 bc 05 00 00       	call   80105313 <release>
80104d57:	83 c4 10             	add    $0x10,%esp
      return -1;
80104d5a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80104d5f:	eb 1c                	jmp    80104d7d <wait+0x126>
    }

    // Wait for children to exit.  (See wakeup1 call in proc_exit.)
    sleep(proc, &ptable.lock);  //DOC: wait-sleep
80104d61:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104d67:	83 ec 08             	sub    $0x8,%esp
80104d6a:	68 80 39 11 80       	push   $0x80113980
80104d6f:	50                   	push   %eax
80104d70:	e8 20 02 00 00       	call   80104f95 <sleep>
80104d75:	83 c4 10             	add    $0x10,%esp
    havekids = 0;
80104d78:	e9 f4 fe ff ff       	jmp    80104c71 <wait+0x1a>
  }
}
80104d7d:	c9                   	leave  
80104d7e:	c3                   	ret    

80104d7f <scheduler>:
//  - swtch to start running that process
//  - eventually that process transfers control
//      via swtch back to the scheduler.
void
scheduler(void)
{
80104d7f:	f3 0f 1e fb          	endbr32 
80104d83:	55                   	push   %ebp
80104d84:	89 e5                	mov    %esp,%ebp
80104d86:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  int ran = 0;
80104d89:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)

  for(;;){
    // Enable interrupts on this processor.
    sti();
80104d90:	e8 99 f8 ff ff       	call   8010462e <sti>

    // Loop over process table looking for process to run.
    acquire(&ptable.lock);
80104d95:	83 ec 0c             	sub    $0xc,%esp
80104d98:	68 80 39 11 80       	push   $0x80113980
80104d9d:	e8 06 05 00 00       	call   801052a8 <acquire>
80104da2:	83 c4 10             	add    $0x10,%esp
    ran = 0;
80104da5:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104dac:	c7 45 f4 b4 39 11 80 	movl   $0x801139b4,-0xc(%ebp)
80104db3:	eb 6a                	jmp    80104e1f <scheduler+0xa0>
      if(p->state != RUNNABLE)
80104db5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104db8:	8b 40 0c             	mov    0xc(%eax),%eax
80104dbb:	83 f8 03             	cmp    $0x3,%eax
80104dbe:	75 5a                	jne    80104e1a <scheduler+0x9b>
        continue;

      ran = 1;
80104dc0:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
      
      // Switch to chosen process.  It is the process's job
      // to release ptable.lock and then reacquire it
      // before jumping back to us.
      proc = p;
80104dc7:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104dca:	65 a3 04 00 00 00    	mov    %eax,%gs:0x4
      switchuvm(p);
80104dd0:	83 ec 0c             	sub    $0xc,%esp
80104dd3:	ff 75 f4             	pushl  -0xc(%ebp)
80104dd6:	e8 20 35 00 00       	call   801082fb <switchuvm>
80104ddb:	83 c4 10             	add    $0x10,%esp
      p->state = RUNNING;
80104dde:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104de1:	c7 40 0c 04 00 00 00 	movl   $0x4,0xc(%eax)
      swtch(&cpu->scheduler, proc->context);
80104de8:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104dee:	8b 40 1c             	mov    0x1c(%eax),%eax
80104df1:	65 8b 15 00 00 00 00 	mov    %gs:0x0,%edx
80104df8:	83 c2 04             	add    $0x4,%edx
80104dfb:	83 ec 08             	sub    $0x8,%esp
80104dfe:	50                   	push   %eax
80104dff:	52                   	push   %edx
80104e00:	e8 b3 09 00 00       	call   801057b8 <swtch>
80104e05:	83 c4 10             	add    $0x10,%esp
      switchkvm();
80104e08:	e8 cd 34 00 00       	call   801082da <switchkvm>

      // Process is done running for now.
      // It should have changed its p->state before coming back.
      proc = 0;
80104e0d:	65 c7 05 04 00 00 00 	movl   $0x0,%gs:0x4
80104e14:	00 00 00 00 
80104e18:	eb 01                	jmp    80104e1b <scheduler+0x9c>
        continue;
80104e1a:	90                   	nop
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104e1b:	83 45 f4 7c          	addl   $0x7c,-0xc(%ebp)
80104e1f:	81 7d f4 b4 58 11 80 	cmpl   $0x801158b4,-0xc(%ebp)
80104e26:	72 8d                	jb     80104db5 <scheduler+0x36>
    }
    release(&ptable.lock);
80104e28:	83 ec 0c             	sub    $0xc,%esp
80104e2b:	68 80 39 11 80       	push   $0x80113980
80104e30:	e8 de 04 00 00       	call   80105313 <release>
80104e35:	83 c4 10             	add    $0x10,%esp

    if (ran == 0){
80104e38:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80104e3c:	0f 85 4e ff ff ff    	jne    80104d90 <scheduler+0x11>
        halt();
80104e42:	e8 ee f7 ff ff       	call   80104635 <halt>
    sti();
80104e47:	e9 44 ff ff ff       	jmp    80104d90 <scheduler+0x11>

80104e4c <sched>:

// Enter scheduler.  Must hold only ptable.lock
// and have changed proc->state.
void
sched(void)
{
80104e4c:	f3 0f 1e fb          	endbr32 
80104e50:	55                   	push   %ebp
80104e51:	89 e5                	mov    %esp,%ebp
80104e53:	83 ec 18             	sub    $0x18,%esp
  int intena;

  if(!holding(&ptable.lock))
80104e56:	83 ec 0c             	sub    $0xc,%esp
80104e59:	68 80 39 11 80       	push   $0x80113980
80104e5e:	e8 85 05 00 00       	call   801053e8 <holding>
80104e63:	83 c4 10             	add    $0x10,%esp
80104e66:	85 c0                	test   %eax,%eax
80104e68:	75 0d                	jne    80104e77 <sched+0x2b>
    panic("sched ptable.lock");
80104e6a:	83 ec 0c             	sub    $0xc,%esp
80104e6d:	68 1e 8e 10 80       	push   $0x80108e1e
80104e72:	e8 20 b7 ff ff       	call   80100597 <panic>
  if(cpu->ncli != 1)
80104e77:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80104e7d:	8b 80 ac 00 00 00    	mov    0xac(%eax),%eax
80104e83:	83 f8 01             	cmp    $0x1,%eax
80104e86:	74 0d                	je     80104e95 <sched+0x49>
    panic("sched locks");
80104e88:	83 ec 0c             	sub    $0xc,%esp
80104e8b:	68 30 8e 10 80       	push   $0x80108e30
80104e90:	e8 02 b7 ff ff       	call   80100597 <panic>
  if(proc->state == RUNNING)
80104e95:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104e9b:	8b 40 0c             	mov    0xc(%eax),%eax
80104e9e:	83 f8 04             	cmp    $0x4,%eax
80104ea1:	75 0d                	jne    80104eb0 <sched+0x64>
    panic("sched running");
80104ea3:	83 ec 0c             	sub    $0xc,%esp
80104ea6:	68 3c 8e 10 80       	push   $0x80108e3c
80104eab:	e8 e7 b6 ff ff       	call   80100597 <panic>
  if(readeflags()&FL_IF)
80104eb0:	e8 69 f7 ff ff       	call   8010461e <readeflags>
80104eb5:	25 00 02 00 00       	and    $0x200,%eax
80104eba:	85 c0                	test   %eax,%eax
80104ebc:	74 0d                	je     80104ecb <sched+0x7f>
    panic("sched interruptible");
80104ebe:	83 ec 0c             	sub    $0xc,%esp
80104ec1:	68 4a 8e 10 80       	push   $0x80108e4a
80104ec6:	e8 cc b6 ff ff       	call   80100597 <panic>
  intena = cpu->intena;
80104ecb:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80104ed1:	8b 80 b0 00 00 00    	mov    0xb0(%eax),%eax
80104ed7:	89 45 f4             	mov    %eax,-0xc(%ebp)
  swtch(&proc->context, cpu->scheduler);
80104eda:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80104ee0:	8b 40 04             	mov    0x4(%eax),%eax
80104ee3:	65 8b 15 04 00 00 00 	mov    %gs:0x4,%edx
80104eea:	83 c2 1c             	add    $0x1c,%edx
80104eed:	83 ec 08             	sub    $0x8,%esp
80104ef0:	50                   	push   %eax
80104ef1:	52                   	push   %edx
80104ef2:	e8 c1 08 00 00       	call   801057b8 <swtch>
80104ef7:	83 c4 10             	add    $0x10,%esp
  cpu->intena = intena;
80104efa:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80104f00:	8b 55 f4             	mov    -0xc(%ebp),%edx
80104f03:	89 90 b0 00 00 00    	mov    %edx,0xb0(%eax)
}
80104f09:	90                   	nop
80104f0a:	c9                   	leave  
80104f0b:	c3                   	ret    

80104f0c <yield>:

// Give up the CPU for one scheduling round.
void
yield(void)
{
80104f0c:	f3 0f 1e fb          	endbr32 
80104f10:	55                   	push   %ebp
80104f11:	89 e5                	mov    %esp,%ebp
80104f13:	83 ec 08             	sub    $0x8,%esp
  acquire(&ptable.lock);  //DOC: yieldlock
80104f16:	83 ec 0c             	sub    $0xc,%esp
80104f19:	68 80 39 11 80       	push   $0x80113980
80104f1e:	e8 85 03 00 00       	call   801052a8 <acquire>
80104f23:	83 c4 10             	add    $0x10,%esp
  proc->state = RUNNABLE;
80104f26:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104f2c:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
  sched();
80104f33:	e8 14 ff ff ff       	call   80104e4c <sched>
  release(&ptable.lock);
80104f38:	83 ec 0c             	sub    $0xc,%esp
80104f3b:	68 80 39 11 80       	push   $0x80113980
80104f40:	e8 ce 03 00 00       	call   80105313 <release>
80104f45:	83 c4 10             	add    $0x10,%esp
}
80104f48:	90                   	nop
80104f49:	c9                   	leave  
80104f4a:	c3                   	ret    

80104f4b <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch here.  "Return" to user space.
void
forkret(void)
{
80104f4b:	f3 0f 1e fb          	endbr32 
80104f4f:	55                   	push   %ebp
80104f50:	89 e5                	mov    %esp,%ebp
80104f52:	83 ec 08             	sub    $0x8,%esp
  static int first = 1;
  // Still holding ptable.lock from scheduler.
  release(&ptable.lock);
80104f55:	83 ec 0c             	sub    $0xc,%esp
80104f58:	68 80 39 11 80       	push   $0x80113980
80104f5d:	e8 b1 03 00 00       	call   80105313 <release>
80104f62:	83 c4 10             	add    $0x10,%esp

  if (first) {
80104f65:	a1 08 c0 10 80       	mov    0x8010c008,%eax
80104f6a:	85 c0                	test   %eax,%eax
80104f6c:	74 24                	je     80104f92 <forkret+0x47>
    // Some initialization functions must be run in the context
    // of a regular process (e.g., they call sleep), and thus cannot 
    // be run from main().
    first = 0;
80104f6e:	c7 05 08 c0 10 80 00 	movl   $0x0,0x8010c008
80104f75:	00 00 00 
    iinit(ROOTDEV);
80104f78:	83 ec 0c             	sub    $0xc,%esp
80104f7b:	6a 01                	push   $0x1
80104f7d:	e8 4f c7 ff ff       	call   801016d1 <iinit>
80104f82:	83 c4 10             	add    $0x10,%esp
    initlog(ROOTDEV);
80104f85:	83 ec 0c             	sub    $0xc,%esp
80104f88:	6a 01                	push   $0x1
80104f8a:	e8 f5 e4 ff ff       	call   80103484 <initlog>
80104f8f:	83 c4 10             	add    $0x10,%esp
  }
  
  // Return to "caller", actually trapret (see allocproc).
}
80104f92:	90                   	nop
80104f93:	c9                   	leave  
80104f94:	c3                   	ret    

80104f95 <sleep>:

// Atomically release lock and sleep on chan.
// Reacquires lock when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
80104f95:	f3 0f 1e fb          	endbr32 
80104f99:	55                   	push   %ebp
80104f9a:	89 e5                	mov    %esp,%ebp
80104f9c:	83 ec 08             	sub    $0x8,%esp
  if(proc == 0)
80104f9f:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104fa5:	85 c0                	test   %eax,%eax
80104fa7:	75 0d                	jne    80104fb6 <sleep+0x21>
    panic("sleep");
80104fa9:	83 ec 0c             	sub    $0xc,%esp
80104fac:	68 5e 8e 10 80       	push   $0x80108e5e
80104fb1:	e8 e1 b5 ff ff       	call   80100597 <panic>

  if(lk == 0)
80104fb6:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
80104fba:	75 0d                	jne    80104fc9 <sleep+0x34>
    panic("sleep without lk");
80104fbc:	83 ec 0c             	sub    $0xc,%esp
80104fbf:	68 64 8e 10 80       	push   $0x80108e64
80104fc4:	e8 ce b5 ff ff       	call   80100597 <panic>
  // change p->state and then call sched.
  // Once we hold ptable.lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup runs with ptable.lock locked),
  // so it's okay to release lk.
  if(lk != &ptable.lock){  //DOC: sleeplock0
80104fc9:	81 7d 0c 80 39 11 80 	cmpl   $0x80113980,0xc(%ebp)
80104fd0:	74 1e                	je     80104ff0 <sleep+0x5b>
    acquire(&ptable.lock);  //DOC: sleeplock1
80104fd2:	83 ec 0c             	sub    $0xc,%esp
80104fd5:	68 80 39 11 80       	push   $0x80113980
80104fda:	e8 c9 02 00 00       	call   801052a8 <acquire>
80104fdf:	83 c4 10             	add    $0x10,%esp
    release(lk);
80104fe2:	83 ec 0c             	sub    $0xc,%esp
80104fe5:	ff 75 0c             	pushl  0xc(%ebp)
80104fe8:	e8 26 03 00 00       	call   80105313 <release>
80104fed:	83 c4 10             	add    $0x10,%esp
  }

  // Go to sleep.
  proc->chan = chan;
80104ff0:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104ff6:	8b 55 08             	mov    0x8(%ebp),%edx
80104ff9:	89 50 20             	mov    %edx,0x20(%eax)
  proc->state = SLEEPING;
80104ffc:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80105002:	c7 40 0c 02 00 00 00 	movl   $0x2,0xc(%eax)
  sched();
80105009:	e8 3e fe ff ff       	call   80104e4c <sched>

  // Tidy up.
  proc->chan = 0;
8010500e:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80105014:	c7 40 20 00 00 00 00 	movl   $0x0,0x20(%eax)

  // Reacquire original lock.
  if(lk != &ptable.lock){  //DOC: sleeplock2
8010501b:	81 7d 0c 80 39 11 80 	cmpl   $0x80113980,0xc(%ebp)
80105022:	74 1e                	je     80105042 <sleep+0xad>
    release(&ptable.lock);
80105024:	83 ec 0c             	sub    $0xc,%esp
80105027:	68 80 39 11 80       	push   $0x80113980
8010502c:	e8 e2 02 00 00       	call   80105313 <release>
80105031:	83 c4 10             	add    $0x10,%esp
    acquire(lk);
80105034:	83 ec 0c             	sub    $0xc,%esp
80105037:	ff 75 0c             	pushl  0xc(%ebp)
8010503a:	e8 69 02 00 00       	call   801052a8 <acquire>
8010503f:	83 c4 10             	add    $0x10,%esp
  }
}
80105042:	90                   	nop
80105043:	c9                   	leave  
80105044:	c3                   	ret    

80105045 <wakeup1>:
//PAGEBREAK!
// Wake up all processes sleeping on chan.
// The ptable lock must be held.
static void
wakeup1(void *chan)
{
80105045:	f3 0f 1e fb          	endbr32 
80105049:	55                   	push   %ebp
8010504a:	89 e5                	mov    %esp,%ebp
8010504c:	83 ec 10             	sub    $0x10,%esp
  struct proc *p;

  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
8010504f:	c7 45 fc b4 39 11 80 	movl   $0x801139b4,-0x4(%ebp)
80105056:	eb 24                	jmp    8010507c <wakeup1+0x37>
    if(p->state == SLEEPING && p->chan == chan)
80105058:	8b 45 fc             	mov    -0x4(%ebp),%eax
8010505b:	8b 40 0c             	mov    0xc(%eax),%eax
8010505e:	83 f8 02             	cmp    $0x2,%eax
80105061:	75 15                	jne    80105078 <wakeup1+0x33>
80105063:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105066:	8b 40 20             	mov    0x20(%eax),%eax
80105069:	39 45 08             	cmp    %eax,0x8(%ebp)
8010506c:	75 0a                	jne    80105078 <wakeup1+0x33>
      p->state = RUNNABLE;
8010506e:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105071:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
80105078:	83 45 fc 7c          	addl   $0x7c,-0x4(%ebp)
8010507c:	81 7d fc b4 58 11 80 	cmpl   $0x801158b4,-0x4(%ebp)
80105083:	72 d3                	jb     80105058 <wakeup1+0x13>
}
80105085:	90                   	nop
80105086:	90                   	nop
80105087:	c9                   	leave  
80105088:	c3                   	ret    

80105089 <wakeup>:

// Wake up all processes sleeping on chan.
void
wakeup(void *chan)
{
80105089:	f3 0f 1e fb          	endbr32 
8010508d:	55                   	push   %ebp
8010508e:	89 e5                	mov    %esp,%ebp
80105090:	83 ec 08             	sub    $0x8,%esp
  acquire(&ptable.lock);
80105093:	83 ec 0c             	sub    $0xc,%esp
80105096:	68 80 39 11 80       	push   $0x80113980
8010509b:	e8 08 02 00 00       	call   801052a8 <acquire>
801050a0:	83 c4 10             	add    $0x10,%esp
  wakeup1(chan);
801050a3:	83 ec 0c             	sub    $0xc,%esp
801050a6:	ff 75 08             	pushl  0x8(%ebp)
801050a9:	e8 97 ff ff ff       	call   80105045 <wakeup1>
801050ae:	83 c4 10             	add    $0x10,%esp
  release(&ptable.lock);
801050b1:	83 ec 0c             	sub    $0xc,%esp
801050b4:	68 80 39 11 80       	push   $0x80113980
801050b9:	e8 55 02 00 00       	call   80105313 <release>
801050be:	83 c4 10             	add    $0x10,%esp
}
801050c1:	90                   	nop
801050c2:	c9                   	leave  
801050c3:	c3                   	ret    

801050c4 <kill>:
// Kill the process with the given pid.
// Process won't exit until it returns
// to user space (see trap in trap.c).
int
kill(int pid)
{
801050c4:	f3 0f 1e fb          	endbr32 
801050c8:	55                   	push   %ebp
801050c9:	89 e5                	mov    %esp,%ebp
801050cb:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;

  acquire(&ptable.lock);
801050ce:	83 ec 0c             	sub    $0xc,%esp
801050d1:	68 80 39 11 80       	push   $0x80113980
801050d6:	e8 cd 01 00 00       	call   801052a8 <acquire>
801050db:	83 c4 10             	add    $0x10,%esp
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
801050de:	c7 45 f4 b4 39 11 80 	movl   $0x801139b4,-0xc(%ebp)
801050e5:	eb 45                	jmp    8010512c <kill+0x68>
    if(p->pid == pid){
801050e7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801050ea:	8b 40 10             	mov    0x10(%eax),%eax
801050ed:	39 45 08             	cmp    %eax,0x8(%ebp)
801050f0:	75 36                	jne    80105128 <kill+0x64>
      p->killed = 1;
801050f2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801050f5:	c7 40 24 01 00 00 00 	movl   $0x1,0x24(%eax)
      // Wake process from sleep if necessary.
      if(p->state == SLEEPING)
801050fc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801050ff:	8b 40 0c             	mov    0xc(%eax),%eax
80105102:	83 f8 02             	cmp    $0x2,%eax
80105105:	75 0a                	jne    80105111 <kill+0x4d>
        p->state = RUNNABLE;
80105107:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010510a:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
      release(&ptable.lock);
80105111:	83 ec 0c             	sub    $0xc,%esp
80105114:	68 80 39 11 80       	push   $0x80113980
80105119:	e8 f5 01 00 00       	call   80105313 <release>
8010511e:	83 c4 10             	add    $0x10,%esp
      return 0;
80105121:	b8 00 00 00 00       	mov    $0x0,%eax
80105126:	eb 22                	jmp    8010514a <kill+0x86>
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80105128:	83 45 f4 7c          	addl   $0x7c,-0xc(%ebp)
8010512c:	81 7d f4 b4 58 11 80 	cmpl   $0x801158b4,-0xc(%ebp)
80105133:	72 b2                	jb     801050e7 <kill+0x23>
    }
  }
  release(&ptable.lock);
80105135:	83 ec 0c             	sub    $0xc,%esp
80105138:	68 80 39 11 80       	push   $0x80113980
8010513d:	e8 d1 01 00 00       	call   80105313 <release>
80105142:	83 c4 10             	add    $0x10,%esp
  return -1;
80105145:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
8010514a:	c9                   	leave  
8010514b:	c3                   	ret    

8010514c <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
8010514c:	f3 0f 1e fb          	endbr32 
80105150:	55                   	push   %ebp
80105151:	89 e5                	mov    %esp,%ebp
80105153:	83 ec 48             	sub    $0x48,%esp
  int i;
  struct proc *p;
  char *state;
  uint pc[10];
  
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80105156:	c7 45 f0 b4 39 11 80 	movl   $0x801139b4,-0x10(%ebp)
8010515d:	e9 d7 00 00 00       	jmp    80105239 <procdump+0xed>
    if(p->state == UNUSED)
80105162:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105165:	8b 40 0c             	mov    0xc(%eax),%eax
80105168:	85 c0                	test   %eax,%eax
8010516a:	0f 84 c4 00 00 00    	je     80105234 <procdump+0xe8>
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
80105170:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105173:	8b 40 0c             	mov    0xc(%eax),%eax
80105176:	83 f8 05             	cmp    $0x5,%eax
80105179:	77 23                	ja     8010519e <procdump+0x52>
8010517b:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010517e:	8b 40 0c             	mov    0xc(%eax),%eax
80105181:	8b 04 85 0c c0 10 80 	mov    -0x7fef3ff4(,%eax,4),%eax
80105188:	85 c0                	test   %eax,%eax
8010518a:	74 12                	je     8010519e <procdump+0x52>
      state = states[p->state];
8010518c:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010518f:	8b 40 0c             	mov    0xc(%eax),%eax
80105192:	8b 04 85 0c c0 10 80 	mov    -0x7fef3ff4(,%eax,4),%eax
80105199:	89 45 ec             	mov    %eax,-0x14(%ebp)
8010519c:	eb 07                	jmp    801051a5 <procdump+0x59>
    else
      state = "???";
8010519e:	c7 45 ec 75 8e 10 80 	movl   $0x80108e75,-0x14(%ebp)
    cprintf("%d %s %s", p->pid, state, p->name);
801051a5:	8b 45 f0             	mov    -0x10(%ebp),%eax
801051a8:	8d 50 6c             	lea    0x6c(%eax),%edx
801051ab:	8b 45 f0             	mov    -0x10(%ebp),%eax
801051ae:	8b 40 10             	mov    0x10(%eax),%eax
801051b1:	52                   	push   %edx
801051b2:	ff 75 ec             	pushl  -0x14(%ebp)
801051b5:	50                   	push   %eax
801051b6:	68 79 8e 10 80       	push   $0x80108e79
801051bb:	e8 1e b2 ff ff       	call   801003de <cprintf>
801051c0:	83 c4 10             	add    $0x10,%esp
    if(p->state == SLEEPING){
801051c3:	8b 45 f0             	mov    -0x10(%ebp),%eax
801051c6:	8b 40 0c             	mov    0xc(%eax),%eax
801051c9:	83 f8 02             	cmp    $0x2,%eax
801051cc:	75 54                	jne    80105222 <procdump+0xd6>
      getcallerpcs((uint*)p->context->ebp+2, pc);
801051ce:	8b 45 f0             	mov    -0x10(%ebp),%eax
801051d1:	8b 40 1c             	mov    0x1c(%eax),%eax
801051d4:	8b 40 0c             	mov    0xc(%eax),%eax
801051d7:	83 c0 08             	add    $0x8,%eax
801051da:	89 c2                	mov    %eax,%edx
801051dc:	83 ec 08             	sub    $0x8,%esp
801051df:	8d 45 c4             	lea    -0x3c(%ebp),%eax
801051e2:	50                   	push   %eax
801051e3:	52                   	push   %edx
801051e4:	e8 80 01 00 00       	call   80105369 <getcallerpcs>
801051e9:	83 c4 10             	add    $0x10,%esp
      for(i=0; i<10 && pc[i] != 0; i++)
801051ec:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801051f3:	eb 1c                	jmp    80105211 <procdump+0xc5>
        cprintf(" %p", pc[i]);
801051f5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801051f8:	8b 44 85 c4          	mov    -0x3c(%ebp,%eax,4),%eax
801051fc:	83 ec 08             	sub    $0x8,%esp
801051ff:	50                   	push   %eax
80105200:	68 82 8e 10 80       	push   $0x80108e82
80105205:	e8 d4 b1 ff ff       	call   801003de <cprintf>
8010520a:	83 c4 10             	add    $0x10,%esp
      for(i=0; i<10 && pc[i] != 0; i++)
8010520d:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80105211:	83 7d f4 09          	cmpl   $0x9,-0xc(%ebp)
80105215:	7f 0b                	jg     80105222 <procdump+0xd6>
80105217:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010521a:	8b 44 85 c4          	mov    -0x3c(%ebp,%eax,4),%eax
8010521e:	85 c0                	test   %eax,%eax
80105220:	75 d3                	jne    801051f5 <procdump+0xa9>
    }
    cprintf("\n");
80105222:	83 ec 0c             	sub    $0xc,%esp
80105225:	68 86 8e 10 80       	push   $0x80108e86
8010522a:	e8 af b1 ff ff       	call   801003de <cprintf>
8010522f:	83 c4 10             	add    $0x10,%esp
80105232:	eb 01                	jmp    80105235 <procdump+0xe9>
      continue;
80105234:	90                   	nop
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80105235:	83 45 f0 7c          	addl   $0x7c,-0x10(%ebp)
80105239:	81 7d f0 b4 58 11 80 	cmpl   $0x801158b4,-0x10(%ebp)
80105240:	0f 82 1c ff ff ff    	jb     80105162 <procdump+0x16>
  }
}
80105246:	90                   	nop
80105247:	90                   	nop
80105248:	c9                   	leave  
80105249:	c3                   	ret    

8010524a <readeflags>:
{
8010524a:	55                   	push   %ebp
8010524b:	89 e5                	mov    %esp,%ebp
8010524d:	83 ec 10             	sub    $0x10,%esp
  asm volatile("pushfl; popl %0" : "=r" (eflags));
80105250:	9c                   	pushf  
80105251:	58                   	pop    %eax
80105252:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return eflags;
80105255:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80105258:	c9                   	leave  
80105259:	c3                   	ret    

8010525a <cli>:
{
8010525a:	55                   	push   %ebp
8010525b:	89 e5                	mov    %esp,%ebp
  asm volatile("cli");
8010525d:	fa                   	cli    
}
8010525e:	90                   	nop
8010525f:	5d                   	pop    %ebp
80105260:	c3                   	ret    

80105261 <sti>:
{
80105261:	55                   	push   %ebp
80105262:	89 e5                	mov    %esp,%ebp
  asm volatile("sti");
80105264:	fb                   	sti    
}
80105265:	90                   	nop
80105266:	5d                   	pop    %ebp
80105267:	c3                   	ret    

80105268 <xchg>:
{
80105268:	55                   	push   %ebp
80105269:	89 e5                	mov    %esp,%ebp
8010526b:	83 ec 10             	sub    $0x10,%esp
  asm volatile("lock; xchgl %0, %1" :
8010526e:	8b 55 08             	mov    0x8(%ebp),%edx
80105271:	8b 45 0c             	mov    0xc(%ebp),%eax
80105274:	8b 4d 08             	mov    0x8(%ebp),%ecx
80105277:	f0 87 02             	lock xchg %eax,(%edx)
8010527a:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return result;
8010527d:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80105280:	c9                   	leave  
80105281:	c3                   	ret    

80105282 <initlock>:
#include "proc.h"
#include "spinlock.h"

void
initlock(struct spinlock *lk, char *name)
{
80105282:	f3 0f 1e fb          	endbr32 
80105286:	55                   	push   %ebp
80105287:	89 e5                	mov    %esp,%ebp
  lk->name = name;
80105289:	8b 45 08             	mov    0x8(%ebp),%eax
8010528c:	8b 55 0c             	mov    0xc(%ebp),%edx
8010528f:	89 50 04             	mov    %edx,0x4(%eax)
  lk->locked = 0;
80105292:	8b 45 08             	mov    0x8(%ebp),%eax
80105295:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  lk->cpu = 0;
8010529b:	8b 45 08             	mov    0x8(%ebp),%eax
8010529e:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
}
801052a5:	90                   	nop
801052a6:	5d                   	pop    %ebp
801052a7:	c3                   	ret    

801052a8 <acquire>:
// Loops (spins) until the lock is acquired.
// Holding a lock for a long time may cause
// other CPUs to waste time spinning to acquire it.
void
acquire(struct spinlock *lk)
{
801052a8:	f3 0f 1e fb          	endbr32 
801052ac:	55                   	push   %ebp
801052ad:	89 e5                	mov    %esp,%ebp
801052af:	83 ec 08             	sub    $0x8,%esp
  pushcli(); // disable interrupts to avoid deadlock.
801052b2:	e8 5f 01 00 00       	call   80105416 <pushcli>
  if(holding(lk))
801052b7:	8b 45 08             	mov    0x8(%ebp),%eax
801052ba:	83 ec 0c             	sub    $0xc,%esp
801052bd:	50                   	push   %eax
801052be:	e8 25 01 00 00       	call   801053e8 <holding>
801052c3:	83 c4 10             	add    $0x10,%esp
801052c6:	85 c0                	test   %eax,%eax
801052c8:	74 0d                	je     801052d7 <acquire+0x2f>
    panic("acquire");
801052ca:	83 ec 0c             	sub    $0xc,%esp
801052cd:	68 b2 8e 10 80       	push   $0x80108eb2
801052d2:	e8 c0 b2 ff ff       	call   80100597 <panic>

  // The xchg is atomic.
  // It also serializes, so that reads after acquire are not
  // reordered before it. 
  while(xchg(&lk->locked, 1) != 0)
801052d7:	90                   	nop
801052d8:	8b 45 08             	mov    0x8(%ebp),%eax
801052db:	83 ec 08             	sub    $0x8,%esp
801052de:	6a 01                	push   $0x1
801052e0:	50                   	push   %eax
801052e1:	e8 82 ff ff ff       	call   80105268 <xchg>
801052e6:	83 c4 10             	add    $0x10,%esp
801052e9:	85 c0                	test   %eax,%eax
801052eb:	75 eb                	jne    801052d8 <acquire+0x30>
    ;

  // Record info about lock acquisition for debugging.
  lk->cpu = cpu;
801052ed:	8b 45 08             	mov    0x8(%ebp),%eax
801052f0:	65 8b 15 00 00 00 00 	mov    %gs:0x0,%edx
801052f7:	89 50 08             	mov    %edx,0x8(%eax)
  getcallerpcs(&lk, lk->pcs);
801052fa:	8b 45 08             	mov    0x8(%ebp),%eax
801052fd:	83 c0 0c             	add    $0xc,%eax
80105300:	83 ec 08             	sub    $0x8,%esp
80105303:	50                   	push   %eax
80105304:	8d 45 08             	lea    0x8(%ebp),%eax
80105307:	50                   	push   %eax
80105308:	e8 5c 00 00 00       	call   80105369 <getcallerpcs>
8010530d:	83 c4 10             	add    $0x10,%esp
}
80105310:	90                   	nop
80105311:	c9                   	leave  
80105312:	c3                   	ret    

80105313 <release>:

// Release the lock.
void
release(struct spinlock *lk)
{
80105313:	f3 0f 1e fb          	endbr32 
80105317:	55                   	push   %ebp
80105318:	89 e5                	mov    %esp,%ebp
8010531a:	83 ec 08             	sub    $0x8,%esp
  if(!holding(lk))
8010531d:	83 ec 0c             	sub    $0xc,%esp
80105320:	ff 75 08             	pushl  0x8(%ebp)
80105323:	e8 c0 00 00 00       	call   801053e8 <holding>
80105328:	83 c4 10             	add    $0x10,%esp
8010532b:	85 c0                	test   %eax,%eax
8010532d:	75 0d                	jne    8010533c <release+0x29>
    panic("release");
8010532f:	83 ec 0c             	sub    $0xc,%esp
80105332:	68 ba 8e 10 80       	push   $0x80108eba
80105337:	e8 5b b2 ff ff       	call   80100597 <panic>

  lk->pcs[0] = 0;
8010533c:	8b 45 08             	mov    0x8(%ebp),%eax
8010533f:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
  lk->cpu = 0;
80105346:	8b 45 08             	mov    0x8(%ebp),%eax
80105349:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
  // But the 2007 Intel 64 Architecture Memory Ordering White
  // Paper says that Intel 64 and IA-32 will not move a load
  // after a store. So lock->locked = 0 would work here.
  // The xchg being asm volatile ensures gcc emits it after
  // the above assignments (and after the critical section).
  xchg(&lk->locked, 0);
80105350:	8b 45 08             	mov    0x8(%ebp),%eax
80105353:	83 ec 08             	sub    $0x8,%esp
80105356:	6a 00                	push   $0x0
80105358:	50                   	push   %eax
80105359:	e8 0a ff ff ff       	call   80105268 <xchg>
8010535e:	83 c4 10             	add    $0x10,%esp

  popcli();
80105361:	e8 f9 00 00 00       	call   8010545f <popcli>
}
80105366:	90                   	nop
80105367:	c9                   	leave  
80105368:	c3                   	ret    

80105369 <getcallerpcs>:

// Record the current call stack in pcs[] by following the %ebp chain.
void
getcallerpcs(void *v, uint pcs[])
{
80105369:	f3 0f 1e fb          	endbr32 
8010536d:	55                   	push   %ebp
8010536e:	89 e5                	mov    %esp,%ebp
80105370:	83 ec 10             	sub    $0x10,%esp
  uint *ebp;
  int i;
  
  ebp = (uint*)v - 2;
80105373:	8b 45 08             	mov    0x8(%ebp),%eax
80105376:	83 e8 08             	sub    $0x8,%eax
80105379:	89 45 fc             	mov    %eax,-0x4(%ebp)
  for(i = 0; i < 10; i++){
8010537c:	c7 45 f8 00 00 00 00 	movl   $0x0,-0x8(%ebp)
80105383:	eb 38                	jmp    801053bd <getcallerpcs+0x54>
    if(ebp == 0 || ebp < (uint*)KERNBASE || ebp == (uint*)0xffffffff)
80105385:	83 7d fc 00          	cmpl   $0x0,-0x4(%ebp)
80105389:	74 53                	je     801053de <getcallerpcs+0x75>
8010538b:	81 7d fc ff ff ff 7f 	cmpl   $0x7fffffff,-0x4(%ebp)
80105392:	76 4a                	jbe    801053de <getcallerpcs+0x75>
80105394:	83 7d fc ff          	cmpl   $0xffffffff,-0x4(%ebp)
80105398:	74 44                	je     801053de <getcallerpcs+0x75>
      break;
    pcs[i] = ebp[1];     // saved %eip
8010539a:	8b 45 f8             	mov    -0x8(%ebp),%eax
8010539d:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
801053a4:	8b 45 0c             	mov    0xc(%ebp),%eax
801053a7:	01 c2                	add    %eax,%edx
801053a9:	8b 45 fc             	mov    -0x4(%ebp),%eax
801053ac:	8b 40 04             	mov    0x4(%eax),%eax
801053af:	89 02                	mov    %eax,(%edx)
    ebp = (uint*)ebp[0]; // saved %ebp
801053b1:	8b 45 fc             	mov    -0x4(%ebp),%eax
801053b4:	8b 00                	mov    (%eax),%eax
801053b6:	89 45 fc             	mov    %eax,-0x4(%ebp)
  for(i = 0; i < 10; i++){
801053b9:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
801053bd:	83 7d f8 09          	cmpl   $0x9,-0x8(%ebp)
801053c1:	7e c2                	jle    80105385 <getcallerpcs+0x1c>
  }
  for(; i < 10; i++)
801053c3:	eb 19                	jmp    801053de <getcallerpcs+0x75>
    pcs[i] = 0;
801053c5:	8b 45 f8             	mov    -0x8(%ebp),%eax
801053c8:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
801053cf:	8b 45 0c             	mov    0xc(%ebp),%eax
801053d2:	01 d0                	add    %edx,%eax
801053d4:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  for(; i < 10; i++)
801053da:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
801053de:	83 7d f8 09          	cmpl   $0x9,-0x8(%ebp)
801053e2:	7e e1                	jle    801053c5 <getcallerpcs+0x5c>
}
801053e4:	90                   	nop
801053e5:	90                   	nop
801053e6:	c9                   	leave  
801053e7:	c3                   	ret    

801053e8 <holding>:

// Check whether this cpu is holding the lock.
int
holding(struct spinlock *lock)
{
801053e8:	f3 0f 1e fb          	endbr32 
801053ec:	55                   	push   %ebp
801053ed:	89 e5                	mov    %esp,%ebp
  return lock->locked && lock->cpu == cpu;
801053ef:	8b 45 08             	mov    0x8(%ebp),%eax
801053f2:	8b 00                	mov    (%eax),%eax
801053f4:	85 c0                	test   %eax,%eax
801053f6:	74 17                	je     8010540f <holding+0x27>
801053f8:	8b 45 08             	mov    0x8(%ebp),%eax
801053fb:	8b 50 08             	mov    0x8(%eax),%edx
801053fe:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80105404:	39 c2                	cmp    %eax,%edx
80105406:	75 07                	jne    8010540f <holding+0x27>
80105408:	b8 01 00 00 00       	mov    $0x1,%eax
8010540d:	eb 05                	jmp    80105414 <holding+0x2c>
8010540f:	b8 00 00 00 00       	mov    $0x0,%eax
}
80105414:	5d                   	pop    %ebp
80105415:	c3                   	ret    

80105416 <pushcli>:
// it takes two popcli to undo two pushcli.  Also, if interrupts
// are off, then pushcli, popcli leaves them off.

void
pushcli(void)
{
80105416:	f3 0f 1e fb          	endbr32 
8010541a:	55                   	push   %ebp
8010541b:	89 e5                	mov    %esp,%ebp
8010541d:	83 ec 10             	sub    $0x10,%esp
  int eflags;
  
  eflags = readeflags();
80105420:	e8 25 fe ff ff       	call   8010524a <readeflags>
80105425:	89 45 fc             	mov    %eax,-0x4(%ebp)
  cli();
80105428:	e8 2d fe ff ff       	call   8010525a <cli>
  if(cpu->ncli++ == 0)
8010542d:	65 8b 15 00 00 00 00 	mov    %gs:0x0,%edx
80105434:	8b 82 ac 00 00 00    	mov    0xac(%edx),%eax
8010543a:	8d 48 01             	lea    0x1(%eax),%ecx
8010543d:	89 8a ac 00 00 00    	mov    %ecx,0xac(%edx)
80105443:	85 c0                	test   %eax,%eax
80105445:	75 15                	jne    8010545c <pushcli+0x46>
    cpu->intena = eflags & FL_IF;
80105447:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
8010544d:	8b 55 fc             	mov    -0x4(%ebp),%edx
80105450:	81 e2 00 02 00 00    	and    $0x200,%edx
80105456:	89 90 b0 00 00 00    	mov    %edx,0xb0(%eax)
}
8010545c:	90                   	nop
8010545d:	c9                   	leave  
8010545e:	c3                   	ret    

8010545f <popcli>:

void
popcli(void)
{
8010545f:	f3 0f 1e fb          	endbr32 
80105463:	55                   	push   %ebp
80105464:	89 e5                	mov    %esp,%ebp
80105466:	83 ec 08             	sub    $0x8,%esp
  if(readeflags()&FL_IF)
80105469:	e8 dc fd ff ff       	call   8010524a <readeflags>
8010546e:	25 00 02 00 00       	and    $0x200,%eax
80105473:	85 c0                	test   %eax,%eax
80105475:	74 0d                	je     80105484 <popcli+0x25>
    panic("popcli - interruptible");
80105477:	83 ec 0c             	sub    $0xc,%esp
8010547a:	68 c2 8e 10 80       	push   $0x80108ec2
8010547f:	e8 13 b1 ff ff       	call   80100597 <panic>
  if(--cpu->ncli < 0)
80105484:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
8010548a:	8b 90 ac 00 00 00    	mov    0xac(%eax),%edx
80105490:	83 ea 01             	sub    $0x1,%edx
80105493:	89 90 ac 00 00 00    	mov    %edx,0xac(%eax)
80105499:	8b 80 ac 00 00 00    	mov    0xac(%eax),%eax
8010549f:	85 c0                	test   %eax,%eax
801054a1:	79 0d                	jns    801054b0 <popcli+0x51>
    panic("popcli");
801054a3:	83 ec 0c             	sub    $0xc,%esp
801054a6:	68 d9 8e 10 80       	push   $0x80108ed9
801054ab:	e8 e7 b0 ff ff       	call   80100597 <panic>
  if(cpu->ncli == 0 && cpu->intena)
801054b0:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
801054b6:	8b 80 ac 00 00 00    	mov    0xac(%eax),%eax
801054bc:	85 c0                	test   %eax,%eax
801054be:	75 15                	jne    801054d5 <popcli+0x76>
801054c0:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
801054c6:	8b 80 b0 00 00 00    	mov    0xb0(%eax),%eax
801054cc:	85 c0                	test   %eax,%eax
801054ce:	74 05                	je     801054d5 <popcli+0x76>
    sti();
801054d0:	e8 8c fd ff ff       	call   80105261 <sti>
}
801054d5:	90                   	nop
801054d6:	c9                   	leave  
801054d7:	c3                   	ret    

801054d8 <stosb>:
{
801054d8:	55                   	push   %ebp
801054d9:	89 e5                	mov    %esp,%ebp
801054db:	57                   	push   %edi
801054dc:	53                   	push   %ebx
  asm volatile("cld; rep stosb" :
801054dd:	8b 4d 08             	mov    0x8(%ebp),%ecx
801054e0:	8b 55 10             	mov    0x10(%ebp),%edx
801054e3:	8b 45 0c             	mov    0xc(%ebp),%eax
801054e6:	89 cb                	mov    %ecx,%ebx
801054e8:	89 df                	mov    %ebx,%edi
801054ea:	89 d1                	mov    %edx,%ecx
801054ec:	fc                   	cld    
801054ed:	f3 aa                	rep stos %al,%es:(%edi)
801054ef:	89 ca                	mov    %ecx,%edx
801054f1:	89 fb                	mov    %edi,%ebx
801054f3:	89 5d 08             	mov    %ebx,0x8(%ebp)
801054f6:	89 55 10             	mov    %edx,0x10(%ebp)
}
801054f9:	90                   	nop
801054fa:	5b                   	pop    %ebx
801054fb:	5f                   	pop    %edi
801054fc:	5d                   	pop    %ebp
801054fd:	c3                   	ret    

801054fe <stosl>:
{
801054fe:	55                   	push   %ebp
801054ff:	89 e5                	mov    %esp,%ebp
80105501:	57                   	push   %edi
80105502:	53                   	push   %ebx
  asm volatile("cld; rep stosl" :
80105503:	8b 4d 08             	mov    0x8(%ebp),%ecx
80105506:	8b 55 10             	mov    0x10(%ebp),%edx
80105509:	8b 45 0c             	mov    0xc(%ebp),%eax
8010550c:	89 cb                	mov    %ecx,%ebx
8010550e:	89 df                	mov    %ebx,%edi
80105510:	89 d1                	mov    %edx,%ecx
80105512:	fc                   	cld    
80105513:	f3 ab                	rep stos %eax,%es:(%edi)
80105515:	89 ca                	mov    %ecx,%edx
80105517:	89 fb                	mov    %edi,%ebx
80105519:	89 5d 08             	mov    %ebx,0x8(%ebp)
8010551c:	89 55 10             	mov    %edx,0x10(%ebp)
}
8010551f:	90                   	nop
80105520:	5b                   	pop    %ebx
80105521:	5f                   	pop    %edi
80105522:	5d                   	pop    %ebp
80105523:	c3                   	ret    

80105524 <memset>:
#include "types.h"
#include "x86.h"

void*
memset(void *dst, int c, uint n)
{
80105524:	f3 0f 1e fb          	endbr32 
80105528:	55                   	push   %ebp
80105529:	89 e5                	mov    %esp,%ebp
  if ((int)dst%4 == 0 && n%4 == 0){
8010552b:	8b 45 08             	mov    0x8(%ebp),%eax
8010552e:	83 e0 03             	and    $0x3,%eax
80105531:	85 c0                	test   %eax,%eax
80105533:	75 43                	jne    80105578 <memset+0x54>
80105535:	8b 45 10             	mov    0x10(%ebp),%eax
80105538:	83 e0 03             	and    $0x3,%eax
8010553b:	85 c0                	test   %eax,%eax
8010553d:	75 39                	jne    80105578 <memset+0x54>
    c &= 0xFF;
8010553f:	81 65 0c ff 00 00 00 	andl   $0xff,0xc(%ebp)
    stosl(dst, (c<<24)|(c<<16)|(c<<8)|c, n/4);
80105546:	8b 45 10             	mov    0x10(%ebp),%eax
80105549:	c1 e8 02             	shr    $0x2,%eax
8010554c:	89 c1                	mov    %eax,%ecx
8010554e:	8b 45 0c             	mov    0xc(%ebp),%eax
80105551:	c1 e0 18             	shl    $0x18,%eax
80105554:	89 c2                	mov    %eax,%edx
80105556:	8b 45 0c             	mov    0xc(%ebp),%eax
80105559:	c1 e0 10             	shl    $0x10,%eax
8010555c:	09 c2                	or     %eax,%edx
8010555e:	8b 45 0c             	mov    0xc(%ebp),%eax
80105561:	c1 e0 08             	shl    $0x8,%eax
80105564:	09 d0                	or     %edx,%eax
80105566:	0b 45 0c             	or     0xc(%ebp),%eax
80105569:	51                   	push   %ecx
8010556a:	50                   	push   %eax
8010556b:	ff 75 08             	pushl  0x8(%ebp)
8010556e:	e8 8b ff ff ff       	call   801054fe <stosl>
80105573:	83 c4 0c             	add    $0xc,%esp
80105576:	eb 12                	jmp    8010558a <memset+0x66>
  } else
    stosb(dst, c, n);
80105578:	8b 45 10             	mov    0x10(%ebp),%eax
8010557b:	50                   	push   %eax
8010557c:	ff 75 0c             	pushl  0xc(%ebp)
8010557f:	ff 75 08             	pushl  0x8(%ebp)
80105582:	e8 51 ff ff ff       	call   801054d8 <stosb>
80105587:	83 c4 0c             	add    $0xc,%esp
  return dst;
8010558a:	8b 45 08             	mov    0x8(%ebp),%eax
}
8010558d:	c9                   	leave  
8010558e:	c3                   	ret    

8010558f <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
8010558f:	f3 0f 1e fb          	endbr32 
80105593:	55                   	push   %ebp
80105594:	89 e5                	mov    %esp,%ebp
80105596:	83 ec 10             	sub    $0x10,%esp
  const uchar *s1, *s2;
  
  s1 = v1;
80105599:	8b 45 08             	mov    0x8(%ebp),%eax
8010559c:	89 45 fc             	mov    %eax,-0x4(%ebp)
  s2 = v2;
8010559f:	8b 45 0c             	mov    0xc(%ebp),%eax
801055a2:	89 45 f8             	mov    %eax,-0x8(%ebp)
  while(n-- > 0){
801055a5:	eb 30                	jmp    801055d7 <memcmp+0x48>
    if(*s1 != *s2)
801055a7:	8b 45 fc             	mov    -0x4(%ebp),%eax
801055aa:	0f b6 10             	movzbl (%eax),%edx
801055ad:	8b 45 f8             	mov    -0x8(%ebp),%eax
801055b0:	0f b6 00             	movzbl (%eax),%eax
801055b3:	38 c2                	cmp    %al,%dl
801055b5:	74 18                	je     801055cf <memcmp+0x40>
      return *s1 - *s2;
801055b7:	8b 45 fc             	mov    -0x4(%ebp),%eax
801055ba:	0f b6 00             	movzbl (%eax),%eax
801055bd:	0f b6 d0             	movzbl %al,%edx
801055c0:	8b 45 f8             	mov    -0x8(%ebp),%eax
801055c3:	0f b6 00             	movzbl (%eax),%eax
801055c6:	0f b6 c0             	movzbl %al,%eax
801055c9:	29 c2                	sub    %eax,%edx
801055cb:	89 d0                	mov    %edx,%eax
801055cd:	eb 1a                	jmp    801055e9 <memcmp+0x5a>
    s1++, s2++;
801055cf:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
801055d3:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
  while(n-- > 0){
801055d7:	8b 45 10             	mov    0x10(%ebp),%eax
801055da:	8d 50 ff             	lea    -0x1(%eax),%edx
801055dd:	89 55 10             	mov    %edx,0x10(%ebp)
801055e0:	85 c0                	test   %eax,%eax
801055e2:	75 c3                	jne    801055a7 <memcmp+0x18>
  }

  return 0;
801055e4:	b8 00 00 00 00       	mov    $0x0,%eax
}
801055e9:	c9                   	leave  
801055ea:	c3                   	ret    

801055eb <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
801055eb:	f3 0f 1e fb          	endbr32 
801055ef:	55                   	push   %ebp
801055f0:	89 e5                	mov    %esp,%ebp
801055f2:	83 ec 10             	sub    $0x10,%esp
  const char *s;
  char *d;

  s = src;
801055f5:	8b 45 0c             	mov    0xc(%ebp),%eax
801055f8:	89 45 fc             	mov    %eax,-0x4(%ebp)
  d = dst;
801055fb:	8b 45 08             	mov    0x8(%ebp),%eax
801055fe:	89 45 f8             	mov    %eax,-0x8(%ebp)
  if(s < d && s + n > d){
80105601:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105604:	3b 45 f8             	cmp    -0x8(%ebp),%eax
80105607:	73 54                	jae    8010565d <memmove+0x72>
80105609:	8b 55 fc             	mov    -0x4(%ebp),%edx
8010560c:	8b 45 10             	mov    0x10(%ebp),%eax
8010560f:	01 d0                	add    %edx,%eax
80105611:	39 45 f8             	cmp    %eax,-0x8(%ebp)
80105614:	73 47                	jae    8010565d <memmove+0x72>
    s += n;
80105616:	8b 45 10             	mov    0x10(%ebp),%eax
80105619:	01 45 fc             	add    %eax,-0x4(%ebp)
    d += n;
8010561c:	8b 45 10             	mov    0x10(%ebp),%eax
8010561f:	01 45 f8             	add    %eax,-0x8(%ebp)
    while(n-- > 0)
80105622:	eb 13                	jmp    80105637 <memmove+0x4c>
      *--d = *--s;
80105624:	83 6d fc 01          	subl   $0x1,-0x4(%ebp)
80105628:	83 6d f8 01          	subl   $0x1,-0x8(%ebp)
8010562c:	8b 45 fc             	mov    -0x4(%ebp),%eax
8010562f:	0f b6 10             	movzbl (%eax),%edx
80105632:	8b 45 f8             	mov    -0x8(%ebp),%eax
80105635:	88 10                	mov    %dl,(%eax)
    while(n-- > 0)
80105637:	8b 45 10             	mov    0x10(%ebp),%eax
8010563a:	8d 50 ff             	lea    -0x1(%eax),%edx
8010563d:	89 55 10             	mov    %edx,0x10(%ebp)
80105640:	85 c0                	test   %eax,%eax
80105642:	75 e0                	jne    80105624 <memmove+0x39>
  if(s < d && s + n > d){
80105644:	eb 24                	jmp    8010566a <memmove+0x7f>
  } else
    while(n-- > 0)
      *d++ = *s++;
80105646:	8b 55 fc             	mov    -0x4(%ebp),%edx
80105649:	8d 42 01             	lea    0x1(%edx),%eax
8010564c:	89 45 fc             	mov    %eax,-0x4(%ebp)
8010564f:	8b 45 f8             	mov    -0x8(%ebp),%eax
80105652:	8d 48 01             	lea    0x1(%eax),%ecx
80105655:	89 4d f8             	mov    %ecx,-0x8(%ebp)
80105658:	0f b6 12             	movzbl (%edx),%edx
8010565b:	88 10                	mov    %dl,(%eax)
    while(n-- > 0)
8010565d:	8b 45 10             	mov    0x10(%ebp),%eax
80105660:	8d 50 ff             	lea    -0x1(%eax),%edx
80105663:	89 55 10             	mov    %edx,0x10(%ebp)
80105666:	85 c0                	test   %eax,%eax
80105668:	75 dc                	jne    80105646 <memmove+0x5b>

  return dst;
8010566a:	8b 45 08             	mov    0x8(%ebp),%eax
}
8010566d:	c9                   	leave  
8010566e:	c3                   	ret    

8010566f <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
8010566f:	f3 0f 1e fb          	endbr32 
80105673:	55                   	push   %ebp
80105674:	89 e5                	mov    %esp,%ebp
  return memmove(dst, src, n);
80105676:	ff 75 10             	pushl  0x10(%ebp)
80105679:	ff 75 0c             	pushl  0xc(%ebp)
8010567c:	ff 75 08             	pushl  0x8(%ebp)
8010567f:	e8 67 ff ff ff       	call   801055eb <memmove>
80105684:	83 c4 0c             	add    $0xc,%esp
}
80105687:	c9                   	leave  
80105688:	c3                   	ret    

80105689 <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
80105689:	f3 0f 1e fb          	endbr32 
8010568d:	55                   	push   %ebp
8010568e:	89 e5                	mov    %esp,%ebp
  while(n > 0 && *p && *p == *q)
80105690:	eb 0c                	jmp    8010569e <strncmp+0x15>
    n--, p++, q++;
80105692:	83 6d 10 01          	subl   $0x1,0x10(%ebp)
80105696:	83 45 08 01          	addl   $0x1,0x8(%ebp)
8010569a:	83 45 0c 01          	addl   $0x1,0xc(%ebp)
  while(n > 0 && *p && *p == *q)
8010569e:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
801056a2:	74 1a                	je     801056be <strncmp+0x35>
801056a4:	8b 45 08             	mov    0x8(%ebp),%eax
801056a7:	0f b6 00             	movzbl (%eax),%eax
801056aa:	84 c0                	test   %al,%al
801056ac:	74 10                	je     801056be <strncmp+0x35>
801056ae:	8b 45 08             	mov    0x8(%ebp),%eax
801056b1:	0f b6 10             	movzbl (%eax),%edx
801056b4:	8b 45 0c             	mov    0xc(%ebp),%eax
801056b7:	0f b6 00             	movzbl (%eax),%eax
801056ba:	38 c2                	cmp    %al,%dl
801056bc:	74 d4                	je     80105692 <strncmp+0x9>
  if(n == 0)
801056be:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
801056c2:	75 07                	jne    801056cb <strncmp+0x42>
    return 0;
801056c4:	b8 00 00 00 00       	mov    $0x0,%eax
801056c9:	eb 16                	jmp    801056e1 <strncmp+0x58>
  return (uchar)*p - (uchar)*q;
801056cb:	8b 45 08             	mov    0x8(%ebp),%eax
801056ce:	0f b6 00             	movzbl (%eax),%eax
801056d1:	0f b6 d0             	movzbl %al,%edx
801056d4:	8b 45 0c             	mov    0xc(%ebp),%eax
801056d7:	0f b6 00             	movzbl (%eax),%eax
801056da:	0f b6 c0             	movzbl %al,%eax
801056dd:	29 c2                	sub    %eax,%edx
801056df:	89 d0                	mov    %edx,%eax
}
801056e1:	5d                   	pop    %ebp
801056e2:	c3                   	ret    

801056e3 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
801056e3:	f3 0f 1e fb          	endbr32 
801056e7:	55                   	push   %ebp
801056e8:	89 e5                	mov    %esp,%ebp
801056ea:	83 ec 10             	sub    $0x10,%esp
  char *os;
  
  os = s;
801056ed:	8b 45 08             	mov    0x8(%ebp),%eax
801056f0:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while(n-- > 0 && (*s++ = *t++) != 0)
801056f3:	90                   	nop
801056f4:	8b 45 10             	mov    0x10(%ebp),%eax
801056f7:	8d 50 ff             	lea    -0x1(%eax),%edx
801056fa:	89 55 10             	mov    %edx,0x10(%ebp)
801056fd:	85 c0                	test   %eax,%eax
801056ff:	7e 2c                	jle    8010572d <strncpy+0x4a>
80105701:	8b 55 0c             	mov    0xc(%ebp),%edx
80105704:	8d 42 01             	lea    0x1(%edx),%eax
80105707:	89 45 0c             	mov    %eax,0xc(%ebp)
8010570a:	8b 45 08             	mov    0x8(%ebp),%eax
8010570d:	8d 48 01             	lea    0x1(%eax),%ecx
80105710:	89 4d 08             	mov    %ecx,0x8(%ebp)
80105713:	0f b6 12             	movzbl (%edx),%edx
80105716:	88 10                	mov    %dl,(%eax)
80105718:	0f b6 00             	movzbl (%eax),%eax
8010571b:	84 c0                	test   %al,%al
8010571d:	75 d5                	jne    801056f4 <strncpy+0x11>
    ;
  while(n-- > 0)
8010571f:	eb 0c                	jmp    8010572d <strncpy+0x4a>
    *s++ = 0;
80105721:	8b 45 08             	mov    0x8(%ebp),%eax
80105724:	8d 50 01             	lea    0x1(%eax),%edx
80105727:	89 55 08             	mov    %edx,0x8(%ebp)
8010572a:	c6 00 00             	movb   $0x0,(%eax)
  while(n-- > 0)
8010572d:	8b 45 10             	mov    0x10(%ebp),%eax
80105730:	8d 50 ff             	lea    -0x1(%eax),%edx
80105733:	89 55 10             	mov    %edx,0x10(%ebp)
80105736:	85 c0                	test   %eax,%eax
80105738:	7f e7                	jg     80105721 <strncpy+0x3e>
  return os;
8010573a:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
8010573d:	c9                   	leave  
8010573e:	c3                   	ret    

8010573f <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
8010573f:	f3 0f 1e fb          	endbr32 
80105743:	55                   	push   %ebp
80105744:	89 e5                	mov    %esp,%ebp
80105746:	83 ec 10             	sub    $0x10,%esp
  char *os;
  
  os = s;
80105749:	8b 45 08             	mov    0x8(%ebp),%eax
8010574c:	89 45 fc             	mov    %eax,-0x4(%ebp)
  if(n <= 0)
8010574f:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80105753:	7f 05                	jg     8010575a <safestrcpy+0x1b>
    return os;
80105755:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105758:	eb 31                	jmp    8010578b <safestrcpy+0x4c>
  while(--n > 0 && (*s++ = *t++) != 0)
8010575a:	83 6d 10 01          	subl   $0x1,0x10(%ebp)
8010575e:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80105762:	7e 1e                	jle    80105782 <safestrcpy+0x43>
80105764:	8b 55 0c             	mov    0xc(%ebp),%edx
80105767:	8d 42 01             	lea    0x1(%edx),%eax
8010576a:	89 45 0c             	mov    %eax,0xc(%ebp)
8010576d:	8b 45 08             	mov    0x8(%ebp),%eax
80105770:	8d 48 01             	lea    0x1(%eax),%ecx
80105773:	89 4d 08             	mov    %ecx,0x8(%ebp)
80105776:	0f b6 12             	movzbl (%edx),%edx
80105779:	88 10                	mov    %dl,(%eax)
8010577b:	0f b6 00             	movzbl (%eax),%eax
8010577e:	84 c0                	test   %al,%al
80105780:	75 d8                	jne    8010575a <safestrcpy+0x1b>
    ;
  *s = 0;
80105782:	8b 45 08             	mov    0x8(%ebp),%eax
80105785:	c6 00 00             	movb   $0x0,(%eax)
  return os;
80105788:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
8010578b:	c9                   	leave  
8010578c:	c3                   	ret    

8010578d <strlen>:

int
strlen(const char *s)
{
8010578d:	f3 0f 1e fb          	endbr32 
80105791:	55                   	push   %ebp
80105792:	89 e5                	mov    %esp,%ebp
80105794:	83 ec 10             	sub    $0x10,%esp
  int n;

  for(n = 0; s[n]; n++)
80105797:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
8010579e:	eb 04                	jmp    801057a4 <strlen+0x17>
801057a0:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
801057a4:	8b 55 fc             	mov    -0x4(%ebp),%edx
801057a7:	8b 45 08             	mov    0x8(%ebp),%eax
801057aa:	01 d0                	add    %edx,%eax
801057ac:	0f b6 00             	movzbl (%eax),%eax
801057af:	84 c0                	test   %al,%al
801057b1:	75 ed                	jne    801057a0 <strlen+0x13>
    ;
  return n;
801057b3:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
801057b6:	c9                   	leave  
801057b7:	c3                   	ret    

801057b8 <swtch>:
# Save current register context in old
# and then load register context from new.

.globl swtch
swtch:
  movl 4(%esp), %eax
801057b8:	8b 44 24 04          	mov    0x4(%esp),%eax
  movl 8(%esp), %edx
801057bc:	8b 54 24 08          	mov    0x8(%esp),%edx

  # Save old callee-save registers
  pushl %ebp
801057c0:	55                   	push   %ebp
  pushl %ebx
801057c1:	53                   	push   %ebx
  pushl %esi
801057c2:	56                   	push   %esi
  pushl %edi
801057c3:	57                   	push   %edi

  # Switch stacks
  movl %esp, (%eax)
801057c4:	89 20                	mov    %esp,(%eax)
  movl %edx, %esp
801057c6:	89 d4                	mov    %edx,%esp

  # Load new callee-save registers
  popl %edi
801057c8:	5f                   	pop    %edi
  popl %esi
801057c9:	5e                   	pop    %esi
  popl %ebx
801057ca:	5b                   	pop    %ebx
  popl %ebp
801057cb:	5d                   	pop    %ebp
  ret
801057cc:	c3                   	ret    

801057cd <fetchint>:
// to a saved program counter, and then the first argument.

// Fetch the int at addr from the current process.
int
fetchint(uint addr, int *ip)
{
801057cd:	f3 0f 1e fb          	endbr32 
801057d1:	55                   	push   %ebp
801057d2:	89 e5                	mov    %esp,%ebp
  if(addr >= proc->sz || addr+4 > proc->sz)
801057d4:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801057da:	8b 00                	mov    (%eax),%eax
801057dc:	39 45 08             	cmp    %eax,0x8(%ebp)
801057df:	73 12                	jae    801057f3 <fetchint+0x26>
801057e1:	8b 45 08             	mov    0x8(%ebp),%eax
801057e4:	8d 50 04             	lea    0x4(%eax),%edx
801057e7:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801057ed:	8b 00                	mov    (%eax),%eax
801057ef:	39 c2                	cmp    %eax,%edx
801057f1:	76 07                	jbe    801057fa <fetchint+0x2d>
    return -1;
801057f3:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801057f8:	eb 0f                	jmp    80105809 <fetchint+0x3c>
  *ip = *(int*)(addr);
801057fa:	8b 45 08             	mov    0x8(%ebp),%eax
801057fd:	8b 10                	mov    (%eax),%edx
801057ff:	8b 45 0c             	mov    0xc(%ebp),%eax
80105802:	89 10                	mov    %edx,(%eax)
  return 0;
80105804:	b8 00 00 00 00       	mov    $0x0,%eax
}
80105809:	5d                   	pop    %ebp
8010580a:	c3                   	ret    

8010580b <fetchstr>:
// Fetch the nul-terminated string at addr from the current process.
// Doesn't actually copy the string - just sets *pp to point at it.
// Returns length of string, not including nul.
int
fetchstr(uint addr, char **pp)
{
8010580b:	f3 0f 1e fb          	endbr32 
8010580f:	55                   	push   %ebp
80105810:	89 e5                	mov    %esp,%ebp
80105812:	83 ec 10             	sub    $0x10,%esp
  char *s, *ep;

  if(addr >= proc->sz)
80105815:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
8010581b:	8b 00                	mov    (%eax),%eax
8010581d:	39 45 08             	cmp    %eax,0x8(%ebp)
80105820:	72 07                	jb     80105829 <fetchstr+0x1e>
    return -1;
80105822:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105827:	eb 46                	jmp    8010586f <fetchstr+0x64>
  *pp = (char*)addr;
80105829:	8b 55 08             	mov    0x8(%ebp),%edx
8010582c:	8b 45 0c             	mov    0xc(%ebp),%eax
8010582f:	89 10                	mov    %edx,(%eax)
  ep = (char*)proc->sz;
80105831:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80105837:	8b 00                	mov    (%eax),%eax
80105839:	89 45 f8             	mov    %eax,-0x8(%ebp)
  for(s = *pp; s < ep; s++)
8010583c:	8b 45 0c             	mov    0xc(%ebp),%eax
8010583f:	8b 00                	mov    (%eax),%eax
80105841:	89 45 fc             	mov    %eax,-0x4(%ebp)
80105844:	eb 1c                	jmp    80105862 <fetchstr+0x57>
    if(*s == 0)
80105846:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105849:	0f b6 00             	movzbl (%eax),%eax
8010584c:	84 c0                	test   %al,%al
8010584e:	75 0e                	jne    8010585e <fetchstr+0x53>
      return s - *pp;
80105850:	8b 45 0c             	mov    0xc(%ebp),%eax
80105853:	8b 00                	mov    (%eax),%eax
80105855:	8b 55 fc             	mov    -0x4(%ebp),%edx
80105858:	29 c2                	sub    %eax,%edx
8010585a:	89 d0                	mov    %edx,%eax
8010585c:	eb 11                	jmp    8010586f <fetchstr+0x64>
  for(s = *pp; s < ep; s++)
8010585e:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
80105862:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105865:	3b 45 f8             	cmp    -0x8(%ebp),%eax
80105868:	72 dc                	jb     80105846 <fetchstr+0x3b>
  return -1;
8010586a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
8010586f:	c9                   	leave  
80105870:	c3                   	ret    

80105871 <argint>:

// Fetch the nth 32-bit system call argument.
int
argint(int n, int *ip)
{
80105871:	f3 0f 1e fb          	endbr32 
80105875:	55                   	push   %ebp
80105876:	89 e5                	mov    %esp,%ebp
  return fetchint(proc->tf->esp + 4 + 4*n, ip);
80105878:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
8010587e:	8b 40 18             	mov    0x18(%eax),%eax
80105881:	8b 40 44             	mov    0x44(%eax),%eax
80105884:	8b 55 08             	mov    0x8(%ebp),%edx
80105887:	c1 e2 02             	shl    $0x2,%edx
8010588a:	01 d0                	add    %edx,%eax
8010588c:	83 c0 04             	add    $0x4,%eax
8010588f:	ff 75 0c             	pushl  0xc(%ebp)
80105892:	50                   	push   %eax
80105893:	e8 35 ff ff ff       	call   801057cd <fetchint>
80105898:	83 c4 08             	add    $0x8,%esp
}
8010589b:	c9                   	leave  
8010589c:	c3                   	ret    

8010589d <argptr>:
// Fetch the nth word-sized system call argument as a pointer
// to a block of memory of size n bytes.  Check that the pointer
// lies within the process address space.
int
argptr(int n, char **pp, int size)
{
8010589d:	f3 0f 1e fb          	endbr32 
801058a1:	55                   	push   %ebp
801058a2:	89 e5                	mov    %esp,%ebp
801058a4:	83 ec 10             	sub    $0x10,%esp
  int i;
  
  if(argint(n, &i) < 0)
801058a7:	8d 45 fc             	lea    -0x4(%ebp),%eax
801058aa:	50                   	push   %eax
801058ab:	ff 75 08             	pushl  0x8(%ebp)
801058ae:	e8 be ff ff ff       	call   80105871 <argint>
801058b3:	83 c4 08             	add    $0x8,%esp
801058b6:	85 c0                	test   %eax,%eax
801058b8:	79 07                	jns    801058c1 <argptr+0x24>
    return -1;
801058ba:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801058bf:	eb 3b                	jmp    801058fc <argptr+0x5f>
  if((uint)i >= proc->sz || (uint)i+size > proc->sz)
801058c1:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801058c7:	8b 00                	mov    (%eax),%eax
801058c9:	8b 55 fc             	mov    -0x4(%ebp),%edx
801058cc:	39 d0                	cmp    %edx,%eax
801058ce:	76 16                	jbe    801058e6 <argptr+0x49>
801058d0:	8b 45 fc             	mov    -0x4(%ebp),%eax
801058d3:	89 c2                	mov    %eax,%edx
801058d5:	8b 45 10             	mov    0x10(%ebp),%eax
801058d8:	01 c2                	add    %eax,%edx
801058da:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801058e0:	8b 00                	mov    (%eax),%eax
801058e2:	39 c2                	cmp    %eax,%edx
801058e4:	76 07                	jbe    801058ed <argptr+0x50>
    return -1;
801058e6:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801058eb:	eb 0f                	jmp    801058fc <argptr+0x5f>
  *pp = (char*)i;
801058ed:	8b 45 fc             	mov    -0x4(%ebp),%eax
801058f0:	89 c2                	mov    %eax,%edx
801058f2:	8b 45 0c             	mov    0xc(%ebp),%eax
801058f5:	89 10                	mov    %edx,(%eax)
  return 0;
801058f7:	b8 00 00 00 00       	mov    $0x0,%eax
}
801058fc:	c9                   	leave  
801058fd:	c3                   	ret    

801058fe <argstr>:
// Check that the pointer is valid and the string is nul-terminated.
// (There is no shared writable memory, so the string can't change
// between this check and being used by the kernel.)
int
argstr(int n, char **pp)
{
801058fe:	f3 0f 1e fb          	endbr32 
80105902:	55                   	push   %ebp
80105903:	89 e5                	mov    %esp,%ebp
80105905:	83 ec 10             	sub    $0x10,%esp
  int addr;
  if(argint(n, &addr) < 0)
80105908:	8d 45 fc             	lea    -0x4(%ebp),%eax
8010590b:	50                   	push   %eax
8010590c:	ff 75 08             	pushl  0x8(%ebp)
8010590f:	e8 5d ff ff ff       	call   80105871 <argint>
80105914:	83 c4 08             	add    $0x8,%esp
80105917:	85 c0                	test   %eax,%eax
80105919:	79 07                	jns    80105922 <argstr+0x24>
    return -1;
8010591b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105920:	eb 0f                	jmp    80105931 <argstr+0x33>
  return fetchstr(addr, pp);
80105922:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105925:	ff 75 0c             	pushl  0xc(%ebp)
80105928:	50                   	push   %eax
80105929:	e8 dd fe ff ff       	call   8010580b <fetchstr>
8010592e:	83 c4 08             	add    $0x8,%esp
}
80105931:	c9                   	leave  
80105932:	c3                   	ret    

80105933 <syscall>:
[SYS_set_page_allocator] sys_set_page_allocator,
};

void
syscall(void)
{
80105933:	f3 0f 1e fb          	endbr32 
80105937:	55                   	push   %ebp
80105938:	89 e5                	mov    %esp,%ebp
8010593a:	83 ec 18             	sub    $0x18,%esp
  int num;

  num = proc->tf->eax;
8010593d:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80105943:	8b 40 18             	mov    0x18(%eax),%eax
80105946:	8b 40 1c             	mov    0x1c(%eax),%eax
80105949:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
8010594c:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105950:	7e 32                	jle    80105984 <syscall+0x51>
80105952:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105955:	83 f8 18             	cmp    $0x18,%eax
80105958:	77 2a                	ja     80105984 <syscall+0x51>
8010595a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010595d:	8b 04 85 40 c0 10 80 	mov    -0x7fef3fc0(,%eax,4),%eax
80105964:	85 c0                	test   %eax,%eax
80105966:	74 1c                	je     80105984 <syscall+0x51>
    proc->tf->eax = syscalls[num]();
80105968:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010596b:	8b 04 85 40 c0 10 80 	mov    -0x7fef3fc0(,%eax,4),%eax
80105972:	ff d0                	call   *%eax
80105974:	89 c2                	mov    %eax,%edx
80105976:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
8010597c:	8b 40 18             	mov    0x18(%eax),%eax
8010597f:	89 50 1c             	mov    %edx,0x1c(%eax)
80105982:	eb 35                	jmp    801059b9 <syscall+0x86>
  } else {
    cprintf("%d %s: unknown sys call %d\n",
            proc->pid, proc->name, num);
80105984:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
8010598a:	8d 50 6c             	lea    0x6c(%eax),%edx
8010598d:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
    cprintf("%d %s: unknown sys call %d\n",
80105993:	8b 40 10             	mov    0x10(%eax),%eax
80105996:	ff 75 f4             	pushl  -0xc(%ebp)
80105999:	52                   	push   %edx
8010599a:	50                   	push   %eax
8010599b:	68 e0 8e 10 80       	push   $0x80108ee0
801059a0:	e8 39 aa ff ff       	call   801003de <cprintf>
801059a5:	83 c4 10             	add    $0x10,%esp
    proc->tf->eax = -1;
801059a8:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801059ae:	8b 40 18             	mov    0x18(%eax),%eax
801059b1:	c7 40 1c ff ff ff ff 	movl   $0xffffffff,0x1c(%eax)
  }
}
801059b8:	90                   	nop
801059b9:	90                   	nop
801059ba:	c9                   	leave  
801059bb:	c3                   	ret    

801059bc <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
801059bc:	f3 0f 1e fb          	endbr32 
801059c0:	55                   	push   %ebp
801059c1:	89 e5                	mov    %esp,%ebp
801059c3:	83 ec 18             	sub    $0x18,%esp
  int fd;
  struct file *f;

  if(argint(n, &fd) < 0)
801059c6:	83 ec 08             	sub    $0x8,%esp
801059c9:	8d 45 f0             	lea    -0x10(%ebp),%eax
801059cc:	50                   	push   %eax
801059cd:	ff 75 08             	pushl  0x8(%ebp)
801059d0:	e8 9c fe ff ff       	call   80105871 <argint>
801059d5:	83 c4 10             	add    $0x10,%esp
801059d8:	85 c0                	test   %eax,%eax
801059da:	79 07                	jns    801059e3 <argfd+0x27>
    return -1;
801059dc:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801059e1:	eb 50                	jmp    80105a33 <argfd+0x77>
  if(fd < 0 || fd >= NOFILE || (f=proc->ofile[fd]) == 0)
801059e3:	8b 45 f0             	mov    -0x10(%ebp),%eax
801059e6:	85 c0                	test   %eax,%eax
801059e8:	78 21                	js     80105a0b <argfd+0x4f>
801059ea:	8b 45 f0             	mov    -0x10(%ebp),%eax
801059ed:	83 f8 0f             	cmp    $0xf,%eax
801059f0:	7f 19                	jg     80105a0b <argfd+0x4f>
801059f2:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801059f8:	8b 55 f0             	mov    -0x10(%ebp),%edx
801059fb:	83 c2 08             	add    $0x8,%edx
801059fe:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80105a02:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105a05:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105a09:	75 07                	jne    80105a12 <argfd+0x56>
    return -1;
80105a0b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105a10:	eb 21                	jmp    80105a33 <argfd+0x77>
  if(pfd)
80105a12:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
80105a16:	74 08                	je     80105a20 <argfd+0x64>
    *pfd = fd;
80105a18:	8b 55 f0             	mov    -0x10(%ebp),%edx
80105a1b:	8b 45 0c             	mov    0xc(%ebp),%eax
80105a1e:	89 10                	mov    %edx,(%eax)
  if(pf)
80105a20:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80105a24:	74 08                	je     80105a2e <argfd+0x72>
    *pf = f;
80105a26:	8b 45 10             	mov    0x10(%ebp),%eax
80105a29:	8b 55 f4             	mov    -0xc(%ebp),%edx
80105a2c:	89 10                	mov    %edx,(%eax)
  return 0;
80105a2e:	b8 00 00 00 00       	mov    $0x0,%eax
}
80105a33:	c9                   	leave  
80105a34:	c3                   	ret    

80105a35 <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
80105a35:	f3 0f 1e fb          	endbr32 
80105a39:	55                   	push   %ebp
80105a3a:	89 e5                	mov    %esp,%ebp
80105a3c:	83 ec 10             	sub    $0x10,%esp
  int fd;

  for(fd = 0; fd < NOFILE; fd++){
80105a3f:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
80105a46:	eb 30                	jmp    80105a78 <fdalloc+0x43>
    if(proc->ofile[fd] == 0){
80105a48:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80105a4e:	8b 55 fc             	mov    -0x4(%ebp),%edx
80105a51:	83 c2 08             	add    $0x8,%edx
80105a54:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80105a58:	85 c0                	test   %eax,%eax
80105a5a:	75 18                	jne    80105a74 <fdalloc+0x3f>
      proc->ofile[fd] = f;
80105a5c:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80105a62:	8b 55 fc             	mov    -0x4(%ebp),%edx
80105a65:	8d 4a 08             	lea    0x8(%edx),%ecx
80105a68:	8b 55 08             	mov    0x8(%ebp),%edx
80105a6b:	89 54 88 08          	mov    %edx,0x8(%eax,%ecx,4)
      return fd;
80105a6f:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105a72:	eb 0f                	jmp    80105a83 <fdalloc+0x4e>
  for(fd = 0; fd < NOFILE; fd++){
80105a74:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
80105a78:	83 7d fc 0f          	cmpl   $0xf,-0x4(%ebp)
80105a7c:	7e ca                	jle    80105a48 <fdalloc+0x13>
    }
  }
  return -1;
80105a7e:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80105a83:	c9                   	leave  
80105a84:	c3                   	ret    

80105a85 <sys_dup>:

int
sys_dup(void)
{
80105a85:	f3 0f 1e fb          	endbr32 
80105a89:	55                   	push   %ebp
80105a8a:	89 e5                	mov    %esp,%ebp
80105a8c:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  int fd;
  
  if(argfd(0, 0, &f) < 0)
80105a8f:	83 ec 04             	sub    $0x4,%esp
80105a92:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105a95:	50                   	push   %eax
80105a96:	6a 00                	push   $0x0
80105a98:	6a 00                	push   $0x0
80105a9a:	e8 1d ff ff ff       	call   801059bc <argfd>
80105a9f:	83 c4 10             	add    $0x10,%esp
80105aa2:	85 c0                	test   %eax,%eax
80105aa4:	79 07                	jns    80105aad <sys_dup+0x28>
    return -1;
80105aa6:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105aab:	eb 31                	jmp    80105ade <sys_dup+0x59>
  if((fd=fdalloc(f)) < 0)
80105aad:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105ab0:	83 ec 0c             	sub    $0xc,%esp
80105ab3:	50                   	push   %eax
80105ab4:	e8 7c ff ff ff       	call   80105a35 <fdalloc>
80105ab9:	83 c4 10             	add    $0x10,%esp
80105abc:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105abf:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105ac3:	79 07                	jns    80105acc <sys_dup+0x47>
    return -1;
80105ac5:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105aca:	eb 12                	jmp    80105ade <sys_dup+0x59>
  filedup(f);
80105acc:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105acf:	83 ec 0c             	sub    $0xc,%esp
80105ad2:	50                   	push   %eax
80105ad3:	e8 97 b5 ff ff       	call   8010106f <filedup>
80105ad8:	83 c4 10             	add    $0x10,%esp
  return fd;
80105adb:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80105ade:	c9                   	leave  
80105adf:	c3                   	ret    

80105ae0 <sys_read>:

int
sys_read(void)
{
80105ae0:	f3 0f 1e fb          	endbr32 
80105ae4:	55                   	push   %ebp
80105ae5:	89 e5                	mov    %esp,%ebp
80105ae7:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  int n;
  char *p;

  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argptr(1, &p, n) < 0)
80105aea:	83 ec 04             	sub    $0x4,%esp
80105aed:	8d 45 f4             	lea    -0xc(%ebp),%eax
80105af0:	50                   	push   %eax
80105af1:	6a 00                	push   $0x0
80105af3:	6a 00                	push   $0x0
80105af5:	e8 c2 fe ff ff       	call   801059bc <argfd>
80105afa:	83 c4 10             	add    $0x10,%esp
80105afd:	85 c0                	test   %eax,%eax
80105aff:	78 2e                	js     80105b2f <sys_read+0x4f>
80105b01:	83 ec 08             	sub    $0x8,%esp
80105b04:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105b07:	50                   	push   %eax
80105b08:	6a 02                	push   $0x2
80105b0a:	e8 62 fd ff ff       	call   80105871 <argint>
80105b0f:	83 c4 10             	add    $0x10,%esp
80105b12:	85 c0                	test   %eax,%eax
80105b14:	78 19                	js     80105b2f <sys_read+0x4f>
80105b16:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105b19:	83 ec 04             	sub    $0x4,%esp
80105b1c:	50                   	push   %eax
80105b1d:	8d 45 ec             	lea    -0x14(%ebp),%eax
80105b20:	50                   	push   %eax
80105b21:	6a 01                	push   $0x1
80105b23:	e8 75 fd ff ff       	call   8010589d <argptr>
80105b28:	83 c4 10             	add    $0x10,%esp
80105b2b:	85 c0                	test   %eax,%eax
80105b2d:	79 07                	jns    80105b36 <sys_read+0x56>
    return -1;
80105b2f:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105b34:	eb 17                	jmp    80105b4d <sys_read+0x6d>
  return fileread(f, p, n);
80105b36:	8b 4d f0             	mov    -0x10(%ebp),%ecx
80105b39:	8b 55 ec             	mov    -0x14(%ebp),%edx
80105b3c:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105b3f:	83 ec 04             	sub    $0x4,%esp
80105b42:	51                   	push   %ecx
80105b43:	52                   	push   %edx
80105b44:	50                   	push   %eax
80105b45:	e8 c1 b6 ff ff       	call   8010120b <fileread>
80105b4a:	83 c4 10             	add    $0x10,%esp
}
80105b4d:	c9                   	leave  
80105b4e:	c3                   	ret    

80105b4f <sys_write>:

int
sys_write(void)
{
80105b4f:	f3 0f 1e fb          	endbr32 
80105b53:	55                   	push   %ebp
80105b54:	89 e5                	mov    %esp,%ebp
80105b56:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  int n;
  char *p;

  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argptr(1, &p, n) < 0)
80105b59:	83 ec 04             	sub    $0x4,%esp
80105b5c:	8d 45 f4             	lea    -0xc(%ebp),%eax
80105b5f:	50                   	push   %eax
80105b60:	6a 00                	push   $0x0
80105b62:	6a 00                	push   $0x0
80105b64:	e8 53 fe ff ff       	call   801059bc <argfd>
80105b69:	83 c4 10             	add    $0x10,%esp
80105b6c:	85 c0                	test   %eax,%eax
80105b6e:	78 2e                	js     80105b9e <sys_write+0x4f>
80105b70:	83 ec 08             	sub    $0x8,%esp
80105b73:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105b76:	50                   	push   %eax
80105b77:	6a 02                	push   $0x2
80105b79:	e8 f3 fc ff ff       	call   80105871 <argint>
80105b7e:	83 c4 10             	add    $0x10,%esp
80105b81:	85 c0                	test   %eax,%eax
80105b83:	78 19                	js     80105b9e <sys_write+0x4f>
80105b85:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105b88:	83 ec 04             	sub    $0x4,%esp
80105b8b:	50                   	push   %eax
80105b8c:	8d 45 ec             	lea    -0x14(%ebp),%eax
80105b8f:	50                   	push   %eax
80105b90:	6a 01                	push   $0x1
80105b92:	e8 06 fd ff ff       	call   8010589d <argptr>
80105b97:	83 c4 10             	add    $0x10,%esp
80105b9a:	85 c0                	test   %eax,%eax
80105b9c:	79 07                	jns    80105ba5 <sys_write+0x56>
    return -1;
80105b9e:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105ba3:	eb 17                	jmp    80105bbc <sys_write+0x6d>
  return filewrite(f, p, n);
80105ba5:	8b 4d f0             	mov    -0x10(%ebp),%ecx
80105ba8:	8b 55 ec             	mov    -0x14(%ebp),%edx
80105bab:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105bae:	83 ec 04             	sub    $0x4,%esp
80105bb1:	51                   	push   %ecx
80105bb2:	52                   	push   %edx
80105bb3:	50                   	push   %eax
80105bb4:	e8 0e b7 ff ff       	call   801012c7 <filewrite>
80105bb9:	83 c4 10             	add    $0x10,%esp
}
80105bbc:	c9                   	leave  
80105bbd:	c3                   	ret    

80105bbe <sys_close>:

int
sys_close(void)
{
80105bbe:	f3 0f 1e fb          	endbr32 
80105bc2:	55                   	push   %ebp
80105bc3:	89 e5                	mov    %esp,%ebp
80105bc5:	83 ec 18             	sub    $0x18,%esp
  int fd;
  struct file *f;
  
  if(argfd(0, &fd, &f) < 0)
80105bc8:	83 ec 04             	sub    $0x4,%esp
80105bcb:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105bce:	50                   	push   %eax
80105bcf:	8d 45 f4             	lea    -0xc(%ebp),%eax
80105bd2:	50                   	push   %eax
80105bd3:	6a 00                	push   $0x0
80105bd5:	e8 e2 fd ff ff       	call   801059bc <argfd>
80105bda:	83 c4 10             	add    $0x10,%esp
80105bdd:	85 c0                	test   %eax,%eax
80105bdf:	79 07                	jns    80105be8 <sys_close+0x2a>
    return -1;
80105be1:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105be6:	eb 28                	jmp    80105c10 <sys_close+0x52>
  proc->ofile[fd] = 0;
80105be8:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80105bee:	8b 55 f4             	mov    -0xc(%ebp),%edx
80105bf1:	83 c2 08             	add    $0x8,%edx
80105bf4:	c7 44 90 08 00 00 00 	movl   $0x0,0x8(%eax,%edx,4)
80105bfb:	00 
  fileclose(f);
80105bfc:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105bff:	83 ec 0c             	sub    $0xc,%esp
80105c02:	50                   	push   %eax
80105c03:	e8 bc b4 ff ff       	call   801010c4 <fileclose>
80105c08:	83 c4 10             	add    $0x10,%esp
  return 0;
80105c0b:	b8 00 00 00 00       	mov    $0x0,%eax
}
80105c10:	c9                   	leave  
80105c11:	c3                   	ret    

80105c12 <sys_fstat>:

int
sys_fstat(void)
{
80105c12:	f3 0f 1e fb          	endbr32 
80105c16:	55                   	push   %ebp
80105c17:	89 e5                	mov    %esp,%ebp
80105c19:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  struct stat *st;
  
  if(argfd(0, 0, &f) < 0 || argptr(1, (void*)&st, sizeof(*st)) < 0)
80105c1c:	83 ec 04             	sub    $0x4,%esp
80105c1f:	8d 45 f4             	lea    -0xc(%ebp),%eax
80105c22:	50                   	push   %eax
80105c23:	6a 00                	push   $0x0
80105c25:	6a 00                	push   $0x0
80105c27:	e8 90 fd ff ff       	call   801059bc <argfd>
80105c2c:	83 c4 10             	add    $0x10,%esp
80105c2f:	85 c0                	test   %eax,%eax
80105c31:	78 17                	js     80105c4a <sys_fstat+0x38>
80105c33:	83 ec 04             	sub    $0x4,%esp
80105c36:	6a 14                	push   $0x14
80105c38:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105c3b:	50                   	push   %eax
80105c3c:	6a 01                	push   $0x1
80105c3e:	e8 5a fc ff ff       	call   8010589d <argptr>
80105c43:	83 c4 10             	add    $0x10,%esp
80105c46:	85 c0                	test   %eax,%eax
80105c48:	79 07                	jns    80105c51 <sys_fstat+0x3f>
    return -1;
80105c4a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105c4f:	eb 13                	jmp    80105c64 <sys_fstat+0x52>
  return filestat(f, st);
80105c51:	8b 55 f0             	mov    -0x10(%ebp),%edx
80105c54:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105c57:	83 ec 08             	sub    $0x8,%esp
80105c5a:	52                   	push   %edx
80105c5b:	50                   	push   %eax
80105c5c:	e8 4f b5 ff ff       	call   801011b0 <filestat>
80105c61:	83 c4 10             	add    $0x10,%esp
}
80105c64:	c9                   	leave  
80105c65:	c3                   	ret    

80105c66 <sys_link>:

// Create the path new as a link to the same inode as old.
int
sys_link(void)
{
80105c66:	f3 0f 1e fb          	endbr32 
80105c6a:	55                   	push   %ebp
80105c6b:	89 e5                	mov    %esp,%ebp
80105c6d:	83 ec 28             	sub    $0x28,%esp
  char name[DIRSIZ], *new, *old;
  struct inode *dp, *ip;

  if(argstr(0, &old) < 0 || argstr(1, &new) < 0)
80105c70:	83 ec 08             	sub    $0x8,%esp
80105c73:	8d 45 d8             	lea    -0x28(%ebp),%eax
80105c76:	50                   	push   %eax
80105c77:	6a 00                	push   $0x0
80105c79:	e8 80 fc ff ff       	call   801058fe <argstr>
80105c7e:	83 c4 10             	add    $0x10,%esp
80105c81:	85 c0                	test   %eax,%eax
80105c83:	78 15                	js     80105c9a <sys_link+0x34>
80105c85:	83 ec 08             	sub    $0x8,%esp
80105c88:	8d 45 dc             	lea    -0x24(%ebp),%eax
80105c8b:	50                   	push   %eax
80105c8c:	6a 01                	push   $0x1
80105c8e:	e8 6b fc ff ff       	call   801058fe <argstr>
80105c93:	83 c4 10             	add    $0x10,%esp
80105c96:	85 c0                	test   %eax,%eax
80105c98:	79 0a                	jns    80105ca4 <sys_link+0x3e>
    return -1;
80105c9a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105c9f:	e9 68 01 00 00       	jmp    80105e0c <sys_link+0x1a6>

  begin_op();
80105ca4:	e8 0e da ff ff       	call   801036b7 <begin_op>
  if((ip = namei(old)) == 0){
80105ca9:	8b 45 d8             	mov    -0x28(%ebp),%eax
80105cac:	83 ec 0c             	sub    $0xc,%esp
80105caf:	50                   	push   %eax
80105cb0:	e8 45 c9 ff ff       	call   801025fa <namei>
80105cb5:	83 c4 10             	add    $0x10,%esp
80105cb8:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105cbb:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105cbf:	75 0f                	jne    80105cd0 <sys_link+0x6a>
    end_op();
80105cc1:	e8 81 da ff ff       	call   80103747 <end_op>
    return -1;
80105cc6:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105ccb:	e9 3c 01 00 00       	jmp    80105e0c <sys_link+0x1a6>
  }

  ilock(ip);
80105cd0:	83 ec 0c             	sub    $0xc,%esp
80105cd3:	ff 75 f4             	pushl  -0xc(%ebp)
80105cd6:	e8 36 bd ff ff       	call   80101a11 <ilock>
80105cdb:	83 c4 10             	add    $0x10,%esp
  if(ip->type == T_DIR){
80105cde:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105ce1:	0f b7 40 10          	movzwl 0x10(%eax),%eax
80105ce5:	66 83 f8 01          	cmp    $0x1,%ax
80105ce9:	75 1d                	jne    80105d08 <sys_link+0xa2>
    iunlockput(ip);
80105ceb:	83 ec 0c             	sub    $0xc,%esp
80105cee:	ff 75 f4             	pushl  -0xc(%ebp)
80105cf1:	e8 e7 bf ff ff       	call   80101cdd <iunlockput>
80105cf6:	83 c4 10             	add    $0x10,%esp
    end_op();
80105cf9:	e8 49 da ff ff       	call   80103747 <end_op>
    return -1;
80105cfe:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105d03:	e9 04 01 00 00       	jmp    80105e0c <sys_link+0x1a6>
  }

  ip->nlink++;
80105d08:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105d0b:	0f b7 40 16          	movzwl 0x16(%eax),%eax
80105d0f:	83 c0 01             	add    $0x1,%eax
80105d12:	89 c2                	mov    %eax,%edx
80105d14:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105d17:	66 89 50 16          	mov    %dx,0x16(%eax)
  iupdate(ip);
80105d1b:	83 ec 0c             	sub    $0xc,%esp
80105d1e:	ff 75 f4             	pushl  -0xc(%ebp)
80105d21:	e8 05 bb ff ff       	call   8010182b <iupdate>
80105d26:	83 c4 10             	add    $0x10,%esp
  iunlock(ip);
80105d29:	83 ec 0c             	sub    $0xc,%esp
80105d2c:	ff 75 f4             	pushl  -0xc(%ebp)
80105d2f:	e8 3f be ff ff       	call   80101b73 <iunlock>
80105d34:	83 c4 10             	add    $0x10,%esp

  if((dp = nameiparent(new, name)) == 0)
80105d37:	8b 45 dc             	mov    -0x24(%ebp),%eax
80105d3a:	83 ec 08             	sub    $0x8,%esp
80105d3d:	8d 55 e2             	lea    -0x1e(%ebp),%edx
80105d40:	52                   	push   %edx
80105d41:	50                   	push   %eax
80105d42:	e8 d3 c8 ff ff       	call   8010261a <nameiparent>
80105d47:	83 c4 10             	add    $0x10,%esp
80105d4a:	89 45 f0             	mov    %eax,-0x10(%ebp)
80105d4d:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105d51:	74 71                	je     80105dc4 <sys_link+0x15e>
    goto bad;
  ilock(dp);
80105d53:	83 ec 0c             	sub    $0xc,%esp
80105d56:	ff 75 f0             	pushl  -0x10(%ebp)
80105d59:	e8 b3 bc ff ff       	call   80101a11 <ilock>
80105d5e:	83 c4 10             	add    $0x10,%esp
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
80105d61:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105d64:	8b 10                	mov    (%eax),%edx
80105d66:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105d69:	8b 00                	mov    (%eax),%eax
80105d6b:	39 c2                	cmp    %eax,%edx
80105d6d:	75 1d                	jne    80105d8c <sys_link+0x126>
80105d6f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105d72:	8b 40 04             	mov    0x4(%eax),%eax
80105d75:	83 ec 04             	sub    $0x4,%esp
80105d78:	50                   	push   %eax
80105d79:	8d 45 e2             	lea    -0x1e(%ebp),%eax
80105d7c:	50                   	push   %eax
80105d7d:	ff 75 f0             	pushl  -0x10(%ebp)
80105d80:	e8 d1 c5 ff ff       	call   80102356 <dirlink>
80105d85:	83 c4 10             	add    $0x10,%esp
80105d88:	85 c0                	test   %eax,%eax
80105d8a:	79 10                	jns    80105d9c <sys_link+0x136>
    iunlockput(dp);
80105d8c:	83 ec 0c             	sub    $0xc,%esp
80105d8f:	ff 75 f0             	pushl  -0x10(%ebp)
80105d92:	e8 46 bf ff ff       	call   80101cdd <iunlockput>
80105d97:	83 c4 10             	add    $0x10,%esp
    goto bad;
80105d9a:	eb 29                	jmp    80105dc5 <sys_link+0x15f>
  }
  iunlockput(dp);
80105d9c:	83 ec 0c             	sub    $0xc,%esp
80105d9f:	ff 75 f0             	pushl  -0x10(%ebp)
80105da2:	e8 36 bf ff ff       	call   80101cdd <iunlockput>
80105da7:	83 c4 10             	add    $0x10,%esp
  iput(ip);
80105daa:	83 ec 0c             	sub    $0xc,%esp
80105dad:	ff 75 f4             	pushl  -0xc(%ebp)
80105db0:	e8 34 be ff ff       	call   80101be9 <iput>
80105db5:	83 c4 10             	add    $0x10,%esp

  end_op();
80105db8:	e8 8a d9 ff ff       	call   80103747 <end_op>

  return 0;
80105dbd:	b8 00 00 00 00       	mov    $0x0,%eax
80105dc2:	eb 48                	jmp    80105e0c <sys_link+0x1a6>
    goto bad;
80105dc4:	90                   	nop

bad:
  ilock(ip);
80105dc5:	83 ec 0c             	sub    $0xc,%esp
80105dc8:	ff 75 f4             	pushl  -0xc(%ebp)
80105dcb:	e8 41 bc ff ff       	call   80101a11 <ilock>
80105dd0:	83 c4 10             	add    $0x10,%esp
  ip->nlink--;
80105dd3:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105dd6:	0f b7 40 16          	movzwl 0x16(%eax),%eax
80105dda:	83 e8 01             	sub    $0x1,%eax
80105ddd:	89 c2                	mov    %eax,%edx
80105ddf:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105de2:	66 89 50 16          	mov    %dx,0x16(%eax)
  iupdate(ip);
80105de6:	83 ec 0c             	sub    $0xc,%esp
80105de9:	ff 75 f4             	pushl  -0xc(%ebp)
80105dec:	e8 3a ba ff ff       	call   8010182b <iupdate>
80105df1:	83 c4 10             	add    $0x10,%esp
  iunlockput(ip);
80105df4:	83 ec 0c             	sub    $0xc,%esp
80105df7:	ff 75 f4             	pushl  -0xc(%ebp)
80105dfa:	e8 de be ff ff       	call   80101cdd <iunlockput>
80105dff:	83 c4 10             	add    $0x10,%esp
  end_op();
80105e02:	e8 40 d9 ff ff       	call   80103747 <end_op>
  return -1;
80105e07:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80105e0c:	c9                   	leave  
80105e0d:	c3                   	ret    

80105e0e <isdirempty>:

// Is the directory dp empty except for "." and ".." ?
static int
isdirempty(struct inode *dp)
{
80105e0e:	f3 0f 1e fb          	endbr32 
80105e12:	55                   	push   %ebp
80105e13:	89 e5                	mov    %esp,%ebp
80105e15:	83 ec 28             	sub    $0x28,%esp
  int off;
  struct dirent de;

  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
80105e18:	c7 45 f4 20 00 00 00 	movl   $0x20,-0xc(%ebp)
80105e1f:	eb 40                	jmp    80105e61 <isdirempty+0x53>
    if(readi(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
80105e21:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105e24:	6a 10                	push   $0x10
80105e26:	50                   	push   %eax
80105e27:	8d 45 e4             	lea    -0x1c(%ebp),%eax
80105e2a:	50                   	push   %eax
80105e2b:	ff 75 08             	pushl  0x8(%ebp)
80105e2e:	e8 63 c1 ff ff       	call   80101f96 <readi>
80105e33:	83 c4 10             	add    $0x10,%esp
80105e36:	83 f8 10             	cmp    $0x10,%eax
80105e39:	74 0d                	je     80105e48 <isdirempty+0x3a>
      panic("isdirempty: readi");
80105e3b:	83 ec 0c             	sub    $0xc,%esp
80105e3e:	68 fc 8e 10 80       	push   $0x80108efc
80105e43:	e8 4f a7 ff ff       	call   80100597 <panic>
    if(de.inum != 0)
80105e48:	0f b7 45 e4          	movzwl -0x1c(%ebp),%eax
80105e4c:	66 85 c0             	test   %ax,%ax
80105e4f:	74 07                	je     80105e58 <isdirempty+0x4a>
      return 0;
80105e51:	b8 00 00 00 00       	mov    $0x0,%eax
80105e56:	eb 1b                	jmp    80105e73 <isdirempty+0x65>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
80105e58:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105e5b:	83 c0 10             	add    $0x10,%eax
80105e5e:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105e61:	8b 45 08             	mov    0x8(%ebp),%eax
80105e64:	8b 50 18             	mov    0x18(%eax),%edx
80105e67:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105e6a:	39 c2                	cmp    %eax,%edx
80105e6c:	77 b3                	ja     80105e21 <isdirempty+0x13>
  }
  return 1;
80105e6e:	b8 01 00 00 00       	mov    $0x1,%eax
}
80105e73:	c9                   	leave  
80105e74:	c3                   	ret    

80105e75 <sys_unlink>:

//PAGEBREAK!
int
sys_unlink(void)
{
80105e75:	f3 0f 1e fb          	endbr32 
80105e79:	55                   	push   %ebp
80105e7a:	89 e5                	mov    %esp,%ebp
80105e7c:	83 ec 38             	sub    $0x38,%esp
  struct inode *ip, *dp;
  struct dirent de;
  char name[DIRSIZ], *path;
  uint off;

  if(argstr(0, &path) < 0)
80105e7f:	83 ec 08             	sub    $0x8,%esp
80105e82:	8d 45 cc             	lea    -0x34(%ebp),%eax
80105e85:	50                   	push   %eax
80105e86:	6a 00                	push   $0x0
80105e88:	e8 71 fa ff ff       	call   801058fe <argstr>
80105e8d:	83 c4 10             	add    $0x10,%esp
80105e90:	85 c0                	test   %eax,%eax
80105e92:	79 0a                	jns    80105e9e <sys_unlink+0x29>
    return -1;
80105e94:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105e99:	e9 bf 01 00 00       	jmp    8010605d <sys_unlink+0x1e8>

  begin_op();
80105e9e:	e8 14 d8 ff ff       	call   801036b7 <begin_op>
  if((dp = nameiparent(path, name)) == 0){
80105ea3:	8b 45 cc             	mov    -0x34(%ebp),%eax
80105ea6:	83 ec 08             	sub    $0x8,%esp
80105ea9:	8d 55 d2             	lea    -0x2e(%ebp),%edx
80105eac:	52                   	push   %edx
80105ead:	50                   	push   %eax
80105eae:	e8 67 c7 ff ff       	call   8010261a <nameiparent>
80105eb3:	83 c4 10             	add    $0x10,%esp
80105eb6:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105eb9:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105ebd:	75 0f                	jne    80105ece <sys_unlink+0x59>
    end_op();
80105ebf:	e8 83 d8 ff ff       	call   80103747 <end_op>
    return -1;
80105ec4:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105ec9:	e9 8f 01 00 00       	jmp    8010605d <sys_unlink+0x1e8>
  }

  ilock(dp);
80105ece:	83 ec 0c             	sub    $0xc,%esp
80105ed1:	ff 75 f4             	pushl  -0xc(%ebp)
80105ed4:	e8 38 bb ff ff       	call   80101a11 <ilock>
80105ed9:	83 c4 10             	add    $0x10,%esp

  // Cannot unlink "." or "..".
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
80105edc:	83 ec 08             	sub    $0x8,%esp
80105edf:	68 0e 8f 10 80       	push   $0x80108f0e
80105ee4:	8d 45 d2             	lea    -0x2e(%ebp),%eax
80105ee7:	50                   	push   %eax
80105ee8:	e8 8c c3 ff ff       	call   80102279 <namecmp>
80105eed:	83 c4 10             	add    $0x10,%esp
80105ef0:	85 c0                	test   %eax,%eax
80105ef2:	0f 84 49 01 00 00    	je     80106041 <sys_unlink+0x1cc>
80105ef8:	83 ec 08             	sub    $0x8,%esp
80105efb:	68 10 8f 10 80       	push   $0x80108f10
80105f00:	8d 45 d2             	lea    -0x2e(%ebp),%eax
80105f03:	50                   	push   %eax
80105f04:	e8 70 c3 ff ff       	call   80102279 <namecmp>
80105f09:	83 c4 10             	add    $0x10,%esp
80105f0c:	85 c0                	test   %eax,%eax
80105f0e:	0f 84 2d 01 00 00    	je     80106041 <sys_unlink+0x1cc>
    goto bad;

  if((ip = dirlookup(dp, name, &off)) == 0)
80105f14:	83 ec 04             	sub    $0x4,%esp
80105f17:	8d 45 c8             	lea    -0x38(%ebp),%eax
80105f1a:	50                   	push   %eax
80105f1b:	8d 45 d2             	lea    -0x2e(%ebp),%eax
80105f1e:	50                   	push   %eax
80105f1f:	ff 75 f4             	pushl  -0xc(%ebp)
80105f22:	e8 71 c3 ff ff       	call   80102298 <dirlookup>
80105f27:	83 c4 10             	add    $0x10,%esp
80105f2a:	89 45 f0             	mov    %eax,-0x10(%ebp)
80105f2d:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105f31:	0f 84 0d 01 00 00    	je     80106044 <sys_unlink+0x1cf>
    goto bad;
  ilock(ip);
80105f37:	83 ec 0c             	sub    $0xc,%esp
80105f3a:	ff 75 f0             	pushl  -0x10(%ebp)
80105f3d:	e8 cf ba ff ff       	call   80101a11 <ilock>
80105f42:	83 c4 10             	add    $0x10,%esp

  if(ip->nlink < 1)
80105f45:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105f48:	0f b7 40 16          	movzwl 0x16(%eax),%eax
80105f4c:	66 85 c0             	test   %ax,%ax
80105f4f:	7f 0d                	jg     80105f5e <sys_unlink+0xe9>
    panic("unlink: nlink < 1");
80105f51:	83 ec 0c             	sub    $0xc,%esp
80105f54:	68 13 8f 10 80       	push   $0x80108f13
80105f59:	e8 39 a6 ff ff       	call   80100597 <panic>
  if(ip->type == T_DIR && !isdirempty(ip)){
80105f5e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105f61:	0f b7 40 10          	movzwl 0x10(%eax),%eax
80105f65:	66 83 f8 01          	cmp    $0x1,%ax
80105f69:	75 25                	jne    80105f90 <sys_unlink+0x11b>
80105f6b:	83 ec 0c             	sub    $0xc,%esp
80105f6e:	ff 75 f0             	pushl  -0x10(%ebp)
80105f71:	e8 98 fe ff ff       	call   80105e0e <isdirempty>
80105f76:	83 c4 10             	add    $0x10,%esp
80105f79:	85 c0                	test   %eax,%eax
80105f7b:	75 13                	jne    80105f90 <sys_unlink+0x11b>
    iunlockput(ip);
80105f7d:	83 ec 0c             	sub    $0xc,%esp
80105f80:	ff 75 f0             	pushl  -0x10(%ebp)
80105f83:	e8 55 bd ff ff       	call   80101cdd <iunlockput>
80105f88:	83 c4 10             	add    $0x10,%esp
    goto bad;
80105f8b:	e9 b5 00 00 00       	jmp    80106045 <sys_unlink+0x1d0>
  }

  memset(&de, 0, sizeof(de));
80105f90:	83 ec 04             	sub    $0x4,%esp
80105f93:	6a 10                	push   $0x10
80105f95:	6a 00                	push   $0x0
80105f97:	8d 45 e0             	lea    -0x20(%ebp),%eax
80105f9a:	50                   	push   %eax
80105f9b:	e8 84 f5 ff ff       	call   80105524 <memset>
80105fa0:	83 c4 10             	add    $0x10,%esp
  if(writei(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
80105fa3:	8b 45 c8             	mov    -0x38(%ebp),%eax
80105fa6:	6a 10                	push   $0x10
80105fa8:	50                   	push   %eax
80105fa9:	8d 45 e0             	lea    -0x20(%ebp),%eax
80105fac:	50                   	push   %eax
80105fad:	ff 75 f4             	pushl  -0xc(%ebp)
80105fb0:	e8 3a c1 ff ff       	call   801020ef <writei>
80105fb5:	83 c4 10             	add    $0x10,%esp
80105fb8:	83 f8 10             	cmp    $0x10,%eax
80105fbb:	74 0d                	je     80105fca <sys_unlink+0x155>
    panic("unlink: writei");
80105fbd:	83 ec 0c             	sub    $0xc,%esp
80105fc0:	68 25 8f 10 80       	push   $0x80108f25
80105fc5:	e8 cd a5 ff ff       	call   80100597 <panic>
  if(ip->type == T_DIR){
80105fca:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105fcd:	0f b7 40 10          	movzwl 0x10(%eax),%eax
80105fd1:	66 83 f8 01          	cmp    $0x1,%ax
80105fd5:	75 21                	jne    80105ff8 <sys_unlink+0x183>
    dp->nlink--;
80105fd7:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105fda:	0f b7 40 16          	movzwl 0x16(%eax),%eax
80105fde:	83 e8 01             	sub    $0x1,%eax
80105fe1:	89 c2                	mov    %eax,%edx
80105fe3:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105fe6:	66 89 50 16          	mov    %dx,0x16(%eax)
    iupdate(dp);
80105fea:	83 ec 0c             	sub    $0xc,%esp
80105fed:	ff 75 f4             	pushl  -0xc(%ebp)
80105ff0:	e8 36 b8 ff ff       	call   8010182b <iupdate>
80105ff5:	83 c4 10             	add    $0x10,%esp
  }
  iunlockput(dp);
80105ff8:	83 ec 0c             	sub    $0xc,%esp
80105ffb:	ff 75 f4             	pushl  -0xc(%ebp)
80105ffe:	e8 da bc ff ff       	call   80101cdd <iunlockput>
80106003:	83 c4 10             	add    $0x10,%esp

  ip->nlink--;
80106006:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106009:	0f b7 40 16          	movzwl 0x16(%eax),%eax
8010600d:	83 e8 01             	sub    $0x1,%eax
80106010:	89 c2                	mov    %eax,%edx
80106012:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106015:	66 89 50 16          	mov    %dx,0x16(%eax)
  iupdate(ip);
80106019:	83 ec 0c             	sub    $0xc,%esp
8010601c:	ff 75 f0             	pushl  -0x10(%ebp)
8010601f:	e8 07 b8 ff ff       	call   8010182b <iupdate>
80106024:	83 c4 10             	add    $0x10,%esp
  iunlockput(ip);
80106027:	83 ec 0c             	sub    $0xc,%esp
8010602a:	ff 75 f0             	pushl  -0x10(%ebp)
8010602d:	e8 ab bc ff ff       	call   80101cdd <iunlockput>
80106032:	83 c4 10             	add    $0x10,%esp

  end_op();
80106035:	e8 0d d7 ff ff       	call   80103747 <end_op>

  return 0;
8010603a:	b8 00 00 00 00       	mov    $0x0,%eax
8010603f:	eb 1c                	jmp    8010605d <sys_unlink+0x1e8>
    goto bad;
80106041:	90                   	nop
80106042:	eb 01                	jmp    80106045 <sys_unlink+0x1d0>
    goto bad;
80106044:	90                   	nop

bad:
  iunlockput(dp);
80106045:	83 ec 0c             	sub    $0xc,%esp
80106048:	ff 75 f4             	pushl  -0xc(%ebp)
8010604b:	e8 8d bc ff ff       	call   80101cdd <iunlockput>
80106050:	83 c4 10             	add    $0x10,%esp
  end_op();
80106053:	e8 ef d6 ff ff       	call   80103747 <end_op>
  return -1;
80106058:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
8010605d:	c9                   	leave  
8010605e:	c3                   	ret    

8010605f <create>:

static struct inode*
create(char *path, short type, short major, short minor)
{
8010605f:	f3 0f 1e fb          	endbr32 
80106063:	55                   	push   %ebp
80106064:	89 e5                	mov    %esp,%ebp
80106066:	83 ec 38             	sub    $0x38,%esp
80106069:	8b 4d 0c             	mov    0xc(%ebp),%ecx
8010606c:	8b 55 10             	mov    0x10(%ebp),%edx
8010606f:	8b 45 14             	mov    0x14(%ebp),%eax
80106072:	66 89 4d d4          	mov    %cx,-0x2c(%ebp)
80106076:	66 89 55 d0          	mov    %dx,-0x30(%ebp)
8010607a:	66 89 45 cc          	mov    %ax,-0x34(%ebp)
  uint off;
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
8010607e:	83 ec 08             	sub    $0x8,%esp
80106081:	8d 45 de             	lea    -0x22(%ebp),%eax
80106084:	50                   	push   %eax
80106085:	ff 75 08             	pushl  0x8(%ebp)
80106088:	e8 8d c5 ff ff       	call   8010261a <nameiparent>
8010608d:	83 c4 10             	add    $0x10,%esp
80106090:	89 45 f4             	mov    %eax,-0xc(%ebp)
80106093:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80106097:	75 0a                	jne    801060a3 <create+0x44>
    return 0;
80106099:	b8 00 00 00 00       	mov    $0x0,%eax
8010609e:	e9 90 01 00 00       	jmp    80106233 <create+0x1d4>
  ilock(dp);
801060a3:	83 ec 0c             	sub    $0xc,%esp
801060a6:	ff 75 f4             	pushl  -0xc(%ebp)
801060a9:	e8 63 b9 ff ff       	call   80101a11 <ilock>
801060ae:	83 c4 10             	add    $0x10,%esp

  if((ip = dirlookup(dp, name, &off)) != 0){
801060b1:	83 ec 04             	sub    $0x4,%esp
801060b4:	8d 45 ec             	lea    -0x14(%ebp),%eax
801060b7:	50                   	push   %eax
801060b8:	8d 45 de             	lea    -0x22(%ebp),%eax
801060bb:	50                   	push   %eax
801060bc:	ff 75 f4             	pushl  -0xc(%ebp)
801060bf:	e8 d4 c1 ff ff       	call   80102298 <dirlookup>
801060c4:	83 c4 10             	add    $0x10,%esp
801060c7:	89 45 f0             	mov    %eax,-0x10(%ebp)
801060ca:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801060ce:	74 50                	je     80106120 <create+0xc1>
    iunlockput(dp);
801060d0:	83 ec 0c             	sub    $0xc,%esp
801060d3:	ff 75 f4             	pushl  -0xc(%ebp)
801060d6:	e8 02 bc ff ff       	call   80101cdd <iunlockput>
801060db:	83 c4 10             	add    $0x10,%esp
    ilock(ip);
801060de:	83 ec 0c             	sub    $0xc,%esp
801060e1:	ff 75 f0             	pushl  -0x10(%ebp)
801060e4:	e8 28 b9 ff ff       	call   80101a11 <ilock>
801060e9:	83 c4 10             	add    $0x10,%esp
    if(type == T_FILE && ip->type == T_FILE)
801060ec:	66 83 7d d4 02       	cmpw   $0x2,-0x2c(%ebp)
801060f1:	75 15                	jne    80106108 <create+0xa9>
801060f3:	8b 45 f0             	mov    -0x10(%ebp),%eax
801060f6:	0f b7 40 10          	movzwl 0x10(%eax),%eax
801060fa:	66 83 f8 02          	cmp    $0x2,%ax
801060fe:	75 08                	jne    80106108 <create+0xa9>
      return ip;
80106100:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106103:	e9 2b 01 00 00       	jmp    80106233 <create+0x1d4>
    iunlockput(ip);
80106108:	83 ec 0c             	sub    $0xc,%esp
8010610b:	ff 75 f0             	pushl  -0x10(%ebp)
8010610e:	e8 ca bb ff ff       	call   80101cdd <iunlockput>
80106113:	83 c4 10             	add    $0x10,%esp
    return 0;
80106116:	b8 00 00 00 00       	mov    $0x0,%eax
8010611b:	e9 13 01 00 00       	jmp    80106233 <create+0x1d4>
  }

  if((ip = ialloc(dp->dev, type)) == 0)
80106120:	0f bf 55 d4          	movswl -0x2c(%ebp),%edx
80106124:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106127:	8b 00                	mov    (%eax),%eax
80106129:	83 ec 08             	sub    $0x8,%esp
8010612c:	52                   	push   %edx
8010612d:	50                   	push   %eax
8010612e:	e8 1d b6 ff ff       	call   80101750 <ialloc>
80106133:	83 c4 10             	add    $0x10,%esp
80106136:	89 45 f0             	mov    %eax,-0x10(%ebp)
80106139:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
8010613d:	75 0d                	jne    8010614c <create+0xed>
    panic("create: ialloc");
8010613f:	83 ec 0c             	sub    $0xc,%esp
80106142:	68 34 8f 10 80       	push   $0x80108f34
80106147:	e8 4b a4 ff ff       	call   80100597 <panic>

  ilock(ip);
8010614c:	83 ec 0c             	sub    $0xc,%esp
8010614f:	ff 75 f0             	pushl  -0x10(%ebp)
80106152:	e8 ba b8 ff ff       	call   80101a11 <ilock>
80106157:	83 c4 10             	add    $0x10,%esp
  ip->major = major;
8010615a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010615d:	0f b7 55 d0          	movzwl -0x30(%ebp),%edx
80106161:	66 89 50 12          	mov    %dx,0x12(%eax)
  ip->minor = minor;
80106165:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106168:	0f b7 55 cc          	movzwl -0x34(%ebp),%edx
8010616c:	66 89 50 14          	mov    %dx,0x14(%eax)
  ip->nlink = 1;
80106170:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106173:	66 c7 40 16 01 00    	movw   $0x1,0x16(%eax)
  iupdate(ip);
80106179:	83 ec 0c             	sub    $0xc,%esp
8010617c:	ff 75 f0             	pushl  -0x10(%ebp)
8010617f:	e8 a7 b6 ff ff       	call   8010182b <iupdate>
80106184:	83 c4 10             	add    $0x10,%esp

  if(type == T_DIR){  // Create . and .. entries.
80106187:	66 83 7d d4 01       	cmpw   $0x1,-0x2c(%ebp)
8010618c:	75 6a                	jne    801061f8 <create+0x199>
    dp->nlink++;  // for ".."
8010618e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106191:	0f b7 40 16          	movzwl 0x16(%eax),%eax
80106195:	83 c0 01             	add    $0x1,%eax
80106198:	89 c2                	mov    %eax,%edx
8010619a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010619d:	66 89 50 16          	mov    %dx,0x16(%eax)
    iupdate(dp);
801061a1:	83 ec 0c             	sub    $0xc,%esp
801061a4:	ff 75 f4             	pushl  -0xc(%ebp)
801061a7:	e8 7f b6 ff ff       	call   8010182b <iupdate>
801061ac:	83 c4 10             	add    $0x10,%esp
    // No ip->nlink++ for ".": avoid cyclic ref count.
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
801061af:	8b 45 f0             	mov    -0x10(%ebp),%eax
801061b2:	8b 40 04             	mov    0x4(%eax),%eax
801061b5:	83 ec 04             	sub    $0x4,%esp
801061b8:	50                   	push   %eax
801061b9:	68 0e 8f 10 80       	push   $0x80108f0e
801061be:	ff 75 f0             	pushl  -0x10(%ebp)
801061c1:	e8 90 c1 ff ff       	call   80102356 <dirlink>
801061c6:	83 c4 10             	add    $0x10,%esp
801061c9:	85 c0                	test   %eax,%eax
801061cb:	78 1e                	js     801061eb <create+0x18c>
801061cd:	8b 45 f4             	mov    -0xc(%ebp),%eax
801061d0:	8b 40 04             	mov    0x4(%eax),%eax
801061d3:	83 ec 04             	sub    $0x4,%esp
801061d6:	50                   	push   %eax
801061d7:	68 10 8f 10 80       	push   $0x80108f10
801061dc:	ff 75 f0             	pushl  -0x10(%ebp)
801061df:	e8 72 c1 ff ff       	call   80102356 <dirlink>
801061e4:	83 c4 10             	add    $0x10,%esp
801061e7:	85 c0                	test   %eax,%eax
801061e9:	79 0d                	jns    801061f8 <create+0x199>
      panic("create dots");
801061eb:	83 ec 0c             	sub    $0xc,%esp
801061ee:	68 43 8f 10 80       	push   $0x80108f43
801061f3:	e8 9f a3 ff ff       	call   80100597 <panic>
  }

  if(dirlink(dp, name, ip->inum) < 0)
801061f8:	8b 45 f0             	mov    -0x10(%ebp),%eax
801061fb:	8b 40 04             	mov    0x4(%eax),%eax
801061fe:	83 ec 04             	sub    $0x4,%esp
80106201:	50                   	push   %eax
80106202:	8d 45 de             	lea    -0x22(%ebp),%eax
80106205:	50                   	push   %eax
80106206:	ff 75 f4             	pushl  -0xc(%ebp)
80106209:	e8 48 c1 ff ff       	call   80102356 <dirlink>
8010620e:	83 c4 10             	add    $0x10,%esp
80106211:	85 c0                	test   %eax,%eax
80106213:	79 0d                	jns    80106222 <create+0x1c3>
    panic("create: dirlink");
80106215:	83 ec 0c             	sub    $0xc,%esp
80106218:	68 4f 8f 10 80       	push   $0x80108f4f
8010621d:	e8 75 a3 ff ff       	call   80100597 <panic>

  iunlockput(dp);
80106222:	83 ec 0c             	sub    $0xc,%esp
80106225:	ff 75 f4             	pushl  -0xc(%ebp)
80106228:	e8 b0 ba ff ff       	call   80101cdd <iunlockput>
8010622d:	83 c4 10             	add    $0x10,%esp

  return ip;
80106230:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
80106233:	c9                   	leave  
80106234:	c3                   	ret    

80106235 <sys_open>:

int
sys_open(void)
{
80106235:	f3 0f 1e fb          	endbr32 
80106239:	55                   	push   %ebp
8010623a:	89 e5                	mov    %esp,%ebp
8010623c:	83 ec 28             	sub    $0x28,%esp
  char *path;
  int fd, omode;
  struct file *f;
  struct inode *ip;

  if(argstr(0, &path) < 0 || argint(1, &omode) < 0)
8010623f:	83 ec 08             	sub    $0x8,%esp
80106242:	8d 45 e8             	lea    -0x18(%ebp),%eax
80106245:	50                   	push   %eax
80106246:	6a 00                	push   $0x0
80106248:	e8 b1 f6 ff ff       	call   801058fe <argstr>
8010624d:	83 c4 10             	add    $0x10,%esp
80106250:	85 c0                	test   %eax,%eax
80106252:	78 15                	js     80106269 <sys_open+0x34>
80106254:	83 ec 08             	sub    $0x8,%esp
80106257:	8d 45 e4             	lea    -0x1c(%ebp),%eax
8010625a:	50                   	push   %eax
8010625b:	6a 01                	push   $0x1
8010625d:	e8 0f f6 ff ff       	call   80105871 <argint>
80106262:	83 c4 10             	add    $0x10,%esp
80106265:	85 c0                	test   %eax,%eax
80106267:	79 0a                	jns    80106273 <sys_open+0x3e>
    return -1;
80106269:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010626e:	e9 61 01 00 00       	jmp    801063d4 <sys_open+0x19f>

  begin_op();
80106273:	e8 3f d4 ff ff       	call   801036b7 <begin_op>

  if(omode & O_CREATE){
80106278:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010627b:	25 00 02 00 00       	and    $0x200,%eax
80106280:	85 c0                	test   %eax,%eax
80106282:	74 2a                	je     801062ae <sys_open+0x79>
    ip = create(path, T_FILE, 0, 0);
80106284:	8b 45 e8             	mov    -0x18(%ebp),%eax
80106287:	6a 00                	push   $0x0
80106289:	6a 00                	push   $0x0
8010628b:	6a 02                	push   $0x2
8010628d:	50                   	push   %eax
8010628e:	e8 cc fd ff ff       	call   8010605f <create>
80106293:	83 c4 10             	add    $0x10,%esp
80106296:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(ip == 0){
80106299:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010629d:	75 75                	jne    80106314 <sys_open+0xdf>
      end_op();
8010629f:	e8 a3 d4 ff ff       	call   80103747 <end_op>
      return -1;
801062a4:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801062a9:	e9 26 01 00 00       	jmp    801063d4 <sys_open+0x19f>
    }
  } else {
    if((ip = namei(path)) == 0){
801062ae:	8b 45 e8             	mov    -0x18(%ebp),%eax
801062b1:	83 ec 0c             	sub    $0xc,%esp
801062b4:	50                   	push   %eax
801062b5:	e8 40 c3 ff ff       	call   801025fa <namei>
801062ba:	83 c4 10             	add    $0x10,%esp
801062bd:	89 45 f4             	mov    %eax,-0xc(%ebp)
801062c0:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801062c4:	75 0f                	jne    801062d5 <sys_open+0xa0>
      end_op();
801062c6:	e8 7c d4 ff ff       	call   80103747 <end_op>
      return -1;
801062cb:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801062d0:	e9 ff 00 00 00       	jmp    801063d4 <sys_open+0x19f>
    }
    ilock(ip);
801062d5:	83 ec 0c             	sub    $0xc,%esp
801062d8:	ff 75 f4             	pushl  -0xc(%ebp)
801062db:	e8 31 b7 ff ff       	call   80101a11 <ilock>
801062e0:	83 c4 10             	add    $0x10,%esp
    if(ip->type == T_DIR && omode != O_RDONLY){
801062e3:	8b 45 f4             	mov    -0xc(%ebp),%eax
801062e6:	0f b7 40 10          	movzwl 0x10(%eax),%eax
801062ea:	66 83 f8 01          	cmp    $0x1,%ax
801062ee:	75 24                	jne    80106314 <sys_open+0xdf>
801062f0:	8b 45 e4             	mov    -0x1c(%ebp),%eax
801062f3:	85 c0                	test   %eax,%eax
801062f5:	74 1d                	je     80106314 <sys_open+0xdf>
      iunlockput(ip);
801062f7:	83 ec 0c             	sub    $0xc,%esp
801062fa:	ff 75 f4             	pushl  -0xc(%ebp)
801062fd:	e8 db b9 ff ff       	call   80101cdd <iunlockput>
80106302:	83 c4 10             	add    $0x10,%esp
      end_op();
80106305:	e8 3d d4 ff ff       	call   80103747 <end_op>
      return -1;
8010630a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010630f:	e9 c0 00 00 00       	jmp    801063d4 <sys_open+0x19f>
    }
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
80106314:	e8 e5 ac ff ff       	call   80100ffe <filealloc>
80106319:	89 45 f0             	mov    %eax,-0x10(%ebp)
8010631c:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80106320:	74 17                	je     80106339 <sys_open+0x104>
80106322:	83 ec 0c             	sub    $0xc,%esp
80106325:	ff 75 f0             	pushl  -0x10(%ebp)
80106328:	e8 08 f7 ff ff       	call   80105a35 <fdalloc>
8010632d:	83 c4 10             	add    $0x10,%esp
80106330:	89 45 ec             	mov    %eax,-0x14(%ebp)
80106333:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80106337:	79 2e                	jns    80106367 <sys_open+0x132>
    if(f)
80106339:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
8010633d:	74 0e                	je     8010634d <sys_open+0x118>
      fileclose(f);
8010633f:	83 ec 0c             	sub    $0xc,%esp
80106342:	ff 75 f0             	pushl  -0x10(%ebp)
80106345:	e8 7a ad ff ff       	call   801010c4 <fileclose>
8010634a:	83 c4 10             	add    $0x10,%esp
    iunlockput(ip);
8010634d:	83 ec 0c             	sub    $0xc,%esp
80106350:	ff 75 f4             	pushl  -0xc(%ebp)
80106353:	e8 85 b9 ff ff       	call   80101cdd <iunlockput>
80106358:	83 c4 10             	add    $0x10,%esp
    end_op();
8010635b:	e8 e7 d3 ff ff       	call   80103747 <end_op>
    return -1;
80106360:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106365:	eb 6d                	jmp    801063d4 <sys_open+0x19f>
  }
  iunlock(ip);
80106367:	83 ec 0c             	sub    $0xc,%esp
8010636a:	ff 75 f4             	pushl  -0xc(%ebp)
8010636d:	e8 01 b8 ff ff       	call   80101b73 <iunlock>
80106372:	83 c4 10             	add    $0x10,%esp
  end_op();
80106375:	e8 cd d3 ff ff       	call   80103747 <end_op>

  f->type = FD_INODE;
8010637a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010637d:	c7 00 02 00 00 00    	movl   $0x2,(%eax)
  f->ip = ip;
80106383:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106386:	8b 55 f4             	mov    -0xc(%ebp),%edx
80106389:	89 50 10             	mov    %edx,0x10(%eax)
  f->off = 0;
8010638c:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010638f:	c7 40 14 00 00 00 00 	movl   $0x0,0x14(%eax)
  f->readable = !(omode & O_WRONLY);
80106396:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80106399:	83 e0 01             	and    $0x1,%eax
8010639c:	85 c0                	test   %eax,%eax
8010639e:	0f 94 c0             	sete   %al
801063a1:	89 c2                	mov    %eax,%edx
801063a3:	8b 45 f0             	mov    -0x10(%ebp),%eax
801063a6:	88 50 08             	mov    %dl,0x8(%eax)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
801063a9:	8b 45 e4             	mov    -0x1c(%ebp),%eax
801063ac:	83 e0 01             	and    $0x1,%eax
801063af:	85 c0                	test   %eax,%eax
801063b1:	75 0a                	jne    801063bd <sys_open+0x188>
801063b3:	8b 45 e4             	mov    -0x1c(%ebp),%eax
801063b6:	83 e0 02             	and    $0x2,%eax
801063b9:	85 c0                	test   %eax,%eax
801063bb:	74 07                	je     801063c4 <sys_open+0x18f>
801063bd:	b8 01 00 00 00       	mov    $0x1,%eax
801063c2:	eb 05                	jmp    801063c9 <sys_open+0x194>
801063c4:	b8 00 00 00 00       	mov    $0x0,%eax
801063c9:	89 c2                	mov    %eax,%edx
801063cb:	8b 45 f0             	mov    -0x10(%ebp),%eax
801063ce:	88 50 09             	mov    %dl,0x9(%eax)
  return fd;
801063d1:	8b 45 ec             	mov    -0x14(%ebp),%eax
}
801063d4:	c9                   	leave  
801063d5:	c3                   	ret    

801063d6 <sys_mkdir>:

int
sys_mkdir(void)
{
801063d6:	f3 0f 1e fb          	endbr32 
801063da:	55                   	push   %ebp
801063db:	89 e5                	mov    %esp,%ebp
801063dd:	83 ec 18             	sub    $0x18,%esp
  char *path;
  struct inode *ip;

  begin_op();
801063e0:	e8 d2 d2 ff ff       	call   801036b7 <begin_op>
  if(argstr(0, &path) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
801063e5:	83 ec 08             	sub    $0x8,%esp
801063e8:	8d 45 f0             	lea    -0x10(%ebp),%eax
801063eb:	50                   	push   %eax
801063ec:	6a 00                	push   $0x0
801063ee:	e8 0b f5 ff ff       	call   801058fe <argstr>
801063f3:	83 c4 10             	add    $0x10,%esp
801063f6:	85 c0                	test   %eax,%eax
801063f8:	78 1b                	js     80106415 <sys_mkdir+0x3f>
801063fa:	8b 45 f0             	mov    -0x10(%ebp),%eax
801063fd:	6a 00                	push   $0x0
801063ff:	6a 00                	push   $0x0
80106401:	6a 01                	push   $0x1
80106403:	50                   	push   %eax
80106404:	e8 56 fc ff ff       	call   8010605f <create>
80106409:	83 c4 10             	add    $0x10,%esp
8010640c:	89 45 f4             	mov    %eax,-0xc(%ebp)
8010640f:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80106413:	75 0c                	jne    80106421 <sys_mkdir+0x4b>
    end_op();
80106415:	e8 2d d3 ff ff       	call   80103747 <end_op>
    return -1;
8010641a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010641f:	eb 18                	jmp    80106439 <sys_mkdir+0x63>
  }
  iunlockput(ip);
80106421:	83 ec 0c             	sub    $0xc,%esp
80106424:	ff 75 f4             	pushl  -0xc(%ebp)
80106427:	e8 b1 b8 ff ff       	call   80101cdd <iunlockput>
8010642c:	83 c4 10             	add    $0x10,%esp
  end_op();
8010642f:	e8 13 d3 ff ff       	call   80103747 <end_op>
  return 0;
80106434:	b8 00 00 00 00       	mov    $0x0,%eax
}
80106439:	c9                   	leave  
8010643a:	c3                   	ret    

8010643b <sys_mknod>:

int
sys_mknod(void)
{
8010643b:	f3 0f 1e fb          	endbr32 
8010643f:	55                   	push   %ebp
80106440:	89 e5                	mov    %esp,%ebp
80106442:	83 ec 28             	sub    $0x28,%esp
  struct inode *ip;
  char *path;
  int len;
  int major, minor;
  
  begin_op();
80106445:	e8 6d d2 ff ff       	call   801036b7 <begin_op>
  if((len=argstr(0, &path)) < 0 ||
8010644a:	83 ec 08             	sub    $0x8,%esp
8010644d:	8d 45 ec             	lea    -0x14(%ebp),%eax
80106450:	50                   	push   %eax
80106451:	6a 00                	push   $0x0
80106453:	e8 a6 f4 ff ff       	call   801058fe <argstr>
80106458:	83 c4 10             	add    $0x10,%esp
8010645b:	89 45 f4             	mov    %eax,-0xc(%ebp)
8010645e:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80106462:	78 4f                	js     801064b3 <sys_mknod+0x78>
     argint(1, &major) < 0 ||
80106464:	83 ec 08             	sub    $0x8,%esp
80106467:	8d 45 e8             	lea    -0x18(%ebp),%eax
8010646a:	50                   	push   %eax
8010646b:	6a 01                	push   $0x1
8010646d:	e8 ff f3 ff ff       	call   80105871 <argint>
80106472:	83 c4 10             	add    $0x10,%esp
  if((len=argstr(0, &path)) < 0 ||
80106475:	85 c0                	test   %eax,%eax
80106477:	78 3a                	js     801064b3 <sys_mknod+0x78>
     argint(2, &minor) < 0 ||
80106479:	83 ec 08             	sub    $0x8,%esp
8010647c:	8d 45 e4             	lea    -0x1c(%ebp),%eax
8010647f:	50                   	push   %eax
80106480:	6a 02                	push   $0x2
80106482:	e8 ea f3 ff ff       	call   80105871 <argint>
80106487:	83 c4 10             	add    $0x10,%esp
     argint(1, &major) < 0 ||
8010648a:	85 c0                	test   %eax,%eax
8010648c:	78 25                	js     801064b3 <sys_mknod+0x78>
     (ip = create(path, T_DEV, major, minor)) == 0){
8010648e:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80106491:	0f bf c8             	movswl %ax,%ecx
80106494:	8b 45 e8             	mov    -0x18(%ebp),%eax
80106497:	0f bf d0             	movswl %ax,%edx
8010649a:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010649d:	51                   	push   %ecx
8010649e:	52                   	push   %edx
8010649f:	6a 03                	push   $0x3
801064a1:	50                   	push   %eax
801064a2:	e8 b8 fb ff ff       	call   8010605f <create>
801064a7:	83 c4 10             	add    $0x10,%esp
801064aa:	89 45 f0             	mov    %eax,-0x10(%ebp)
     argint(2, &minor) < 0 ||
801064ad:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801064b1:	75 0c                	jne    801064bf <sys_mknod+0x84>
    end_op();
801064b3:	e8 8f d2 ff ff       	call   80103747 <end_op>
    return -1;
801064b8:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801064bd:	eb 18                	jmp    801064d7 <sys_mknod+0x9c>
  }
  iunlockput(ip);
801064bf:	83 ec 0c             	sub    $0xc,%esp
801064c2:	ff 75 f0             	pushl  -0x10(%ebp)
801064c5:	e8 13 b8 ff ff       	call   80101cdd <iunlockput>
801064ca:	83 c4 10             	add    $0x10,%esp
  end_op();
801064cd:	e8 75 d2 ff ff       	call   80103747 <end_op>
  return 0;
801064d2:	b8 00 00 00 00       	mov    $0x0,%eax
}
801064d7:	c9                   	leave  
801064d8:	c3                   	ret    

801064d9 <sys_chdir>:

int
sys_chdir(void)
{
801064d9:	f3 0f 1e fb          	endbr32 
801064dd:	55                   	push   %ebp
801064de:	89 e5                	mov    %esp,%ebp
801064e0:	83 ec 18             	sub    $0x18,%esp
  char *path;
  struct inode *ip;

  begin_op();
801064e3:	e8 cf d1 ff ff       	call   801036b7 <begin_op>
  if(argstr(0, &path) < 0 || (ip = namei(path)) == 0){
801064e8:	83 ec 08             	sub    $0x8,%esp
801064eb:	8d 45 f0             	lea    -0x10(%ebp),%eax
801064ee:	50                   	push   %eax
801064ef:	6a 00                	push   $0x0
801064f1:	e8 08 f4 ff ff       	call   801058fe <argstr>
801064f6:	83 c4 10             	add    $0x10,%esp
801064f9:	85 c0                	test   %eax,%eax
801064fb:	78 18                	js     80106515 <sys_chdir+0x3c>
801064fd:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106500:	83 ec 0c             	sub    $0xc,%esp
80106503:	50                   	push   %eax
80106504:	e8 f1 c0 ff ff       	call   801025fa <namei>
80106509:	83 c4 10             	add    $0x10,%esp
8010650c:	89 45 f4             	mov    %eax,-0xc(%ebp)
8010650f:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80106513:	75 0c                	jne    80106521 <sys_chdir+0x48>
    end_op();
80106515:	e8 2d d2 ff ff       	call   80103747 <end_op>
    return -1;
8010651a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010651f:	eb 6e                	jmp    8010658f <sys_chdir+0xb6>
  }
  ilock(ip);
80106521:	83 ec 0c             	sub    $0xc,%esp
80106524:	ff 75 f4             	pushl  -0xc(%ebp)
80106527:	e8 e5 b4 ff ff       	call   80101a11 <ilock>
8010652c:	83 c4 10             	add    $0x10,%esp
  if(ip->type != T_DIR){
8010652f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106532:	0f b7 40 10          	movzwl 0x10(%eax),%eax
80106536:	66 83 f8 01          	cmp    $0x1,%ax
8010653a:	74 1a                	je     80106556 <sys_chdir+0x7d>
    iunlockput(ip);
8010653c:	83 ec 0c             	sub    $0xc,%esp
8010653f:	ff 75 f4             	pushl  -0xc(%ebp)
80106542:	e8 96 b7 ff ff       	call   80101cdd <iunlockput>
80106547:	83 c4 10             	add    $0x10,%esp
    end_op();
8010654a:	e8 f8 d1 ff ff       	call   80103747 <end_op>
    return -1;
8010654f:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106554:	eb 39                	jmp    8010658f <sys_chdir+0xb6>
  }
  iunlock(ip);
80106556:	83 ec 0c             	sub    $0xc,%esp
80106559:	ff 75 f4             	pushl  -0xc(%ebp)
8010655c:	e8 12 b6 ff ff       	call   80101b73 <iunlock>
80106561:	83 c4 10             	add    $0x10,%esp
  iput(proc->cwd);
80106564:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
8010656a:	8b 40 68             	mov    0x68(%eax),%eax
8010656d:	83 ec 0c             	sub    $0xc,%esp
80106570:	50                   	push   %eax
80106571:	e8 73 b6 ff ff       	call   80101be9 <iput>
80106576:	83 c4 10             	add    $0x10,%esp
  end_op();
80106579:	e8 c9 d1 ff ff       	call   80103747 <end_op>
  proc->cwd = ip;
8010657e:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106584:	8b 55 f4             	mov    -0xc(%ebp),%edx
80106587:	89 50 68             	mov    %edx,0x68(%eax)
  return 0;
8010658a:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010658f:	c9                   	leave  
80106590:	c3                   	ret    

80106591 <sys_exec>:

int
sys_exec(void)
{
80106591:	f3 0f 1e fb          	endbr32 
80106595:	55                   	push   %ebp
80106596:	89 e5                	mov    %esp,%ebp
80106598:	81 ec 98 00 00 00    	sub    $0x98,%esp
  char *path, *argv[MAXARG];
  int i;
  uint uargv, uarg;

  if(argstr(0, &path) < 0 || argint(1, (int*)&uargv) < 0){
8010659e:	83 ec 08             	sub    $0x8,%esp
801065a1:	8d 45 f0             	lea    -0x10(%ebp),%eax
801065a4:	50                   	push   %eax
801065a5:	6a 00                	push   $0x0
801065a7:	e8 52 f3 ff ff       	call   801058fe <argstr>
801065ac:	83 c4 10             	add    $0x10,%esp
801065af:	85 c0                	test   %eax,%eax
801065b1:	78 18                	js     801065cb <sys_exec+0x3a>
801065b3:	83 ec 08             	sub    $0x8,%esp
801065b6:	8d 85 6c ff ff ff    	lea    -0x94(%ebp),%eax
801065bc:	50                   	push   %eax
801065bd:	6a 01                	push   $0x1
801065bf:	e8 ad f2 ff ff       	call   80105871 <argint>
801065c4:	83 c4 10             	add    $0x10,%esp
801065c7:	85 c0                	test   %eax,%eax
801065c9:	79 0a                	jns    801065d5 <sys_exec+0x44>
    return -1;
801065cb:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801065d0:	e9 c6 00 00 00       	jmp    8010669b <sys_exec+0x10a>
  }
  memset(argv, 0, sizeof(argv));
801065d5:	83 ec 04             	sub    $0x4,%esp
801065d8:	68 80 00 00 00       	push   $0x80
801065dd:	6a 00                	push   $0x0
801065df:	8d 85 70 ff ff ff    	lea    -0x90(%ebp),%eax
801065e5:	50                   	push   %eax
801065e6:	e8 39 ef ff ff       	call   80105524 <memset>
801065eb:	83 c4 10             	add    $0x10,%esp
  for(i=0;; i++){
801065ee:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
    if(i >= NELEM(argv))
801065f5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801065f8:	83 f8 1f             	cmp    $0x1f,%eax
801065fb:	76 0a                	jbe    80106607 <sys_exec+0x76>
      return -1;
801065fd:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106602:	e9 94 00 00 00       	jmp    8010669b <sys_exec+0x10a>
    if(fetchint(uargv+4*i, (int*)&uarg) < 0)
80106607:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010660a:	c1 e0 02             	shl    $0x2,%eax
8010660d:	89 c2                	mov    %eax,%edx
8010660f:	8b 85 6c ff ff ff    	mov    -0x94(%ebp),%eax
80106615:	01 c2                	add    %eax,%edx
80106617:	83 ec 08             	sub    $0x8,%esp
8010661a:	8d 85 68 ff ff ff    	lea    -0x98(%ebp),%eax
80106620:	50                   	push   %eax
80106621:	52                   	push   %edx
80106622:	e8 a6 f1 ff ff       	call   801057cd <fetchint>
80106627:	83 c4 10             	add    $0x10,%esp
8010662a:	85 c0                	test   %eax,%eax
8010662c:	79 07                	jns    80106635 <sys_exec+0xa4>
      return -1;
8010662e:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106633:	eb 66                	jmp    8010669b <sys_exec+0x10a>
    if(uarg == 0){
80106635:	8b 85 68 ff ff ff    	mov    -0x98(%ebp),%eax
8010663b:	85 c0                	test   %eax,%eax
8010663d:	75 27                	jne    80106666 <sys_exec+0xd5>
      argv[i] = 0;
8010663f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106642:	c7 84 85 70 ff ff ff 	movl   $0x0,-0x90(%ebp,%eax,4)
80106649:	00 00 00 00 
      break;
8010664d:	90                   	nop
    }
    if(fetchstr(uarg, &argv[i]) < 0)
      return -1;
  }
  return exec(path, argv);
8010664e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106651:	83 ec 08             	sub    $0x8,%esp
80106654:	8d 95 70 ff ff ff    	lea    -0x90(%ebp),%edx
8010665a:	52                   	push   %edx
8010665b:	50                   	push   %eax
8010665c:	e8 73 a5 ff ff       	call   80100bd4 <exec>
80106661:	83 c4 10             	add    $0x10,%esp
80106664:	eb 35                	jmp    8010669b <sys_exec+0x10a>
    if(fetchstr(uarg, &argv[i]) < 0)
80106666:	8d 85 70 ff ff ff    	lea    -0x90(%ebp),%eax
8010666c:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010666f:	c1 e2 02             	shl    $0x2,%edx
80106672:	01 c2                	add    %eax,%edx
80106674:	8b 85 68 ff ff ff    	mov    -0x98(%ebp),%eax
8010667a:	83 ec 08             	sub    $0x8,%esp
8010667d:	52                   	push   %edx
8010667e:	50                   	push   %eax
8010667f:	e8 87 f1 ff ff       	call   8010580b <fetchstr>
80106684:	83 c4 10             	add    $0x10,%esp
80106687:	85 c0                	test   %eax,%eax
80106689:	79 07                	jns    80106692 <sys_exec+0x101>
      return -1;
8010668b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106690:	eb 09                	jmp    8010669b <sys_exec+0x10a>
  for(i=0;; i++){
80106692:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
    if(i >= NELEM(argv))
80106696:	e9 5a ff ff ff       	jmp    801065f5 <sys_exec+0x64>
}
8010669b:	c9                   	leave  
8010669c:	c3                   	ret    

8010669d <sys_pipe>:

int
sys_pipe(void)
{
8010669d:	f3 0f 1e fb          	endbr32 
801066a1:	55                   	push   %ebp
801066a2:	89 e5                	mov    %esp,%ebp
801066a4:	83 ec 28             	sub    $0x28,%esp
  int *fd;
  struct file *rf, *wf;
  int fd0, fd1;

  if(argptr(0, (void*)&fd, 2*sizeof(fd[0])) < 0)
801066a7:	83 ec 04             	sub    $0x4,%esp
801066aa:	6a 08                	push   $0x8
801066ac:	8d 45 ec             	lea    -0x14(%ebp),%eax
801066af:	50                   	push   %eax
801066b0:	6a 00                	push   $0x0
801066b2:	e8 e6 f1 ff ff       	call   8010589d <argptr>
801066b7:	83 c4 10             	add    $0x10,%esp
801066ba:	85 c0                	test   %eax,%eax
801066bc:	79 0a                	jns    801066c8 <sys_pipe+0x2b>
    return -1;
801066be:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801066c3:	e9 af 00 00 00       	jmp    80106777 <sys_pipe+0xda>
  if(pipealloc(&rf, &wf) < 0)
801066c8:	83 ec 08             	sub    $0x8,%esp
801066cb:	8d 45 e4             	lea    -0x1c(%ebp),%eax
801066ce:	50                   	push   %eax
801066cf:	8d 45 e8             	lea    -0x18(%ebp),%eax
801066d2:	50                   	push   %eax
801066d3:	e8 39 db ff ff       	call   80104211 <pipealloc>
801066d8:	83 c4 10             	add    $0x10,%esp
801066db:	85 c0                	test   %eax,%eax
801066dd:	79 0a                	jns    801066e9 <sys_pipe+0x4c>
    return -1;
801066df:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801066e4:	e9 8e 00 00 00       	jmp    80106777 <sys_pipe+0xda>
  fd0 = -1;
801066e9:	c7 45 f4 ff ff ff ff 	movl   $0xffffffff,-0xc(%ebp)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
801066f0:	8b 45 e8             	mov    -0x18(%ebp),%eax
801066f3:	83 ec 0c             	sub    $0xc,%esp
801066f6:	50                   	push   %eax
801066f7:	e8 39 f3 ff ff       	call   80105a35 <fdalloc>
801066fc:	83 c4 10             	add    $0x10,%esp
801066ff:	89 45 f4             	mov    %eax,-0xc(%ebp)
80106702:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80106706:	78 18                	js     80106720 <sys_pipe+0x83>
80106708:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010670b:	83 ec 0c             	sub    $0xc,%esp
8010670e:	50                   	push   %eax
8010670f:	e8 21 f3 ff ff       	call   80105a35 <fdalloc>
80106714:	83 c4 10             	add    $0x10,%esp
80106717:	89 45 f0             	mov    %eax,-0x10(%ebp)
8010671a:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
8010671e:	79 3f                	jns    8010675f <sys_pipe+0xc2>
    if(fd0 >= 0)
80106720:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80106724:	78 14                	js     8010673a <sys_pipe+0x9d>
      proc->ofile[fd0] = 0;
80106726:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
8010672c:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010672f:	83 c2 08             	add    $0x8,%edx
80106732:	c7 44 90 08 00 00 00 	movl   $0x0,0x8(%eax,%edx,4)
80106739:	00 
    fileclose(rf);
8010673a:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010673d:	83 ec 0c             	sub    $0xc,%esp
80106740:	50                   	push   %eax
80106741:	e8 7e a9 ff ff       	call   801010c4 <fileclose>
80106746:	83 c4 10             	add    $0x10,%esp
    fileclose(wf);
80106749:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010674c:	83 ec 0c             	sub    $0xc,%esp
8010674f:	50                   	push   %eax
80106750:	e8 6f a9 ff ff       	call   801010c4 <fileclose>
80106755:	83 c4 10             	add    $0x10,%esp
    return -1;
80106758:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010675d:	eb 18                	jmp    80106777 <sys_pipe+0xda>
  }
  fd[0] = fd0;
8010675f:	8b 45 ec             	mov    -0x14(%ebp),%eax
80106762:	8b 55 f4             	mov    -0xc(%ebp),%edx
80106765:	89 10                	mov    %edx,(%eax)
  fd[1] = fd1;
80106767:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010676a:	8d 50 04             	lea    0x4(%eax),%edx
8010676d:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106770:	89 02                	mov    %eax,(%edx)
  return 0;
80106772:	b8 00 00 00 00       	mov    $0x0,%eax
}
80106777:	c9                   	leave  
80106778:	c3                   	ret    

80106779 <outw>:
{
80106779:	55                   	push   %ebp
8010677a:	89 e5                	mov    %esp,%ebp
8010677c:	83 ec 08             	sub    $0x8,%esp
8010677f:	8b 55 08             	mov    0x8(%ebp),%edx
80106782:	8b 45 0c             	mov    0xc(%ebp),%eax
80106785:	66 89 55 fc          	mov    %dx,-0x4(%ebp)
80106789:	66 89 45 f8          	mov    %ax,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
8010678d:	0f b7 45 f8          	movzwl -0x8(%ebp),%eax
80106791:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
80106795:	66 ef                	out    %ax,(%dx)
}
80106797:	90                   	nop
80106798:	c9                   	leave  
80106799:	c3                   	ret    

8010679a <sys_fork>:

extern int free_frame_cnt; // CPS3250

int
sys_fork(void)
{
8010679a:	f3 0f 1e fb          	endbr32 
8010679e:	55                   	push   %ebp
8010679f:	89 e5                	mov    %esp,%ebp
801067a1:	83 ec 08             	sub    $0x8,%esp
  return fork();
801067a4:	e8 e1 e1 ff ff       	call   8010498a <fork>
}
801067a9:	c9                   	leave  
801067aa:	c3                   	ret    

801067ab <sys_exit>:

int
sys_exit(void)
{
801067ab:	f3 0f 1e fb          	endbr32 
801067af:	55                   	push   %ebp
801067b0:	89 e5                	mov    %esp,%ebp
801067b2:	83 ec 08             	sub    $0x8,%esp
  exit();
801067b5:	e8 61 e3 ff ff       	call   80104b1b <exit>
  return 0;  // not reached
801067ba:	b8 00 00 00 00       	mov    $0x0,%eax
}
801067bf:	c9                   	leave  
801067c0:	c3                   	ret    

801067c1 <sys_wait>:

int
sys_wait(void)
{
801067c1:	f3 0f 1e fb          	endbr32 
801067c5:	55                   	push   %ebp
801067c6:	89 e5                	mov    %esp,%ebp
801067c8:	83 ec 08             	sub    $0x8,%esp
  return wait();
801067cb:	e8 87 e4 ff ff       	call   80104c57 <wait>
}
801067d0:	c9                   	leave  
801067d1:	c3                   	ret    

801067d2 <sys_kill>:

int
sys_kill(void)
{
801067d2:	f3 0f 1e fb          	endbr32 
801067d6:	55                   	push   %ebp
801067d7:	89 e5                	mov    %esp,%ebp
801067d9:	83 ec 18             	sub    $0x18,%esp
  int pid;

  if(argint(0, &pid) < 0)
801067dc:	83 ec 08             	sub    $0x8,%esp
801067df:	8d 45 f4             	lea    -0xc(%ebp),%eax
801067e2:	50                   	push   %eax
801067e3:	6a 00                	push   $0x0
801067e5:	e8 87 f0 ff ff       	call   80105871 <argint>
801067ea:	83 c4 10             	add    $0x10,%esp
801067ed:	85 c0                	test   %eax,%eax
801067ef:	79 07                	jns    801067f8 <sys_kill+0x26>
    return -1;
801067f1:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801067f6:	eb 0f                	jmp    80106807 <sys_kill+0x35>
  return kill(pid);
801067f8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801067fb:	83 ec 0c             	sub    $0xc,%esp
801067fe:	50                   	push   %eax
801067ff:	e8 c0 e8 ff ff       	call   801050c4 <kill>
80106804:	83 c4 10             	add    $0x10,%esp
}
80106807:	c9                   	leave  
80106808:	c3                   	ret    

80106809 <sys_getpid>:

int
sys_getpid(void)
{
80106809:	f3 0f 1e fb          	endbr32 
8010680d:	55                   	push   %ebp
8010680e:	89 e5                	mov    %esp,%ebp
  return proc->pid;
80106810:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106816:	8b 40 10             	mov    0x10(%eax),%eax
}
80106819:	5d                   	pop    %ebp
8010681a:	c3                   	ret    

8010681b <sys_sbrk>:

int
sys_sbrk(void)
{
8010681b:	f3 0f 1e fb          	endbr32 
8010681f:	55                   	push   %ebp
80106820:	89 e5                	mov    %esp,%ebp
80106822:	83 ec 18             	sub    $0x18,%esp
  int addr;
  int n;

  if(argint(0, &n) < 0)
80106825:	83 ec 08             	sub    $0x8,%esp
80106828:	8d 45 f0             	lea    -0x10(%ebp),%eax
8010682b:	50                   	push   %eax
8010682c:	6a 00                	push   $0x0
8010682e:	e8 3e f0 ff ff       	call   80105871 <argint>
80106833:	83 c4 10             	add    $0x10,%esp
80106836:	85 c0                	test   %eax,%eax
80106838:	79 07                	jns    80106841 <sys_sbrk+0x26>
    return -1;
8010683a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010683f:	eb 28                	jmp    80106869 <sys_sbrk+0x4e>
  addr = proc->sz;
80106841:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106847:	8b 00                	mov    (%eax),%eax
80106849:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(growproc(n) < 0)
8010684c:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010684f:	83 ec 0c             	sub    $0xc,%esp
80106852:	50                   	push   %eax
80106853:	e8 2d e0 ff ff       	call   80104885 <growproc>
80106858:	83 c4 10             	add    $0x10,%esp
8010685b:	85 c0                	test   %eax,%eax
8010685d:	79 07                	jns    80106866 <sys_sbrk+0x4b>
    return -1;
8010685f:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106864:	eb 03                	jmp    80106869 <sys_sbrk+0x4e>
  return addr;
80106866:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80106869:	c9                   	leave  
8010686a:	c3                   	ret    

8010686b <sys_sleep>:

int
sys_sleep(void)
{
8010686b:	f3 0f 1e fb          	endbr32 
8010686f:	55                   	push   %ebp
80106870:	89 e5                	mov    %esp,%ebp
80106872:	83 ec 18             	sub    $0x18,%esp
  int n;
  uint ticks0;
  
  if(argint(0, &n) < 0)
80106875:	83 ec 08             	sub    $0x8,%esp
80106878:	8d 45 f0             	lea    -0x10(%ebp),%eax
8010687b:	50                   	push   %eax
8010687c:	6a 00                	push   $0x0
8010687e:	e8 ee ef ff ff       	call   80105871 <argint>
80106883:	83 c4 10             	add    $0x10,%esp
80106886:	85 c0                	test   %eax,%eax
80106888:	79 07                	jns    80106891 <sys_sleep+0x26>
    return -1;
8010688a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010688f:	eb 77                	jmp    80106908 <sys_sleep+0x9d>
  acquire(&tickslock);
80106891:	83 ec 0c             	sub    $0xc,%esp
80106894:	68 c0 58 11 80       	push   $0x801158c0
80106899:	e8 0a ea ff ff       	call   801052a8 <acquire>
8010689e:	83 c4 10             	add    $0x10,%esp
  ticks0 = ticks;
801068a1:	a1 00 61 11 80       	mov    0x80116100,%eax
801068a6:	89 45 f4             	mov    %eax,-0xc(%ebp)
  while(ticks - ticks0 < n){
801068a9:	eb 39                	jmp    801068e4 <sys_sleep+0x79>
    if(proc->killed){
801068ab:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801068b1:	8b 40 24             	mov    0x24(%eax),%eax
801068b4:	85 c0                	test   %eax,%eax
801068b6:	74 17                	je     801068cf <sys_sleep+0x64>
      release(&tickslock);
801068b8:	83 ec 0c             	sub    $0xc,%esp
801068bb:	68 c0 58 11 80       	push   $0x801158c0
801068c0:	e8 4e ea ff ff       	call   80105313 <release>
801068c5:	83 c4 10             	add    $0x10,%esp
      return -1;
801068c8:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801068cd:	eb 39                	jmp    80106908 <sys_sleep+0x9d>
    }
    sleep(&ticks, &tickslock);
801068cf:	83 ec 08             	sub    $0x8,%esp
801068d2:	68 c0 58 11 80       	push   $0x801158c0
801068d7:	68 00 61 11 80       	push   $0x80116100
801068dc:	e8 b4 e6 ff ff       	call   80104f95 <sleep>
801068e1:	83 c4 10             	add    $0x10,%esp
  while(ticks - ticks0 < n){
801068e4:	a1 00 61 11 80       	mov    0x80116100,%eax
801068e9:	2b 45 f4             	sub    -0xc(%ebp),%eax
801068ec:	8b 55 f0             	mov    -0x10(%ebp),%edx
801068ef:	39 d0                	cmp    %edx,%eax
801068f1:	72 b8                	jb     801068ab <sys_sleep+0x40>
  }
  release(&tickslock);
801068f3:	83 ec 0c             	sub    $0xc,%esp
801068f6:	68 c0 58 11 80       	push   $0x801158c0
801068fb:	e8 13 ea ff ff       	call   80105313 <release>
80106900:	83 c4 10             	add    $0x10,%esp
  return 0;
80106903:	b8 00 00 00 00       	mov    $0x0,%eax
}
80106908:	c9                   	leave  
80106909:	c3                   	ret    

8010690a <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
int
sys_uptime(void)
{
8010690a:	f3 0f 1e fb          	endbr32 
8010690e:	55                   	push   %ebp
8010690f:	89 e5                	mov    %esp,%ebp
80106911:	83 ec 18             	sub    $0x18,%esp
  uint xticks;
  
  acquire(&tickslock);
80106914:	83 ec 0c             	sub    $0xc,%esp
80106917:	68 c0 58 11 80       	push   $0x801158c0
8010691c:	e8 87 e9 ff ff       	call   801052a8 <acquire>
80106921:	83 c4 10             	add    $0x10,%esp
  xticks = ticks;
80106924:	a1 00 61 11 80       	mov    0x80116100,%eax
80106929:	89 45 f4             	mov    %eax,-0xc(%ebp)
  release(&tickslock);
8010692c:	83 ec 0c             	sub    $0xc,%esp
8010692f:	68 c0 58 11 80       	push   $0x801158c0
80106934:	e8 da e9 ff ff       	call   80105313 <release>
80106939:	83 c4 10             	add    $0x10,%esp
  return xticks;
8010693c:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
8010693f:	c9                   	leave  
80106940:	c3                   	ret    

80106941 <sys_shutdown>:

int
sys_shutdown(void)
{
80106941:	f3 0f 1e fb          	endbr32 
80106945:	55                   	push   %ebp
80106946:	89 e5                	mov    %esp,%ebp
  outw(0xB004, 0x0|0x2000);
80106948:	68 00 20 00 00       	push   $0x2000
8010694d:	68 04 b0 00 00       	push   $0xb004
80106952:	e8 22 fe ff ff       	call   80106779 <outw>
80106957:	83 c4 08             	add    $0x8,%esp
  outw(0x604, 0x0|0x2000);
8010695a:	68 00 20 00 00       	push   $0x2000
8010695f:	68 04 06 00 00       	push   $0x604
80106964:	e8 10 fe ff ff       	call   80106779 <outw>
80106969:	83 c4 08             	add    $0x8,%esp

  return 0;
8010696c:	b8 00 00 00 00       	mov    $0x0,%eax
}
80106971:	c9                   	leave  
80106972:	c3                   	ret    

80106973 <sys_print_free_frame_cnt>:
 * to console
 *
*/
int
sys_print_free_frame_cnt(void)
{
80106973:	f3 0f 1e fb          	endbr32 
80106977:	55                   	push   %ebp
80106978:	89 e5                	mov    %esp,%ebp
8010697a:	83 ec 08             	sub    $0x8,%esp
  cprintf("free-frames %d\n", free_frame_cnt);
8010697d:	a1 5c c6 10 80       	mov    0x8010c65c,%eax
80106982:	83 ec 08             	sub    $0x8,%esp
80106985:	50                   	push   %eax
80106986:	68 5f 8f 10 80       	push   $0x80108f5f
8010698b:	e8 4e 9a ff ff       	call   801003de <cprintf>
80106990:	83 c4 10             	add    $0x10,%esp
  
  return 0;
80106993:	b8 00 00 00 00       	mov    $0x0,%eax
}
80106998:	c9                   	leave  
80106999:	c3                   	ret    

8010699a <sys_set_page_allocator>:
*/
extern int page_allocator_type;

int
sys_set_page_allocator(void)
{
8010699a:	f3 0f 1e fb          	endbr32 
8010699e:	55                   	push   %ebp
8010699f:	89 e5                	mov    %esp,%ebp
801069a1:	83 ec 08             	sub    $0x8,%esp
  if(argint(0, &page_allocator_type) < 0)
801069a4:	83 ec 08             	sub    $0x8,%esp
801069a7:	68 6c c6 10 80       	push   $0x8010c66c
801069ac:	6a 00                	push   $0x0
801069ae:	e8 be ee ff ff       	call   80105871 <argint>
801069b3:	83 c4 10             	add    $0x10,%esp
801069b6:	85 c0                	test   %eax,%eax
801069b8:	79 07                	jns    801069c1 <sys_set_page_allocator+0x27>
  {
    return -1;
801069ba:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801069bf:	eb 05                	jmp    801069c6 <sys_set_page_allocator+0x2c>
  }

  return 0;
801069c1:	b8 00 00 00 00       	mov    $0x0,%eax
}
801069c6:	c9                   	leave  
801069c7:	c3                   	ret    

801069c8 <outb>:
{
801069c8:	55                   	push   %ebp
801069c9:	89 e5                	mov    %esp,%ebp
801069cb:	83 ec 08             	sub    $0x8,%esp
801069ce:	8b 45 08             	mov    0x8(%ebp),%eax
801069d1:	8b 55 0c             	mov    0xc(%ebp),%edx
801069d4:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
801069d8:	89 d0                	mov    %edx,%eax
801069da:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801069dd:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
801069e1:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
801069e5:	ee                   	out    %al,(%dx)
}
801069e6:	90                   	nop
801069e7:	c9                   	leave  
801069e8:	c3                   	ret    

801069e9 <timerinit>:
#define TIMER_RATEGEN   0x04    // mode 2, rate generator
#define TIMER_16BIT     0x30    // r/w counter 16 bits, LSB first

void
timerinit(void)
{
801069e9:	f3 0f 1e fb          	endbr32 
801069ed:	55                   	push   %ebp
801069ee:	89 e5                	mov    %esp,%ebp
801069f0:	83 ec 08             	sub    $0x8,%esp
  // Interrupt 100 times/sec.
  outb(TIMER_MODE, TIMER_SEL0 | TIMER_RATEGEN | TIMER_16BIT);
801069f3:	6a 34                	push   $0x34
801069f5:	6a 43                	push   $0x43
801069f7:	e8 cc ff ff ff       	call   801069c8 <outb>
801069fc:	83 c4 08             	add    $0x8,%esp
  outb(IO_TIMER1, TIMER_DIV(100) % 256);
801069ff:	68 9c 00 00 00       	push   $0x9c
80106a04:	6a 40                	push   $0x40
80106a06:	e8 bd ff ff ff       	call   801069c8 <outb>
80106a0b:	83 c4 08             	add    $0x8,%esp
  outb(IO_TIMER1, TIMER_DIV(100) / 256);
80106a0e:	6a 2e                	push   $0x2e
80106a10:	6a 40                	push   $0x40
80106a12:	e8 b1 ff ff ff       	call   801069c8 <outb>
80106a17:	83 c4 08             	add    $0x8,%esp
  picenable(IRQ_TIMER);
80106a1a:	83 ec 0c             	sub    $0xc,%esp
80106a1d:	6a 00                	push   $0x0
80106a1f:	e8 cf d6 ff ff       	call   801040f3 <picenable>
80106a24:	83 c4 10             	add    $0x10,%esp
}
80106a27:	90                   	nop
80106a28:	c9                   	leave  
80106a29:	c3                   	ret    

80106a2a <alltraps>:

  # vectors.S sends all traps here.
.globl alltraps
alltraps:
  # Build trap frame.
  pushl %ds
80106a2a:	1e                   	push   %ds
  pushl %es
80106a2b:	06                   	push   %es
  pushl %fs
80106a2c:	0f a0                	push   %fs
  pushl %gs
80106a2e:	0f a8                	push   %gs
  pushal
80106a30:	60                   	pusha  
  
  # Set up data and per-cpu segments.
  movw $(SEG_KDATA<<3), %ax
80106a31:	66 b8 10 00          	mov    $0x10,%ax
  movw %ax, %ds
80106a35:	8e d8                	mov    %eax,%ds
  movw %ax, %es
80106a37:	8e c0                	mov    %eax,%es
  movw $(SEG_KCPU<<3), %ax
80106a39:	66 b8 18 00          	mov    $0x18,%ax
  movw %ax, %fs
80106a3d:	8e e0                	mov    %eax,%fs
  movw %ax, %gs
80106a3f:	8e e8                	mov    %eax,%gs

  # Call trap(tf), where tf=%esp
  pushl %esp
80106a41:	54                   	push   %esp
  call trap
80106a42:	e8 ec 01 00 00       	call   80106c33 <trap>
  addl $4, %esp
80106a47:	83 c4 04             	add    $0x4,%esp

80106a4a <trapret>:

  # Return falls through to trapret...
.globl trapret
trapret:
  popal
80106a4a:	61                   	popa   
  popl %gs
80106a4b:	0f a9                	pop    %gs
  popl %fs
80106a4d:	0f a1                	pop    %fs
  popl %es
80106a4f:	07                   	pop    %es
  popl %ds
80106a50:	1f                   	pop    %ds
  addl $0x8, %esp  # trapno and errcode
80106a51:	83 c4 08             	add    $0x8,%esp
  iret
80106a54:	cf                   	iret   

80106a55 <v2p>:
static inline uint v2p(void *a) { return ((uint) (a))  - KERNBASE; }
80106a55:	55                   	push   %ebp
80106a56:	89 e5                	mov    %esp,%ebp
80106a58:	8b 45 08             	mov    0x8(%ebp),%eax
80106a5b:	05 00 00 00 80       	add    $0x80000000,%eax
80106a60:	5d                   	pop    %ebp
80106a61:	c3                   	ret    

80106a62 <lidt>:
{
80106a62:	55                   	push   %ebp
80106a63:	89 e5                	mov    %esp,%ebp
80106a65:	83 ec 10             	sub    $0x10,%esp
  pd[0] = size-1;
80106a68:	8b 45 0c             	mov    0xc(%ebp),%eax
80106a6b:	83 e8 01             	sub    $0x1,%eax
80106a6e:	66 89 45 fa          	mov    %ax,-0x6(%ebp)
  pd[1] = (uint)p;
80106a72:	8b 45 08             	mov    0x8(%ebp),%eax
80106a75:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  pd[2] = (uint)p >> 16;
80106a79:	8b 45 08             	mov    0x8(%ebp),%eax
80106a7c:	c1 e8 10             	shr    $0x10,%eax
80106a7f:	66 89 45 fe          	mov    %ax,-0x2(%ebp)
  asm volatile("lidt (%0)" : : "r" (pd));
80106a83:	8d 45 fa             	lea    -0x6(%ebp),%eax
80106a86:	0f 01 18             	lidtl  (%eax)
}
80106a89:	90                   	nop
80106a8a:	c9                   	leave  
80106a8b:	c3                   	ret    

80106a8c <rcr2>:
{
80106a8c:	55                   	push   %ebp
80106a8d:	89 e5                	mov    %esp,%ebp
80106a8f:	83 ec 10             	sub    $0x10,%esp
  asm volatile("movl %%cr2,%0" : "=r" (val));
80106a92:	0f 20 d0             	mov    %cr2,%eax
80106a95:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return val;
80106a98:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80106a9b:	c9                   	leave  
80106a9c:	c3                   	ret    

80106a9d <tvinit>:
struct spinlock tickslock;
uint ticks;

void
tvinit(void)
{
80106a9d:	f3 0f 1e fb          	endbr32 
80106aa1:	55                   	push   %ebp
80106aa2:	89 e5                	mov    %esp,%ebp
80106aa4:	83 ec 18             	sub    $0x18,%esp
  int i;

  for(i = 0; i < 256; i++)
80106aa7:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80106aae:	e9 c3 00 00 00       	jmp    80106b76 <tvinit+0xd9>
    SETGATE(idt[i], 0, SEG_KCODE<<3, vectors[i], 0);
80106ab3:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106ab6:	8b 04 85 a4 c0 10 80 	mov    -0x7fef3f5c(,%eax,4),%eax
80106abd:	89 c2                	mov    %eax,%edx
80106abf:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106ac2:	66 89 14 c5 00 59 11 	mov    %dx,-0x7feea700(,%eax,8)
80106ac9:	80 
80106aca:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106acd:	66 c7 04 c5 02 59 11 	movw   $0x8,-0x7feea6fe(,%eax,8)
80106ad4:	80 08 00 
80106ad7:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106ada:	0f b6 14 c5 04 59 11 	movzbl -0x7feea6fc(,%eax,8),%edx
80106ae1:	80 
80106ae2:	83 e2 e0             	and    $0xffffffe0,%edx
80106ae5:	88 14 c5 04 59 11 80 	mov    %dl,-0x7feea6fc(,%eax,8)
80106aec:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106aef:	0f b6 14 c5 04 59 11 	movzbl -0x7feea6fc(,%eax,8),%edx
80106af6:	80 
80106af7:	83 e2 1f             	and    $0x1f,%edx
80106afa:	88 14 c5 04 59 11 80 	mov    %dl,-0x7feea6fc(,%eax,8)
80106b01:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106b04:	0f b6 14 c5 05 59 11 	movzbl -0x7feea6fb(,%eax,8),%edx
80106b0b:	80 
80106b0c:	83 e2 f0             	and    $0xfffffff0,%edx
80106b0f:	83 ca 0e             	or     $0xe,%edx
80106b12:	88 14 c5 05 59 11 80 	mov    %dl,-0x7feea6fb(,%eax,8)
80106b19:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106b1c:	0f b6 14 c5 05 59 11 	movzbl -0x7feea6fb(,%eax,8),%edx
80106b23:	80 
80106b24:	83 e2 ef             	and    $0xffffffef,%edx
80106b27:	88 14 c5 05 59 11 80 	mov    %dl,-0x7feea6fb(,%eax,8)
80106b2e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106b31:	0f b6 14 c5 05 59 11 	movzbl -0x7feea6fb(,%eax,8),%edx
80106b38:	80 
80106b39:	83 e2 9f             	and    $0xffffff9f,%edx
80106b3c:	88 14 c5 05 59 11 80 	mov    %dl,-0x7feea6fb(,%eax,8)
80106b43:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106b46:	0f b6 14 c5 05 59 11 	movzbl -0x7feea6fb(,%eax,8),%edx
80106b4d:	80 
80106b4e:	83 ca 80             	or     $0xffffff80,%edx
80106b51:	88 14 c5 05 59 11 80 	mov    %dl,-0x7feea6fb(,%eax,8)
80106b58:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106b5b:	8b 04 85 a4 c0 10 80 	mov    -0x7fef3f5c(,%eax,4),%eax
80106b62:	c1 e8 10             	shr    $0x10,%eax
80106b65:	89 c2                	mov    %eax,%edx
80106b67:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106b6a:	66 89 14 c5 06 59 11 	mov    %dx,-0x7feea6fa(,%eax,8)
80106b71:	80 
  for(i = 0; i < 256; i++)
80106b72:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80106b76:	81 7d f4 ff 00 00 00 	cmpl   $0xff,-0xc(%ebp)
80106b7d:	0f 8e 30 ff ff ff    	jle    80106ab3 <tvinit+0x16>
  SETGATE(idt[T_SYSCALL], 1, SEG_KCODE<<3, vectors[T_SYSCALL], DPL_USER);
80106b83:	a1 a4 c1 10 80       	mov    0x8010c1a4,%eax
80106b88:	66 a3 00 5b 11 80    	mov    %ax,0x80115b00
80106b8e:	66 c7 05 02 5b 11 80 	movw   $0x8,0x80115b02
80106b95:	08 00 
80106b97:	0f b6 05 04 5b 11 80 	movzbl 0x80115b04,%eax
80106b9e:	83 e0 e0             	and    $0xffffffe0,%eax
80106ba1:	a2 04 5b 11 80       	mov    %al,0x80115b04
80106ba6:	0f b6 05 04 5b 11 80 	movzbl 0x80115b04,%eax
80106bad:	83 e0 1f             	and    $0x1f,%eax
80106bb0:	a2 04 5b 11 80       	mov    %al,0x80115b04
80106bb5:	0f b6 05 05 5b 11 80 	movzbl 0x80115b05,%eax
80106bbc:	83 c8 0f             	or     $0xf,%eax
80106bbf:	a2 05 5b 11 80       	mov    %al,0x80115b05
80106bc4:	0f b6 05 05 5b 11 80 	movzbl 0x80115b05,%eax
80106bcb:	83 e0 ef             	and    $0xffffffef,%eax
80106bce:	a2 05 5b 11 80       	mov    %al,0x80115b05
80106bd3:	0f b6 05 05 5b 11 80 	movzbl 0x80115b05,%eax
80106bda:	83 c8 60             	or     $0x60,%eax
80106bdd:	a2 05 5b 11 80       	mov    %al,0x80115b05
80106be2:	0f b6 05 05 5b 11 80 	movzbl 0x80115b05,%eax
80106be9:	83 c8 80             	or     $0xffffff80,%eax
80106bec:	a2 05 5b 11 80       	mov    %al,0x80115b05
80106bf1:	a1 a4 c1 10 80       	mov    0x8010c1a4,%eax
80106bf6:	c1 e8 10             	shr    $0x10,%eax
80106bf9:	66 a3 06 5b 11 80    	mov    %ax,0x80115b06
  
  initlock(&tickslock, "time");
80106bff:	83 ec 08             	sub    $0x8,%esp
80106c02:	68 70 8f 10 80       	push   $0x80108f70
80106c07:	68 c0 58 11 80       	push   $0x801158c0
80106c0c:	e8 71 e6 ff ff       	call   80105282 <initlock>
80106c11:	83 c4 10             	add    $0x10,%esp
}
80106c14:	90                   	nop
80106c15:	c9                   	leave  
80106c16:	c3                   	ret    

80106c17 <idtinit>:

void
idtinit(void)
{
80106c17:	f3 0f 1e fb          	endbr32 
80106c1b:	55                   	push   %ebp
80106c1c:	89 e5                	mov    %esp,%ebp
  lidt(idt, sizeof(idt));
80106c1e:	68 00 08 00 00       	push   $0x800
80106c23:	68 00 59 11 80       	push   $0x80115900
80106c28:	e8 35 fe ff ff       	call   80106a62 <lidt>
80106c2d:	83 c4 08             	add    $0x8,%esp
}
80106c30:	90                   	nop
80106c31:	c9                   	leave  
80106c32:	c3                   	ret    

80106c33 <trap>:

//PAGEBREAK: 41
void
trap(struct trapframe *tf)
{
80106c33:	f3 0f 1e fb          	endbr32 
80106c37:	55                   	push   %ebp
80106c38:	89 e5                	mov    %esp,%ebp
80106c3a:	57                   	push   %edi
80106c3b:	56                   	push   %esi
80106c3c:	53                   	push   %ebx
80106c3d:	83 ec 2c             	sub    $0x2c,%esp
  if(tf->trapno == T_SYSCALL){
80106c40:	8b 45 08             	mov    0x8(%ebp),%eax
80106c43:	8b 40 30             	mov    0x30(%eax),%eax
80106c46:	83 f8 40             	cmp    $0x40,%eax
80106c49:	75 3e                	jne    80106c89 <trap+0x56>
    if(proc->killed)
80106c4b:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106c51:	8b 40 24             	mov    0x24(%eax),%eax
80106c54:	85 c0                	test   %eax,%eax
80106c56:	74 05                	je     80106c5d <trap+0x2a>
      exit();
80106c58:	e8 be de ff ff       	call   80104b1b <exit>
    proc->tf = tf;
80106c5d:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106c63:	8b 55 08             	mov    0x8(%ebp),%edx
80106c66:	89 50 18             	mov    %edx,0x18(%eax)
    syscall();
80106c69:	e8 c5 ec ff ff       	call   80105933 <syscall>
    if(proc->killed)
80106c6e:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106c74:	8b 40 24             	mov    0x24(%eax),%eax
80106c77:	85 c0                	test   %eax,%eax
80106c79:	0f 84 dd 02 00 00    	je     80106f5c <trap+0x329>
      exit();
80106c7f:	e8 97 de ff ff       	call   80104b1b <exit>
    return;
80106c84:	e9 d3 02 00 00       	jmp    80106f5c <trap+0x329>
  //
  // TODO:
    // Modify it to make all test cases work as expected
  //
  //
  if(tf->trapno == T_PGFLT){
80106c89:	8b 45 08             	mov    0x8(%ebp),%eax
80106c8c:	8b 40 30             	mov    0x30(%eax),%eax
80106c8f:	83 f8 0e             	cmp    $0xe,%eax
80106c92:	0f 85 b1 00 00 00    	jne    80106d49 <trap+0x116>
    uint faulting_va;
    uint faulting_va_orgin;
    faulting_va = rcr2();
80106c98:	e8 ef fd ff ff       	call   80106a8c <rcr2>
80106c9d:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    faulting_va_orgin=faulting_va;
80106ca0:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80106ca3:	89 45 e0             	mov    %eax,-0x20(%ebp)

    faulting_va = PGROUNDDOWN(faulting_va);
80106ca6:	81 65 e4 00 f0 ff ff 	andl   $0xfffff000,-0x1c(%ebp)
      proc->killed = 1;
      return;
  }
      */

  if(faulting_va >= proc->sz){
80106cad:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106cb3:	8b 00                	mov    (%eax),%eax
80106cb5:	39 45 e4             	cmp    %eax,-0x1c(%ebp)
80106cb8:	72 15                	jb     80106ccf <trap+0x9c>
    cprintf("Unhandled page fault at va:0x%x!\n", faulting_va_orgin);
80106cba:	83 ec 08             	sub    $0x8,%esp
80106cbd:	ff 75 e0             	pushl  -0x20(%ebp)
80106cc0:	68 78 8f 10 80       	push   $0x80108f78
80106cc5:	e8 14 97 ff ff       	call   801003de <cprintf>
80106cca:	83 c4 10             	add    $0x10,%esp
80106ccd:	eb 7a                	jmp    80106d49 <trap+0x116>
  } else {
    char *mem = kalloc();
80106ccf:	e8 b0 c0 ff ff       	call   80102d84 <kalloc>
80106cd4:	89 45 dc             	mov    %eax,-0x24(%ebp)
    if(mem == 0){
80106cd7:	83 7d dc 00          	cmpl   $0x0,-0x24(%ebp)
80106cdb:	75 22                	jne    80106cff <trap+0xcc>
        cprintf("allocuvm out of memory\n");
80106cdd:	83 ec 0c             	sub    $0xc,%esp
80106ce0:	68 9a 8f 10 80       	push   $0x80108f9a
80106ce5:	e8 f4 96 ff ff       	call   801003de <cprintf>
80106cea:	83 c4 10             	add    $0x10,%esp
        proc->killed = 1;
80106ced:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106cf3:	c7 40 24 01 00 00 00 	movl   $0x1,0x24(%eax)
        return;
80106cfa:	e9 5e 02 00 00       	jmp    80106f5d <trap+0x32a>
    }
    memset(mem, 0, PGSIZE);
80106cff:	83 ec 04             	sub    $0x4,%esp
80106d02:	68 00 10 00 00       	push   $0x1000
80106d07:	6a 00                	push   $0x0
80106d09:	ff 75 dc             	pushl  -0x24(%ebp)
80106d0c:	e8 13 e8 ff ff       	call   80105524 <memset>
80106d11:	83 c4 10             	add    $0x10,%esp
    mappages(proc->pgdir, (char*)faulting_va, PGSIZE, v2p(mem), PTE_W|PTE_U);
80106d14:	83 ec 0c             	sub    $0xc,%esp
80106d17:	ff 75 dc             	pushl  -0x24(%ebp)
80106d1a:	e8 36 fd ff ff       	call   80106a55 <v2p>
80106d1f:	83 c4 10             	add    $0x10,%esp
80106d22:	8b 4d e4             	mov    -0x1c(%ebp),%ecx
80106d25:	65 8b 15 04 00 00 00 	mov    %gs:0x4,%edx
80106d2c:	8b 52 04             	mov    0x4(%edx),%edx
80106d2f:	83 ec 0c             	sub    $0xc,%esp
80106d32:	6a 06                	push   $0x6
80106d34:	50                   	push   %eax
80106d35:	68 00 10 00 00       	push   $0x1000
80106d3a:	51                   	push   %ecx
80106d3b:	52                   	push   %edx
80106d3c:	e8 33 14 00 00       	call   80108174 <mappages>
80106d41:	83 c4 20             	add    $0x20,%esp
    return;
80106d44:	e9 14 02 00 00       	jmp    80106f5d <trap+0x32a>
  }
}

  switch(tf->trapno){
80106d49:	8b 45 08             	mov    0x8(%ebp),%eax
80106d4c:	8b 40 30             	mov    0x30(%eax),%eax
80106d4f:	83 e8 20             	sub    $0x20,%eax
80106d52:	83 f8 1f             	cmp    $0x1f,%eax
80106d55:	0f 87 c1 00 00 00    	ja     80106e1c <trap+0x1e9>
80106d5b:	8b 04 85 54 90 10 80 	mov    -0x7fef6fac(,%eax,4),%eax
80106d62:	3e ff e0             	notrack jmp *%eax
  case T_IRQ0 + IRQ_TIMER:
    if(cpu->id == 0){
80106d65:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80106d6b:	0f b6 00             	movzbl (%eax),%eax
80106d6e:	84 c0                	test   %al,%al
80106d70:	75 3d                	jne    80106daf <trap+0x17c>
      acquire(&tickslock);
80106d72:	83 ec 0c             	sub    $0xc,%esp
80106d75:	68 c0 58 11 80       	push   $0x801158c0
80106d7a:	e8 29 e5 ff ff       	call   801052a8 <acquire>
80106d7f:	83 c4 10             	add    $0x10,%esp
      ticks++;
80106d82:	a1 00 61 11 80       	mov    0x80116100,%eax
80106d87:	83 c0 01             	add    $0x1,%eax
80106d8a:	a3 00 61 11 80       	mov    %eax,0x80116100
      wakeup(&ticks);
80106d8f:	83 ec 0c             	sub    $0xc,%esp
80106d92:	68 00 61 11 80       	push   $0x80116100
80106d97:	e8 ed e2 ff ff       	call   80105089 <wakeup>
80106d9c:	83 c4 10             	add    $0x10,%esp
      release(&tickslock);
80106d9f:	83 ec 0c             	sub    $0xc,%esp
80106da2:	68 c0 58 11 80       	push   $0x801158c0
80106da7:	e8 67 e5 ff ff       	call   80105313 <release>
80106dac:	83 c4 10             	add    $0x10,%esp
    }
    lapiceoi();
80106daf:	e8 b7 c3 ff ff       	call   8010316b <lapiceoi>
    break;
80106db4:	e9 1d 01 00 00       	jmp    80106ed6 <trap+0x2a3>
  case T_IRQ0 + IRQ_IDE:
    ideintr();
80106db9:	e8 62 bb ff ff       	call   80102920 <ideintr>
    lapiceoi();
80106dbe:	e8 a8 c3 ff ff       	call   8010316b <lapiceoi>
    break;
80106dc3:	e9 0e 01 00 00       	jmp    80106ed6 <trap+0x2a3>
  case T_IRQ0 + IRQ_IDE+1:
    // Bochs generates spurious IDE1 interrupts.
    break;
  case T_IRQ0 + IRQ_KBD:
    kbdintr();
80106dc8:	e8 8d c1 ff ff       	call   80102f5a <kbdintr>
    lapiceoi();
80106dcd:	e8 99 c3 ff ff       	call   8010316b <lapiceoi>
    break;
80106dd2:	e9 ff 00 00 00       	jmp    80106ed6 <trap+0x2a3>
  case T_IRQ0 + IRQ_COM1:
    uartintr();
80106dd7:	e8 6f 03 00 00       	call   8010714b <uartintr>
    lapiceoi();
80106ddc:	e8 8a c3 ff ff       	call   8010316b <lapiceoi>
    break;
80106de1:	e9 f0 00 00 00       	jmp    80106ed6 <trap+0x2a3>
  case T_IRQ0 + 7:
  case T_IRQ0 + IRQ_SPURIOUS:
    cprintf("cpu%d: spurious interrupt at %x:%x\n",
80106de6:	8b 45 08             	mov    0x8(%ebp),%eax
80106de9:	8b 48 38             	mov    0x38(%eax),%ecx
            cpu->id, tf->cs, tf->eip);
80106dec:	8b 45 08             	mov    0x8(%ebp),%eax
80106def:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
    cprintf("cpu%d: spurious interrupt at %x:%x\n",
80106df3:	0f b7 d0             	movzwl %ax,%edx
            cpu->id, tf->cs, tf->eip);
80106df6:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80106dfc:	0f b6 00             	movzbl (%eax),%eax
    cprintf("cpu%d: spurious interrupt at %x:%x\n",
80106dff:	0f b6 c0             	movzbl %al,%eax
80106e02:	51                   	push   %ecx
80106e03:	52                   	push   %edx
80106e04:	50                   	push   %eax
80106e05:	68 b4 8f 10 80       	push   $0x80108fb4
80106e0a:	e8 cf 95 ff ff       	call   801003de <cprintf>
80106e0f:	83 c4 10             	add    $0x10,%esp
    lapiceoi();
80106e12:	e8 54 c3 ff ff       	call   8010316b <lapiceoi>
    break;
80106e17:	e9 ba 00 00 00       	jmp    80106ed6 <trap+0x2a3>
   
  //PAGEBREAK: 13
  default:
    if(proc == 0 || (tf->cs&3) == 0){
80106e1c:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106e22:	85 c0                	test   %eax,%eax
80106e24:	74 11                	je     80106e37 <trap+0x204>
80106e26:	8b 45 08             	mov    0x8(%ebp),%eax
80106e29:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
80106e2d:	0f b7 c0             	movzwl %ax,%eax
80106e30:	83 e0 03             	and    $0x3,%eax
80106e33:	85 c0                	test   %eax,%eax
80106e35:	75 3f                	jne    80106e76 <trap+0x243>
      // In kernel, it must be our mistake.
      cprintf("unexpected trap %d from cpu %d eip %x (cr2=0x%x)\n",
80106e37:	e8 50 fc ff ff       	call   80106a8c <rcr2>
80106e3c:	8b 55 08             	mov    0x8(%ebp),%edx
80106e3f:	8b 5a 38             	mov    0x38(%edx),%ebx
              tf->trapno, cpu->id, tf->eip, rcr2());
80106e42:	65 8b 15 00 00 00 00 	mov    %gs:0x0,%edx
80106e49:	0f b6 12             	movzbl (%edx),%edx
      cprintf("unexpected trap %d from cpu %d eip %x (cr2=0x%x)\n",
80106e4c:	0f b6 ca             	movzbl %dl,%ecx
80106e4f:	8b 55 08             	mov    0x8(%ebp),%edx
80106e52:	8b 52 30             	mov    0x30(%edx),%edx
80106e55:	83 ec 0c             	sub    $0xc,%esp
80106e58:	50                   	push   %eax
80106e59:	53                   	push   %ebx
80106e5a:	51                   	push   %ecx
80106e5b:	52                   	push   %edx
80106e5c:	68 d8 8f 10 80       	push   $0x80108fd8
80106e61:	e8 78 95 ff ff       	call   801003de <cprintf>
80106e66:	83 c4 20             	add    $0x20,%esp
      panic("trap");
80106e69:	83 ec 0c             	sub    $0xc,%esp
80106e6c:	68 0a 90 10 80       	push   $0x8010900a
80106e71:	e8 21 97 ff ff       	call   80100597 <panic>
    }
    // In user space, assume process misbehaved.
    cprintf("pid %d %s: trap %d err %d on cpu %d "
80106e76:	e8 11 fc ff ff       	call   80106a8c <rcr2>
80106e7b:	89 c2                	mov    %eax,%edx
80106e7d:	8b 45 08             	mov    0x8(%ebp),%eax
80106e80:	8b 78 38             	mov    0x38(%eax),%edi
            "eip 0x%x addr 0x%x--kill proc\n\n",
            proc->pid, proc->name, tf->trapno, tf->err, cpu->id, tf->eip, 
80106e83:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80106e89:	0f b6 00             	movzbl (%eax),%eax
    cprintf("pid %d %s: trap %d err %d on cpu %d "
80106e8c:	0f b6 f0             	movzbl %al,%esi
80106e8f:	8b 45 08             	mov    0x8(%ebp),%eax
80106e92:	8b 58 34             	mov    0x34(%eax),%ebx
80106e95:	8b 45 08             	mov    0x8(%ebp),%eax
80106e98:	8b 48 30             	mov    0x30(%eax),%ecx
            proc->pid, proc->name, tf->trapno, tf->err, cpu->id, tf->eip, 
80106e9b:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106ea1:	83 c0 6c             	add    $0x6c,%eax
80106ea4:	89 45 d4             	mov    %eax,-0x2c(%ebp)
80106ea7:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
    cprintf("pid %d %s: trap %d err %d on cpu %d "
80106ead:	8b 40 10             	mov    0x10(%eax),%eax
80106eb0:	52                   	push   %edx
80106eb1:	57                   	push   %edi
80106eb2:	56                   	push   %esi
80106eb3:	53                   	push   %ebx
80106eb4:	51                   	push   %ecx
80106eb5:	ff 75 d4             	pushl  -0x2c(%ebp)
80106eb8:	50                   	push   %eax
80106eb9:	68 10 90 10 80       	push   $0x80109010
80106ebe:	e8 1b 95 ff ff       	call   801003de <cprintf>
80106ec3:	83 c4 20             	add    $0x20,%esp
            rcr2());
    proc->killed = 1;
80106ec6:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106ecc:	c7 40 24 01 00 00 00 	movl   $0x1,0x24(%eax)
80106ed3:	eb 01                	jmp    80106ed6 <trap+0x2a3>
    break;
80106ed5:	90                   	nop
  }

  // Force process exit if it has been killed and is in user space.
  // (If it is still executing in the kernel, let it keep running 
  // until it gets to the regular system call return.)
  if(proc && proc->killed && (tf->cs&3) == DPL_USER)
80106ed6:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106edc:	85 c0                	test   %eax,%eax
80106ede:	74 24                	je     80106f04 <trap+0x2d1>
80106ee0:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106ee6:	8b 40 24             	mov    0x24(%eax),%eax
80106ee9:	85 c0                	test   %eax,%eax
80106eeb:	74 17                	je     80106f04 <trap+0x2d1>
80106eed:	8b 45 08             	mov    0x8(%ebp),%eax
80106ef0:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
80106ef4:	0f b7 c0             	movzwl %ax,%eax
80106ef7:	83 e0 03             	and    $0x3,%eax
80106efa:	83 f8 03             	cmp    $0x3,%eax
80106efd:	75 05                	jne    80106f04 <trap+0x2d1>
    exit();
80106eff:	e8 17 dc ff ff       	call   80104b1b <exit>

  // Force process to give up CPU on clock tick.
  // If interrupts were on while locks held, would need to check nlock.
  if(proc && proc->state == RUNNING && tf->trapno == T_IRQ0+IRQ_TIMER)
80106f04:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106f0a:	85 c0                	test   %eax,%eax
80106f0c:	74 1e                	je     80106f2c <trap+0x2f9>
80106f0e:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106f14:	8b 40 0c             	mov    0xc(%eax),%eax
80106f17:	83 f8 04             	cmp    $0x4,%eax
80106f1a:	75 10                	jne    80106f2c <trap+0x2f9>
80106f1c:	8b 45 08             	mov    0x8(%ebp),%eax
80106f1f:	8b 40 30             	mov    0x30(%eax),%eax
80106f22:	83 f8 20             	cmp    $0x20,%eax
80106f25:	75 05                	jne    80106f2c <trap+0x2f9>
    yield();
80106f27:	e8 e0 df ff ff       	call   80104f0c <yield>

  // Check if the process has been killed since we yielded
  if(proc && proc->killed && (tf->cs&3) == DPL_USER)
80106f2c:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106f32:	85 c0                	test   %eax,%eax
80106f34:	74 27                	je     80106f5d <trap+0x32a>
80106f36:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106f3c:	8b 40 24             	mov    0x24(%eax),%eax
80106f3f:	85 c0                	test   %eax,%eax
80106f41:	74 1a                	je     80106f5d <trap+0x32a>
80106f43:	8b 45 08             	mov    0x8(%ebp),%eax
80106f46:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
80106f4a:	0f b7 c0             	movzwl %ax,%eax
80106f4d:	83 e0 03             	and    $0x3,%eax
80106f50:	83 f8 03             	cmp    $0x3,%eax
80106f53:	75 08                	jne    80106f5d <trap+0x32a>
    exit();
80106f55:	e8 c1 db ff ff       	call   80104b1b <exit>
80106f5a:	eb 01                	jmp    80106f5d <trap+0x32a>
    return;
80106f5c:	90                   	nop
}
80106f5d:	8d 65 f4             	lea    -0xc(%ebp),%esp
80106f60:	5b                   	pop    %ebx
80106f61:	5e                   	pop    %esi
80106f62:	5f                   	pop    %edi
80106f63:	5d                   	pop    %ebp
80106f64:	c3                   	ret    

80106f65 <inb>:
{
80106f65:	55                   	push   %ebp
80106f66:	89 e5                	mov    %esp,%ebp
80106f68:	83 ec 14             	sub    $0x14,%esp
80106f6b:	8b 45 08             	mov    0x8(%ebp),%eax
80106f6e:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80106f72:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
80106f76:	89 c2                	mov    %eax,%edx
80106f78:	ec                   	in     (%dx),%al
80106f79:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80106f7c:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
80106f80:	c9                   	leave  
80106f81:	c3                   	ret    

80106f82 <outb>:
{
80106f82:	55                   	push   %ebp
80106f83:	89 e5                	mov    %esp,%ebp
80106f85:	83 ec 08             	sub    $0x8,%esp
80106f88:	8b 45 08             	mov    0x8(%ebp),%eax
80106f8b:	8b 55 0c             	mov    0xc(%ebp),%edx
80106f8e:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
80106f92:	89 d0                	mov    %edx,%eax
80106f94:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80106f97:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
80106f9b:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
80106f9f:	ee                   	out    %al,(%dx)
}
80106fa0:	90                   	nop
80106fa1:	c9                   	leave  
80106fa2:	c3                   	ret    

80106fa3 <uartinit>:

static int uart;    // is there a uart?

void
uartinit(void)
{
80106fa3:	f3 0f 1e fb          	endbr32 
80106fa7:	55                   	push   %ebp
80106fa8:	89 e5                	mov    %esp,%ebp
80106faa:	83 ec 18             	sub    $0x18,%esp
  char *p;

  // Turn off the FIFO
  outb(COM1+2, 0);
80106fad:	6a 00                	push   $0x0
80106faf:	68 fa 03 00 00       	push   $0x3fa
80106fb4:	e8 c9 ff ff ff       	call   80106f82 <outb>
80106fb9:	83 c4 08             	add    $0x8,%esp
  
  // 9600 baud, 8 data bits, 1 stop bit, parity off.
  outb(COM1+3, 0x80);    // Unlock divisor
80106fbc:	68 80 00 00 00       	push   $0x80
80106fc1:	68 fb 03 00 00       	push   $0x3fb
80106fc6:	e8 b7 ff ff ff       	call   80106f82 <outb>
80106fcb:	83 c4 08             	add    $0x8,%esp
  outb(COM1+0, 115200/9600);
80106fce:	6a 0c                	push   $0xc
80106fd0:	68 f8 03 00 00       	push   $0x3f8
80106fd5:	e8 a8 ff ff ff       	call   80106f82 <outb>
80106fda:	83 c4 08             	add    $0x8,%esp
  outb(COM1+1, 0);
80106fdd:	6a 00                	push   $0x0
80106fdf:	68 f9 03 00 00       	push   $0x3f9
80106fe4:	e8 99 ff ff ff       	call   80106f82 <outb>
80106fe9:	83 c4 08             	add    $0x8,%esp
  outb(COM1+3, 0x03);    // Lock divisor, 8 data bits.
80106fec:	6a 03                	push   $0x3
80106fee:	68 fb 03 00 00       	push   $0x3fb
80106ff3:	e8 8a ff ff ff       	call   80106f82 <outb>
80106ff8:	83 c4 08             	add    $0x8,%esp
  outb(COM1+4, 0);
80106ffb:	6a 00                	push   $0x0
80106ffd:	68 fc 03 00 00       	push   $0x3fc
80107002:	e8 7b ff ff ff       	call   80106f82 <outb>
80107007:	83 c4 08             	add    $0x8,%esp
  outb(COM1+1, 0x01);    // Enable receive interrupts.
8010700a:	6a 01                	push   $0x1
8010700c:	68 f9 03 00 00       	push   $0x3f9
80107011:	e8 6c ff ff ff       	call   80106f82 <outb>
80107016:	83 c4 08             	add    $0x8,%esp

  // If status is 0xFF, no serial port.
  if(inb(COM1+5) == 0xFF)
80107019:	68 fd 03 00 00       	push   $0x3fd
8010701e:	e8 42 ff ff ff       	call   80106f65 <inb>
80107023:	83 c4 04             	add    $0x4,%esp
80107026:	3c ff                	cmp    $0xff,%al
80107028:	74 6e                	je     80107098 <uartinit+0xf5>
    return;
  uart = 1;
8010702a:	c7 05 74 c6 10 80 01 	movl   $0x1,0x8010c674
80107031:	00 00 00 

  // Acknowledge pre-existing interrupt conditions;
  // enable interrupts.
  inb(COM1+2);
80107034:	68 fa 03 00 00       	push   $0x3fa
80107039:	e8 27 ff ff ff       	call   80106f65 <inb>
8010703e:	83 c4 04             	add    $0x4,%esp
  inb(COM1+0);
80107041:	68 f8 03 00 00       	push   $0x3f8
80107046:	e8 1a ff ff ff       	call   80106f65 <inb>
8010704b:	83 c4 04             	add    $0x4,%esp
  picenable(IRQ_COM1);
8010704e:	83 ec 0c             	sub    $0xc,%esp
80107051:	6a 04                	push   $0x4
80107053:	e8 9b d0 ff ff       	call   801040f3 <picenable>
80107058:	83 c4 10             	add    $0x10,%esp
  ioapicenable(IRQ_COM1, 0);
8010705b:	83 ec 08             	sub    $0x8,%esp
8010705e:	6a 00                	push   $0x0
80107060:	6a 04                	push   $0x4
80107062:	e8 6f bb ff ff       	call   80102bd6 <ioapicenable>
80107067:	83 c4 10             	add    $0x10,%esp
  
  // Announce that we're here.
  for(p="xv6...\n"; *p; p++)
8010706a:	c7 45 f4 d4 90 10 80 	movl   $0x801090d4,-0xc(%ebp)
80107071:	eb 19                	jmp    8010708c <uartinit+0xe9>
    uartputc(*p);
80107073:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107076:	0f b6 00             	movzbl (%eax),%eax
80107079:	0f be c0             	movsbl %al,%eax
8010707c:	83 ec 0c             	sub    $0xc,%esp
8010707f:	50                   	push   %eax
80107080:	e8 16 00 00 00       	call   8010709b <uartputc>
80107085:	83 c4 10             	add    $0x10,%esp
  for(p="xv6...\n"; *p; p++)
80107088:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010708c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010708f:	0f b6 00             	movzbl (%eax),%eax
80107092:	84 c0                	test   %al,%al
80107094:	75 dd                	jne    80107073 <uartinit+0xd0>
80107096:	eb 01                	jmp    80107099 <uartinit+0xf6>
    return;
80107098:	90                   	nop
}
80107099:	c9                   	leave  
8010709a:	c3                   	ret    

8010709b <uartputc>:

void
uartputc(int c)
{
8010709b:	f3 0f 1e fb          	endbr32 
8010709f:	55                   	push   %ebp
801070a0:	89 e5                	mov    %esp,%ebp
801070a2:	83 ec 18             	sub    $0x18,%esp
  int i;

  if(!uart)
801070a5:	a1 74 c6 10 80       	mov    0x8010c674,%eax
801070aa:	85 c0                	test   %eax,%eax
801070ac:	74 53                	je     80107101 <uartputc+0x66>
    return;
  for(i = 0; i < 128 && !(inb(COM1+5) & 0x20); i++)
801070ae:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801070b5:	eb 11                	jmp    801070c8 <uartputc+0x2d>
    microdelay(10);
801070b7:	83 ec 0c             	sub    $0xc,%esp
801070ba:	6a 0a                	push   $0xa
801070bc:	e8 c9 c0 ff ff       	call   8010318a <microdelay>
801070c1:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < 128 && !(inb(COM1+5) & 0x20); i++)
801070c4:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801070c8:	83 7d f4 7f          	cmpl   $0x7f,-0xc(%ebp)
801070cc:	7f 1a                	jg     801070e8 <uartputc+0x4d>
801070ce:	83 ec 0c             	sub    $0xc,%esp
801070d1:	68 fd 03 00 00       	push   $0x3fd
801070d6:	e8 8a fe ff ff       	call   80106f65 <inb>
801070db:	83 c4 10             	add    $0x10,%esp
801070de:	0f b6 c0             	movzbl %al,%eax
801070e1:	83 e0 20             	and    $0x20,%eax
801070e4:	85 c0                	test   %eax,%eax
801070e6:	74 cf                	je     801070b7 <uartputc+0x1c>
  outb(COM1+0, c);
801070e8:	8b 45 08             	mov    0x8(%ebp),%eax
801070eb:	0f b6 c0             	movzbl %al,%eax
801070ee:	83 ec 08             	sub    $0x8,%esp
801070f1:	50                   	push   %eax
801070f2:	68 f8 03 00 00       	push   $0x3f8
801070f7:	e8 86 fe ff ff       	call   80106f82 <outb>
801070fc:	83 c4 10             	add    $0x10,%esp
801070ff:	eb 01                	jmp    80107102 <uartputc+0x67>
    return;
80107101:	90                   	nop
}
80107102:	c9                   	leave  
80107103:	c3                   	ret    

80107104 <uartgetc>:

static int
uartgetc(void)
{
80107104:	f3 0f 1e fb          	endbr32 
80107108:	55                   	push   %ebp
80107109:	89 e5                	mov    %esp,%ebp
  if(!uart)
8010710b:	a1 74 c6 10 80       	mov    0x8010c674,%eax
80107110:	85 c0                	test   %eax,%eax
80107112:	75 07                	jne    8010711b <uartgetc+0x17>
    return -1;
80107114:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80107119:	eb 2e                	jmp    80107149 <uartgetc+0x45>
  if(!(inb(COM1+5) & 0x01))
8010711b:	68 fd 03 00 00       	push   $0x3fd
80107120:	e8 40 fe ff ff       	call   80106f65 <inb>
80107125:	83 c4 04             	add    $0x4,%esp
80107128:	0f b6 c0             	movzbl %al,%eax
8010712b:	83 e0 01             	and    $0x1,%eax
8010712e:	85 c0                	test   %eax,%eax
80107130:	75 07                	jne    80107139 <uartgetc+0x35>
    return -1;
80107132:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80107137:	eb 10                	jmp    80107149 <uartgetc+0x45>
  return inb(COM1+0);
80107139:	68 f8 03 00 00       	push   $0x3f8
8010713e:	e8 22 fe ff ff       	call   80106f65 <inb>
80107143:	83 c4 04             	add    $0x4,%esp
80107146:	0f b6 c0             	movzbl %al,%eax
}
80107149:	c9                   	leave  
8010714a:	c3                   	ret    

8010714b <uartintr>:

void
uartintr(void)
{
8010714b:	f3 0f 1e fb          	endbr32 
8010714f:	55                   	push   %ebp
80107150:	89 e5                	mov    %esp,%ebp
80107152:	83 ec 08             	sub    $0x8,%esp
  consoleintr(uartgetc);
80107155:	83 ec 0c             	sub    $0xc,%esp
80107158:	68 04 71 10 80       	push   $0x80107104
8010715d:	e8 dc 96 ff ff       	call   8010083e <consoleintr>
80107162:	83 c4 10             	add    $0x10,%esp
}
80107165:	90                   	nop
80107166:	c9                   	leave  
80107167:	c3                   	ret    

80107168 <vector0>:
# generated by vectors.pl - do not edit
# handlers
.globl alltraps
.globl vector0
vector0:
  pushl $0
80107168:	6a 00                	push   $0x0
  pushl $0
8010716a:	6a 00                	push   $0x0
  jmp alltraps
8010716c:	e9 b9 f8 ff ff       	jmp    80106a2a <alltraps>

80107171 <vector1>:
.globl vector1
vector1:
  pushl $0
80107171:	6a 00                	push   $0x0
  pushl $1
80107173:	6a 01                	push   $0x1
  jmp alltraps
80107175:	e9 b0 f8 ff ff       	jmp    80106a2a <alltraps>

8010717a <vector2>:
.globl vector2
vector2:
  pushl $0
8010717a:	6a 00                	push   $0x0
  pushl $2
8010717c:	6a 02                	push   $0x2
  jmp alltraps
8010717e:	e9 a7 f8 ff ff       	jmp    80106a2a <alltraps>

80107183 <vector3>:
.globl vector3
vector3:
  pushl $0
80107183:	6a 00                	push   $0x0
  pushl $3
80107185:	6a 03                	push   $0x3
  jmp alltraps
80107187:	e9 9e f8 ff ff       	jmp    80106a2a <alltraps>

8010718c <vector4>:
.globl vector4
vector4:
  pushl $0
8010718c:	6a 00                	push   $0x0
  pushl $4
8010718e:	6a 04                	push   $0x4
  jmp alltraps
80107190:	e9 95 f8 ff ff       	jmp    80106a2a <alltraps>

80107195 <vector5>:
.globl vector5
vector5:
  pushl $0
80107195:	6a 00                	push   $0x0
  pushl $5
80107197:	6a 05                	push   $0x5
  jmp alltraps
80107199:	e9 8c f8 ff ff       	jmp    80106a2a <alltraps>

8010719e <vector6>:
.globl vector6
vector6:
  pushl $0
8010719e:	6a 00                	push   $0x0
  pushl $6
801071a0:	6a 06                	push   $0x6
  jmp alltraps
801071a2:	e9 83 f8 ff ff       	jmp    80106a2a <alltraps>

801071a7 <vector7>:
.globl vector7
vector7:
  pushl $0
801071a7:	6a 00                	push   $0x0
  pushl $7
801071a9:	6a 07                	push   $0x7
  jmp alltraps
801071ab:	e9 7a f8 ff ff       	jmp    80106a2a <alltraps>

801071b0 <vector8>:
.globl vector8
vector8:
  pushl $8
801071b0:	6a 08                	push   $0x8
  jmp alltraps
801071b2:	e9 73 f8 ff ff       	jmp    80106a2a <alltraps>

801071b7 <vector9>:
.globl vector9
vector9:
  pushl $0
801071b7:	6a 00                	push   $0x0
  pushl $9
801071b9:	6a 09                	push   $0x9
  jmp alltraps
801071bb:	e9 6a f8 ff ff       	jmp    80106a2a <alltraps>

801071c0 <vector10>:
.globl vector10
vector10:
  pushl $10
801071c0:	6a 0a                	push   $0xa
  jmp alltraps
801071c2:	e9 63 f8 ff ff       	jmp    80106a2a <alltraps>

801071c7 <vector11>:
.globl vector11
vector11:
  pushl $11
801071c7:	6a 0b                	push   $0xb
  jmp alltraps
801071c9:	e9 5c f8 ff ff       	jmp    80106a2a <alltraps>

801071ce <vector12>:
.globl vector12
vector12:
  pushl $12
801071ce:	6a 0c                	push   $0xc
  jmp alltraps
801071d0:	e9 55 f8 ff ff       	jmp    80106a2a <alltraps>

801071d5 <vector13>:
.globl vector13
vector13:
  pushl $13
801071d5:	6a 0d                	push   $0xd
  jmp alltraps
801071d7:	e9 4e f8 ff ff       	jmp    80106a2a <alltraps>

801071dc <vector14>:
.globl vector14
vector14:
  pushl $14
801071dc:	6a 0e                	push   $0xe
  jmp alltraps
801071de:	e9 47 f8 ff ff       	jmp    80106a2a <alltraps>

801071e3 <vector15>:
.globl vector15
vector15:
  pushl $0
801071e3:	6a 00                	push   $0x0
  pushl $15
801071e5:	6a 0f                	push   $0xf
  jmp alltraps
801071e7:	e9 3e f8 ff ff       	jmp    80106a2a <alltraps>

801071ec <vector16>:
.globl vector16
vector16:
  pushl $0
801071ec:	6a 00                	push   $0x0
  pushl $16
801071ee:	6a 10                	push   $0x10
  jmp alltraps
801071f0:	e9 35 f8 ff ff       	jmp    80106a2a <alltraps>

801071f5 <vector17>:
.globl vector17
vector17:
  pushl $17
801071f5:	6a 11                	push   $0x11
  jmp alltraps
801071f7:	e9 2e f8 ff ff       	jmp    80106a2a <alltraps>

801071fc <vector18>:
.globl vector18
vector18:
  pushl $0
801071fc:	6a 00                	push   $0x0
  pushl $18
801071fe:	6a 12                	push   $0x12
  jmp alltraps
80107200:	e9 25 f8 ff ff       	jmp    80106a2a <alltraps>

80107205 <vector19>:
.globl vector19
vector19:
  pushl $0
80107205:	6a 00                	push   $0x0
  pushl $19
80107207:	6a 13                	push   $0x13
  jmp alltraps
80107209:	e9 1c f8 ff ff       	jmp    80106a2a <alltraps>

8010720e <vector20>:
.globl vector20
vector20:
  pushl $0
8010720e:	6a 00                	push   $0x0
  pushl $20
80107210:	6a 14                	push   $0x14
  jmp alltraps
80107212:	e9 13 f8 ff ff       	jmp    80106a2a <alltraps>

80107217 <vector21>:
.globl vector21
vector21:
  pushl $0
80107217:	6a 00                	push   $0x0
  pushl $21
80107219:	6a 15                	push   $0x15
  jmp alltraps
8010721b:	e9 0a f8 ff ff       	jmp    80106a2a <alltraps>

80107220 <vector22>:
.globl vector22
vector22:
  pushl $0
80107220:	6a 00                	push   $0x0
  pushl $22
80107222:	6a 16                	push   $0x16
  jmp alltraps
80107224:	e9 01 f8 ff ff       	jmp    80106a2a <alltraps>

80107229 <vector23>:
.globl vector23
vector23:
  pushl $0
80107229:	6a 00                	push   $0x0
  pushl $23
8010722b:	6a 17                	push   $0x17
  jmp alltraps
8010722d:	e9 f8 f7 ff ff       	jmp    80106a2a <alltraps>

80107232 <vector24>:
.globl vector24
vector24:
  pushl $0
80107232:	6a 00                	push   $0x0
  pushl $24
80107234:	6a 18                	push   $0x18
  jmp alltraps
80107236:	e9 ef f7 ff ff       	jmp    80106a2a <alltraps>

8010723b <vector25>:
.globl vector25
vector25:
  pushl $0
8010723b:	6a 00                	push   $0x0
  pushl $25
8010723d:	6a 19                	push   $0x19
  jmp alltraps
8010723f:	e9 e6 f7 ff ff       	jmp    80106a2a <alltraps>

80107244 <vector26>:
.globl vector26
vector26:
  pushl $0
80107244:	6a 00                	push   $0x0
  pushl $26
80107246:	6a 1a                	push   $0x1a
  jmp alltraps
80107248:	e9 dd f7 ff ff       	jmp    80106a2a <alltraps>

8010724d <vector27>:
.globl vector27
vector27:
  pushl $0
8010724d:	6a 00                	push   $0x0
  pushl $27
8010724f:	6a 1b                	push   $0x1b
  jmp alltraps
80107251:	e9 d4 f7 ff ff       	jmp    80106a2a <alltraps>

80107256 <vector28>:
.globl vector28
vector28:
  pushl $0
80107256:	6a 00                	push   $0x0
  pushl $28
80107258:	6a 1c                	push   $0x1c
  jmp alltraps
8010725a:	e9 cb f7 ff ff       	jmp    80106a2a <alltraps>

8010725f <vector29>:
.globl vector29
vector29:
  pushl $0
8010725f:	6a 00                	push   $0x0
  pushl $29
80107261:	6a 1d                	push   $0x1d
  jmp alltraps
80107263:	e9 c2 f7 ff ff       	jmp    80106a2a <alltraps>

80107268 <vector30>:
.globl vector30
vector30:
  pushl $0
80107268:	6a 00                	push   $0x0
  pushl $30
8010726a:	6a 1e                	push   $0x1e
  jmp alltraps
8010726c:	e9 b9 f7 ff ff       	jmp    80106a2a <alltraps>

80107271 <vector31>:
.globl vector31
vector31:
  pushl $0
80107271:	6a 00                	push   $0x0
  pushl $31
80107273:	6a 1f                	push   $0x1f
  jmp alltraps
80107275:	e9 b0 f7 ff ff       	jmp    80106a2a <alltraps>

8010727a <vector32>:
.globl vector32
vector32:
  pushl $0
8010727a:	6a 00                	push   $0x0
  pushl $32
8010727c:	6a 20                	push   $0x20
  jmp alltraps
8010727e:	e9 a7 f7 ff ff       	jmp    80106a2a <alltraps>

80107283 <vector33>:
.globl vector33
vector33:
  pushl $0
80107283:	6a 00                	push   $0x0
  pushl $33
80107285:	6a 21                	push   $0x21
  jmp alltraps
80107287:	e9 9e f7 ff ff       	jmp    80106a2a <alltraps>

8010728c <vector34>:
.globl vector34
vector34:
  pushl $0
8010728c:	6a 00                	push   $0x0
  pushl $34
8010728e:	6a 22                	push   $0x22
  jmp alltraps
80107290:	e9 95 f7 ff ff       	jmp    80106a2a <alltraps>

80107295 <vector35>:
.globl vector35
vector35:
  pushl $0
80107295:	6a 00                	push   $0x0
  pushl $35
80107297:	6a 23                	push   $0x23
  jmp alltraps
80107299:	e9 8c f7 ff ff       	jmp    80106a2a <alltraps>

8010729e <vector36>:
.globl vector36
vector36:
  pushl $0
8010729e:	6a 00                	push   $0x0
  pushl $36
801072a0:	6a 24                	push   $0x24
  jmp alltraps
801072a2:	e9 83 f7 ff ff       	jmp    80106a2a <alltraps>

801072a7 <vector37>:
.globl vector37
vector37:
  pushl $0
801072a7:	6a 00                	push   $0x0
  pushl $37
801072a9:	6a 25                	push   $0x25
  jmp alltraps
801072ab:	e9 7a f7 ff ff       	jmp    80106a2a <alltraps>

801072b0 <vector38>:
.globl vector38
vector38:
  pushl $0
801072b0:	6a 00                	push   $0x0
  pushl $38
801072b2:	6a 26                	push   $0x26
  jmp alltraps
801072b4:	e9 71 f7 ff ff       	jmp    80106a2a <alltraps>

801072b9 <vector39>:
.globl vector39
vector39:
  pushl $0
801072b9:	6a 00                	push   $0x0
  pushl $39
801072bb:	6a 27                	push   $0x27
  jmp alltraps
801072bd:	e9 68 f7 ff ff       	jmp    80106a2a <alltraps>

801072c2 <vector40>:
.globl vector40
vector40:
  pushl $0
801072c2:	6a 00                	push   $0x0
  pushl $40
801072c4:	6a 28                	push   $0x28
  jmp alltraps
801072c6:	e9 5f f7 ff ff       	jmp    80106a2a <alltraps>

801072cb <vector41>:
.globl vector41
vector41:
  pushl $0
801072cb:	6a 00                	push   $0x0
  pushl $41
801072cd:	6a 29                	push   $0x29
  jmp alltraps
801072cf:	e9 56 f7 ff ff       	jmp    80106a2a <alltraps>

801072d4 <vector42>:
.globl vector42
vector42:
  pushl $0
801072d4:	6a 00                	push   $0x0
  pushl $42
801072d6:	6a 2a                	push   $0x2a
  jmp alltraps
801072d8:	e9 4d f7 ff ff       	jmp    80106a2a <alltraps>

801072dd <vector43>:
.globl vector43
vector43:
  pushl $0
801072dd:	6a 00                	push   $0x0
  pushl $43
801072df:	6a 2b                	push   $0x2b
  jmp alltraps
801072e1:	e9 44 f7 ff ff       	jmp    80106a2a <alltraps>

801072e6 <vector44>:
.globl vector44
vector44:
  pushl $0
801072e6:	6a 00                	push   $0x0
  pushl $44
801072e8:	6a 2c                	push   $0x2c
  jmp alltraps
801072ea:	e9 3b f7 ff ff       	jmp    80106a2a <alltraps>

801072ef <vector45>:
.globl vector45
vector45:
  pushl $0
801072ef:	6a 00                	push   $0x0
  pushl $45
801072f1:	6a 2d                	push   $0x2d
  jmp alltraps
801072f3:	e9 32 f7 ff ff       	jmp    80106a2a <alltraps>

801072f8 <vector46>:
.globl vector46
vector46:
  pushl $0
801072f8:	6a 00                	push   $0x0
  pushl $46
801072fa:	6a 2e                	push   $0x2e
  jmp alltraps
801072fc:	e9 29 f7 ff ff       	jmp    80106a2a <alltraps>

80107301 <vector47>:
.globl vector47
vector47:
  pushl $0
80107301:	6a 00                	push   $0x0
  pushl $47
80107303:	6a 2f                	push   $0x2f
  jmp alltraps
80107305:	e9 20 f7 ff ff       	jmp    80106a2a <alltraps>

8010730a <vector48>:
.globl vector48
vector48:
  pushl $0
8010730a:	6a 00                	push   $0x0
  pushl $48
8010730c:	6a 30                	push   $0x30
  jmp alltraps
8010730e:	e9 17 f7 ff ff       	jmp    80106a2a <alltraps>

80107313 <vector49>:
.globl vector49
vector49:
  pushl $0
80107313:	6a 00                	push   $0x0
  pushl $49
80107315:	6a 31                	push   $0x31
  jmp alltraps
80107317:	e9 0e f7 ff ff       	jmp    80106a2a <alltraps>

8010731c <vector50>:
.globl vector50
vector50:
  pushl $0
8010731c:	6a 00                	push   $0x0
  pushl $50
8010731e:	6a 32                	push   $0x32
  jmp alltraps
80107320:	e9 05 f7 ff ff       	jmp    80106a2a <alltraps>

80107325 <vector51>:
.globl vector51
vector51:
  pushl $0
80107325:	6a 00                	push   $0x0
  pushl $51
80107327:	6a 33                	push   $0x33
  jmp alltraps
80107329:	e9 fc f6 ff ff       	jmp    80106a2a <alltraps>

8010732e <vector52>:
.globl vector52
vector52:
  pushl $0
8010732e:	6a 00                	push   $0x0
  pushl $52
80107330:	6a 34                	push   $0x34
  jmp alltraps
80107332:	e9 f3 f6 ff ff       	jmp    80106a2a <alltraps>

80107337 <vector53>:
.globl vector53
vector53:
  pushl $0
80107337:	6a 00                	push   $0x0
  pushl $53
80107339:	6a 35                	push   $0x35
  jmp alltraps
8010733b:	e9 ea f6 ff ff       	jmp    80106a2a <alltraps>

80107340 <vector54>:
.globl vector54
vector54:
  pushl $0
80107340:	6a 00                	push   $0x0
  pushl $54
80107342:	6a 36                	push   $0x36
  jmp alltraps
80107344:	e9 e1 f6 ff ff       	jmp    80106a2a <alltraps>

80107349 <vector55>:
.globl vector55
vector55:
  pushl $0
80107349:	6a 00                	push   $0x0
  pushl $55
8010734b:	6a 37                	push   $0x37
  jmp alltraps
8010734d:	e9 d8 f6 ff ff       	jmp    80106a2a <alltraps>

80107352 <vector56>:
.globl vector56
vector56:
  pushl $0
80107352:	6a 00                	push   $0x0
  pushl $56
80107354:	6a 38                	push   $0x38
  jmp alltraps
80107356:	e9 cf f6 ff ff       	jmp    80106a2a <alltraps>

8010735b <vector57>:
.globl vector57
vector57:
  pushl $0
8010735b:	6a 00                	push   $0x0
  pushl $57
8010735d:	6a 39                	push   $0x39
  jmp alltraps
8010735f:	e9 c6 f6 ff ff       	jmp    80106a2a <alltraps>

80107364 <vector58>:
.globl vector58
vector58:
  pushl $0
80107364:	6a 00                	push   $0x0
  pushl $58
80107366:	6a 3a                	push   $0x3a
  jmp alltraps
80107368:	e9 bd f6 ff ff       	jmp    80106a2a <alltraps>

8010736d <vector59>:
.globl vector59
vector59:
  pushl $0
8010736d:	6a 00                	push   $0x0
  pushl $59
8010736f:	6a 3b                	push   $0x3b
  jmp alltraps
80107371:	e9 b4 f6 ff ff       	jmp    80106a2a <alltraps>

80107376 <vector60>:
.globl vector60
vector60:
  pushl $0
80107376:	6a 00                	push   $0x0
  pushl $60
80107378:	6a 3c                	push   $0x3c
  jmp alltraps
8010737a:	e9 ab f6 ff ff       	jmp    80106a2a <alltraps>

8010737f <vector61>:
.globl vector61
vector61:
  pushl $0
8010737f:	6a 00                	push   $0x0
  pushl $61
80107381:	6a 3d                	push   $0x3d
  jmp alltraps
80107383:	e9 a2 f6 ff ff       	jmp    80106a2a <alltraps>

80107388 <vector62>:
.globl vector62
vector62:
  pushl $0
80107388:	6a 00                	push   $0x0
  pushl $62
8010738a:	6a 3e                	push   $0x3e
  jmp alltraps
8010738c:	e9 99 f6 ff ff       	jmp    80106a2a <alltraps>

80107391 <vector63>:
.globl vector63
vector63:
  pushl $0
80107391:	6a 00                	push   $0x0
  pushl $63
80107393:	6a 3f                	push   $0x3f
  jmp alltraps
80107395:	e9 90 f6 ff ff       	jmp    80106a2a <alltraps>

8010739a <vector64>:
.globl vector64
vector64:
  pushl $0
8010739a:	6a 00                	push   $0x0
  pushl $64
8010739c:	6a 40                	push   $0x40
  jmp alltraps
8010739e:	e9 87 f6 ff ff       	jmp    80106a2a <alltraps>

801073a3 <vector65>:
.globl vector65
vector65:
  pushl $0
801073a3:	6a 00                	push   $0x0
  pushl $65
801073a5:	6a 41                	push   $0x41
  jmp alltraps
801073a7:	e9 7e f6 ff ff       	jmp    80106a2a <alltraps>

801073ac <vector66>:
.globl vector66
vector66:
  pushl $0
801073ac:	6a 00                	push   $0x0
  pushl $66
801073ae:	6a 42                	push   $0x42
  jmp alltraps
801073b0:	e9 75 f6 ff ff       	jmp    80106a2a <alltraps>

801073b5 <vector67>:
.globl vector67
vector67:
  pushl $0
801073b5:	6a 00                	push   $0x0
  pushl $67
801073b7:	6a 43                	push   $0x43
  jmp alltraps
801073b9:	e9 6c f6 ff ff       	jmp    80106a2a <alltraps>

801073be <vector68>:
.globl vector68
vector68:
  pushl $0
801073be:	6a 00                	push   $0x0
  pushl $68
801073c0:	6a 44                	push   $0x44
  jmp alltraps
801073c2:	e9 63 f6 ff ff       	jmp    80106a2a <alltraps>

801073c7 <vector69>:
.globl vector69
vector69:
  pushl $0
801073c7:	6a 00                	push   $0x0
  pushl $69
801073c9:	6a 45                	push   $0x45
  jmp alltraps
801073cb:	e9 5a f6 ff ff       	jmp    80106a2a <alltraps>

801073d0 <vector70>:
.globl vector70
vector70:
  pushl $0
801073d0:	6a 00                	push   $0x0
  pushl $70
801073d2:	6a 46                	push   $0x46
  jmp alltraps
801073d4:	e9 51 f6 ff ff       	jmp    80106a2a <alltraps>

801073d9 <vector71>:
.globl vector71
vector71:
  pushl $0
801073d9:	6a 00                	push   $0x0
  pushl $71
801073db:	6a 47                	push   $0x47
  jmp alltraps
801073dd:	e9 48 f6 ff ff       	jmp    80106a2a <alltraps>

801073e2 <vector72>:
.globl vector72
vector72:
  pushl $0
801073e2:	6a 00                	push   $0x0
  pushl $72
801073e4:	6a 48                	push   $0x48
  jmp alltraps
801073e6:	e9 3f f6 ff ff       	jmp    80106a2a <alltraps>

801073eb <vector73>:
.globl vector73
vector73:
  pushl $0
801073eb:	6a 00                	push   $0x0
  pushl $73
801073ed:	6a 49                	push   $0x49
  jmp alltraps
801073ef:	e9 36 f6 ff ff       	jmp    80106a2a <alltraps>

801073f4 <vector74>:
.globl vector74
vector74:
  pushl $0
801073f4:	6a 00                	push   $0x0
  pushl $74
801073f6:	6a 4a                	push   $0x4a
  jmp alltraps
801073f8:	e9 2d f6 ff ff       	jmp    80106a2a <alltraps>

801073fd <vector75>:
.globl vector75
vector75:
  pushl $0
801073fd:	6a 00                	push   $0x0
  pushl $75
801073ff:	6a 4b                	push   $0x4b
  jmp alltraps
80107401:	e9 24 f6 ff ff       	jmp    80106a2a <alltraps>

80107406 <vector76>:
.globl vector76
vector76:
  pushl $0
80107406:	6a 00                	push   $0x0
  pushl $76
80107408:	6a 4c                	push   $0x4c
  jmp alltraps
8010740a:	e9 1b f6 ff ff       	jmp    80106a2a <alltraps>

8010740f <vector77>:
.globl vector77
vector77:
  pushl $0
8010740f:	6a 00                	push   $0x0
  pushl $77
80107411:	6a 4d                	push   $0x4d
  jmp alltraps
80107413:	e9 12 f6 ff ff       	jmp    80106a2a <alltraps>

80107418 <vector78>:
.globl vector78
vector78:
  pushl $0
80107418:	6a 00                	push   $0x0
  pushl $78
8010741a:	6a 4e                	push   $0x4e
  jmp alltraps
8010741c:	e9 09 f6 ff ff       	jmp    80106a2a <alltraps>

80107421 <vector79>:
.globl vector79
vector79:
  pushl $0
80107421:	6a 00                	push   $0x0
  pushl $79
80107423:	6a 4f                	push   $0x4f
  jmp alltraps
80107425:	e9 00 f6 ff ff       	jmp    80106a2a <alltraps>

8010742a <vector80>:
.globl vector80
vector80:
  pushl $0
8010742a:	6a 00                	push   $0x0
  pushl $80
8010742c:	6a 50                	push   $0x50
  jmp alltraps
8010742e:	e9 f7 f5 ff ff       	jmp    80106a2a <alltraps>

80107433 <vector81>:
.globl vector81
vector81:
  pushl $0
80107433:	6a 00                	push   $0x0
  pushl $81
80107435:	6a 51                	push   $0x51
  jmp alltraps
80107437:	e9 ee f5 ff ff       	jmp    80106a2a <alltraps>

8010743c <vector82>:
.globl vector82
vector82:
  pushl $0
8010743c:	6a 00                	push   $0x0
  pushl $82
8010743e:	6a 52                	push   $0x52
  jmp alltraps
80107440:	e9 e5 f5 ff ff       	jmp    80106a2a <alltraps>

80107445 <vector83>:
.globl vector83
vector83:
  pushl $0
80107445:	6a 00                	push   $0x0
  pushl $83
80107447:	6a 53                	push   $0x53
  jmp alltraps
80107449:	e9 dc f5 ff ff       	jmp    80106a2a <alltraps>

8010744e <vector84>:
.globl vector84
vector84:
  pushl $0
8010744e:	6a 00                	push   $0x0
  pushl $84
80107450:	6a 54                	push   $0x54
  jmp alltraps
80107452:	e9 d3 f5 ff ff       	jmp    80106a2a <alltraps>

80107457 <vector85>:
.globl vector85
vector85:
  pushl $0
80107457:	6a 00                	push   $0x0
  pushl $85
80107459:	6a 55                	push   $0x55
  jmp alltraps
8010745b:	e9 ca f5 ff ff       	jmp    80106a2a <alltraps>

80107460 <vector86>:
.globl vector86
vector86:
  pushl $0
80107460:	6a 00                	push   $0x0
  pushl $86
80107462:	6a 56                	push   $0x56
  jmp alltraps
80107464:	e9 c1 f5 ff ff       	jmp    80106a2a <alltraps>

80107469 <vector87>:
.globl vector87
vector87:
  pushl $0
80107469:	6a 00                	push   $0x0
  pushl $87
8010746b:	6a 57                	push   $0x57
  jmp alltraps
8010746d:	e9 b8 f5 ff ff       	jmp    80106a2a <alltraps>

80107472 <vector88>:
.globl vector88
vector88:
  pushl $0
80107472:	6a 00                	push   $0x0
  pushl $88
80107474:	6a 58                	push   $0x58
  jmp alltraps
80107476:	e9 af f5 ff ff       	jmp    80106a2a <alltraps>

8010747b <vector89>:
.globl vector89
vector89:
  pushl $0
8010747b:	6a 00                	push   $0x0
  pushl $89
8010747d:	6a 59                	push   $0x59
  jmp alltraps
8010747f:	e9 a6 f5 ff ff       	jmp    80106a2a <alltraps>

80107484 <vector90>:
.globl vector90
vector90:
  pushl $0
80107484:	6a 00                	push   $0x0
  pushl $90
80107486:	6a 5a                	push   $0x5a
  jmp alltraps
80107488:	e9 9d f5 ff ff       	jmp    80106a2a <alltraps>

8010748d <vector91>:
.globl vector91
vector91:
  pushl $0
8010748d:	6a 00                	push   $0x0
  pushl $91
8010748f:	6a 5b                	push   $0x5b
  jmp alltraps
80107491:	e9 94 f5 ff ff       	jmp    80106a2a <alltraps>

80107496 <vector92>:
.globl vector92
vector92:
  pushl $0
80107496:	6a 00                	push   $0x0
  pushl $92
80107498:	6a 5c                	push   $0x5c
  jmp alltraps
8010749a:	e9 8b f5 ff ff       	jmp    80106a2a <alltraps>

8010749f <vector93>:
.globl vector93
vector93:
  pushl $0
8010749f:	6a 00                	push   $0x0
  pushl $93
801074a1:	6a 5d                	push   $0x5d
  jmp alltraps
801074a3:	e9 82 f5 ff ff       	jmp    80106a2a <alltraps>

801074a8 <vector94>:
.globl vector94
vector94:
  pushl $0
801074a8:	6a 00                	push   $0x0
  pushl $94
801074aa:	6a 5e                	push   $0x5e
  jmp alltraps
801074ac:	e9 79 f5 ff ff       	jmp    80106a2a <alltraps>

801074b1 <vector95>:
.globl vector95
vector95:
  pushl $0
801074b1:	6a 00                	push   $0x0
  pushl $95
801074b3:	6a 5f                	push   $0x5f
  jmp alltraps
801074b5:	e9 70 f5 ff ff       	jmp    80106a2a <alltraps>

801074ba <vector96>:
.globl vector96
vector96:
  pushl $0
801074ba:	6a 00                	push   $0x0
  pushl $96
801074bc:	6a 60                	push   $0x60
  jmp alltraps
801074be:	e9 67 f5 ff ff       	jmp    80106a2a <alltraps>

801074c3 <vector97>:
.globl vector97
vector97:
  pushl $0
801074c3:	6a 00                	push   $0x0
  pushl $97
801074c5:	6a 61                	push   $0x61
  jmp alltraps
801074c7:	e9 5e f5 ff ff       	jmp    80106a2a <alltraps>

801074cc <vector98>:
.globl vector98
vector98:
  pushl $0
801074cc:	6a 00                	push   $0x0
  pushl $98
801074ce:	6a 62                	push   $0x62
  jmp alltraps
801074d0:	e9 55 f5 ff ff       	jmp    80106a2a <alltraps>

801074d5 <vector99>:
.globl vector99
vector99:
  pushl $0
801074d5:	6a 00                	push   $0x0
  pushl $99
801074d7:	6a 63                	push   $0x63
  jmp alltraps
801074d9:	e9 4c f5 ff ff       	jmp    80106a2a <alltraps>

801074de <vector100>:
.globl vector100
vector100:
  pushl $0
801074de:	6a 00                	push   $0x0
  pushl $100
801074e0:	6a 64                	push   $0x64
  jmp alltraps
801074e2:	e9 43 f5 ff ff       	jmp    80106a2a <alltraps>

801074e7 <vector101>:
.globl vector101
vector101:
  pushl $0
801074e7:	6a 00                	push   $0x0
  pushl $101
801074e9:	6a 65                	push   $0x65
  jmp alltraps
801074eb:	e9 3a f5 ff ff       	jmp    80106a2a <alltraps>

801074f0 <vector102>:
.globl vector102
vector102:
  pushl $0
801074f0:	6a 00                	push   $0x0
  pushl $102
801074f2:	6a 66                	push   $0x66
  jmp alltraps
801074f4:	e9 31 f5 ff ff       	jmp    80106a2a <alltraps>

801074f9 <vector103>:
.globl vector103
vector103:
  pushl $0
801074f9:	6a 00                	push   $0x0
  pushl $103
801074fb:	6a 67                	push   $0x67
  jmp alltraps
801074fd:	e9 28 f5 ff ff       	jmp    80106a2a <alltraps>

80107502 <vector104>:
.globl vector104
vector104:
  pushl $0
80107502:	6a 00                	push   $0x0
  pushl $104
80107504:	6a 68                	push   $0x68
  jmp alltraps
80107506:	e9 1f f5 ff ff       	jmp    80106a2a <alltraps>

8010750b <vector105>:
.globl vector105
vector105:
  pushl $0
8010750b:	6a 00                	push   $0x0
  pushl $105
8010750d:	6a 69                	push   $0x69
  jmp alltraps
8010750f:	e9 16 f5 ff ff       	jmp    80106a2a <alltraps>

80107514 <vector106>:
.globl vector106
vector106:
  pushl $0
80107514:	6a 00                	push   $0x0
  pushl $106
80107516:	6a 6a                	push   $0x6a
  jmp alltraps
80107518:	e9 0d f5 ff ff       	jmp    80106a2a <alltraps>

8010751d <vector107>:
.globl vector107
vector107:
  pushl $0
8010751d:	6a 00                	push   $0x0
  pushl $107
8010751f:	6a 6b                	push   $0x6b
  jmp alltraps
80107521:	e9 04 f5 ff ff       	jmp    80106a2a <alltraps>

80107526 <vector108>:
.globl vector108
vector108:
  pushl $0
80107526:	6a 00                	push   $0x0
  pushl $108
80107528:	6a 6c                	push   $0x6c
  jmp alltraps
8010752a:	e9 fb f4 ff ff       	jmp    80106a2a <alltraps>

8010752f <vector109>:
.globl vector109
vector109:
  pushl $0
8010752f:	6a 00                	push   $0x0
  pushl $109
80107531:	6a 6d                	push   $0x6d
  jmp alltraps
80107533:	e9 f2 f4 ff ff       	jmp    80106a2a <alltraps>

80107538 <vector110>:
.globl vector110
vector110:
  pushl $0
80107538:	6a 00                	push   $0x0
  pushl $110
8010753a:	6a 6e                	push   $0x6e
  jmp alltraps
8010753c:	e9 e9 f4 ff ff       	jmp    80106a2a <alltraps>

80107541 <vector111>:
.globl vector111
vector111:
  pushl $0
80107541:	6a 00                	push   $0x0
  pushl $111
80107543:	6a 6f                	push   $0x6f
  jmp alltraps
80107545:	e9 e0 f4 ff ff       	jmp    80106a2a <alltraps>

8010754a <vector112>:
.globl vector112
vector112:
  pushl $0
8010754a:	6a 00                	push   $0x0
  pushl $112
8010754c:	6a 70                	push   $0x70
  jmp alltraps
8010754e:	e9 d7 f4 ff ff       	jmp    80106a2a <alltraps>

80107553 <vector113>:
.globl vector113
vector113:
  pushl $0
80107553:	6a 00                	push   $0x0
  pushl $113
80107555:	6a 71                	push   $0x71
  jmp alltraps
80107557:	e9 ce f4 ff ff       	jmp    80106a2a <alltraps>

8010755c <vector114>:
.globl vector114
vector114:
  pushl $0
8010755c:	6a 00                	push   $0x0
  pushl $114
8010755e:	6a 72                	push   $0x72
  jmp alltraps
80107560:	e9 c5 f4 ff ff       	jmp    80106a2a <alltraps>

80107565 <vector115>:
.globl vector115
vector115:
  pushl $0
80107565:	6a 00                	push   $0x0
  pushl $115
80107567:	6a 73                	push   $0x73
  jmp alltraps
80107569:	e9 bc f4 ff ff       	jmp    80106a2a <alltraps>

8010756e <vector116>:
.globl vector116
vector116:
  pushl $0
8010756e:	6a 00                	push   $0x0
  pushl $116
80107570:	6a 74                	push   $0x74
  jmp alltraps
80107572:	e9 b3 f4 ff ff       	jmp    80106a2a <alltraps>

80107577 <vector117>:
.globl vector117
vector117:
  pushl $0
80107577:	6a 00                	push   $0x0
  pushl $117
80107579:	6a 75                	push   $0x75
  jmp alltraps
8010757b:	e9 aa f4 ff ff       	jmp    80106a2a <alltraps>

80107580 <vector118>:
.globl vector118
vector118:
  pushl $0
80107580:	6a 00                	push   $0x0
  pushl $118
80107582:	6a 76                	push   $0x76
  jmp alltraps
80107584:	e9 a1 f4 ff ff       	jmp    80106a2a <alltraps>

80107589 <vector119>:
.globl vector119
vector119:
  pushl $0
80107589:	6a 00                	push   $0x0
  pushl $119
8010758b:	6a 77                	push   $0x77
  jmp alltraps
8010758d:	e9 98 f4 ff ff       	jmp    80106a2a <alltraps>

80107592 <vector120>:
.globl vector120
vector120:
  pushl $0
80107592:	6a 00                	push   $0x0
  pushl $120
80107594:	6a 78                	push   $0x78
  jmp alltraps
80107596:	e9 8f f4 ff ff       	jmp    80106a2a <alltraps>

8010759b <vector121>:
.globl vector121
vector121:
  pushl $0
8010759b:	6a 00                	push   $0x0
  pushl $121
8010759d:	6a 79                	push   $0x79
  jmp alltraps
8010759f:	e9 86 f4 ff ff       	jmp    80106a2a <alltraps>

801075a4 <vector122>:
.globl vector122
vector122:
  pushl $0
801075a4:	6a 00                	push   $0x0
  pushl $122
801075a6:	6a 7a                	push   $0x7a
  jmp alltraps
801075a8:	e9 7d f4 ff ff       	jmp    80106a2a <alltraps>

801075ad <vector123>:
.globl vector123
vector123:
  pushl $0
801075ad:	6a 00                	push   $0x0
  pushl $123
801075af:	6a 7b                	push   $0x7b
  jmp alltraps
801075b1:	e9 74 f4 ff ff       	jmp    80106a2a <alltraps>

801075b6 <vector124>:
.globl vector124
vector124:
  pushl $0
801075b6:	6a 00                	push   $0x0
  pushl $124
801075b8:	6a 7c                	push   $0x7c
  jmp alltraps
801075ba:	e9 6b f4 ff ff       	jmp    80106a2a <alltraps>

801075bf <vector125>:
.globl vector125
vector125:
  pushl $0
801075bf:	6a 00                	push   $0x0
  pushl $125
801075c1:	6a 7d                	push   $0x7d
  jmp alltraps
801075c3:	e9 62 f4 ff ff       	jmp    80106a2a <alltraps>

801075c8 <vector126>:
.globl vector126
vector126:
  pushl $0
801075c8:	6a 00                	push   $0x0
  pushl $126
801075ca:	6a 7e                	push   $0x7e
  jmp alltraps
801075cc:	e9 59 f4 ff ff       	jmp    80106a2a <alltraps>

801075d1 <vector127>:
.globl vector127
vector127:
  pushl $0
801075d1:	6a 00                	push   $0x0
  pushl $127
801075d3:	6a 7f                	push   $0x7f
  jmp alltraps
801075d5:	e9 50 f4 ff ff       	jmp    80106a2a <alltraps>

801075da <vector128>:
.globl vector128
vector128:
  pushl $0
801075da:	6a 00                	push   $0x0
  pushl $128
801075dc:	68 80 00 00 00       	push   $0x80
  jmp alltraps
801075e1:	e9 44 f4 ff ff       	jmp    80106a2a <alltraps>

801075e6 <vector129>:
.globl vector129
vector129:
  pushl $0
801075e6:	6a 00                	push   $0x0
  pushl $129
801075e8:	68 81 00 00 00       	push   $0x81
  jmp alltraps
801075ed:	e9 38 f4 ff ff       	jmp    80106a2a <alltraps>

801075f2 <vector130>:
.globl vector130
vector130:
  pushl $0
801075f2:	6a 00                	push   $0x0
  pushl $130
801075f4:	68 82 00 00 00       	push   $0x82
  jmp alltraps
801075f9:	e9 2c f4 ff ff       	jmp    80106a2a <alltraps>

801075fe <vector131>:
.globl vector131
vector131:
  pushl $0
801075fe:	6a 00                	push   $0x0
  pushl $131
80107600:	68 83 00 00 00       	push   $0x83
  jmp alltraps
80107605:	e9 20 f4 ff ff       	jmp    80106a2a <alltraps>

8010760a <vector132>:
.globl vector132
vector132:
  pushl $0
8010760a:	6a 00                	push   $0x0
  pushl $132
8010760c:	68 84 00 00 00       	push   $0x84
  jmp alltraps
80107611:	e9 14 f4 ff ff       	jmp    80106a2a <alltraps>

80107616 <vector133>:
.globl vector133
vector133:
  pushl $0
80107616:	6a 00                	push   $0x0
  pushl $133
80107618:	68 85 00 00 00       	push   $0x85
  jmp alltraps
8010761d:	e9 08 f4 ff ff       	jmp    80106a2a <alltraps>

80107622 <vector134>:
.globl vector134
vector134:
  pushl $0
80107622:	6a 00                	push   $0x0
  pushl $134
80107624:	68 86 00 00 00       	push   $0x86
  jmp alltraps
80107629:	e9 fc f3 ff ff       	jmp    80106a2a <alltraps>

8010762e <vector135>:
.globl vector135
vector135:
  pushl $0
8010762e:	6a 00                	push   $0x0
  pushl $135
80107630:	68 87 00 00 00       	push   $0x87
  jmp alltraps
80107635:	e9 f0 f3 ff ff       	jmp    80106a2a <alltraps>

8010763a <vector136>:
.globl vector136
vector136:
  pushl $0
8010763a:	6a 00                	push   $0x0
  pushl $136
8010763c:	68 88 00 00 00       	push   $0x88
  jmp alltraps
80107641:	e9 e4 f3 ff ff       	jmp    80106a2a <alltraps>

80107646 <vector137>:
.globl vector137
vector137:
  pushl $0
80107646:	6a 00                	push   $0x0
  pushl $137
80107648:	68 89 00 00 00       	push   $0x89
  jmp alltraps
8010764d:	e9 d8 f3 ff ff       	jmp    80106a2a <alltraps>

80107652 <vector138>:
.globl vector138
vector138:
  pushl $0
80107652:	6a 00                	push   $0x0
  pushl $138
80107654:	68 8a 00 00 00       	push   $0x8a
  jmp alltraps
80107659:	e9 cc f3 ff ff       	jmp    80106a2a <alltraps>

8010765e <vector139>:
.globl vector139
vector139:
  pushl $0
8010765e:	6a 00                	push   $0x0
  pushl $139
80107660:	68 8b 00 00 00       	push   $0x8b
  jmp alltraps
80107665:	e9 c0 f3 ff ff       	jmp    80106a2a <alltraps>

8010766a <vector140>:
.globl vector140
vector140:
  pushl $0
8010766a:	6a 00                	push   $0x0
  pushl $140
8010766c:	68 8c 00 00 00       	push   $0x8c
  jmp alltraps
80107671:	e9 b4 f3 ff ff       	jmp    80106a2a <alltraps>

80107676 <vector141>:
.globl vector141
vector141:
  pushl $0
80107676:	6a 00                	push   $0x0
  pushl $141
80107678:	68 8d 00 00 00       	push   $0x8d
  jmp alltraps
8010767d:	e9 a8 f3 ff ff       	jmp    80106a2a <alltraps>

80107682 <vector142>:
.globl vector142
vector142:
  pushl $0
80107682:	6a 00                	push   $0x0
  pushl $142
80107684:	68 8e 00 00 00       	push   $0x8e
  jmp alltraps
80107689:	e9 9c f3 ff ff       	jmp    80106a2a <alltraps>

8010768e <vector143>:
.globl vector143
vector143:
  pushl $0
8010768e:	6a 00                	push   $0x0
  pushl $143
80107690:	68 8f 00 00 00       	push   $0x8f
  jmp alltraps
80107695:	e9 90 f3 ff ff       	jmp    80106a2a <alltraps>

8010769a <vector144>:
.globl vector144
vector144:
  pushl $0
8010769a:	6a 00                	push   $0x0
  pushl $144
8010769c:	68 90 00 00 00       	push   $0x90
  jmp alltraps
801076a1:	e9 84 f3 ff ff       	jmp    80106a2a <alltraps>

801076a6 <vector145>:
.globl vector145
vector145:
  pushl $0
801076a6:	6a 00                	push   $0x0
  pushl $145
801076a8:	68 91 00 00 00       	push   $0x91
  jmp alltraps
801076ad:	e9 78 f3 ff ff       	jmp    80106a2a <alltraps>

801076b2 <vector146>:
.globl vector146
vector146:
  pushl $0
801076b2:	6a 00                	push   $0x0
  pushl $146
801076b4:	68 92 00 00 00       	push   $0x92
  jmp alltraps
801076b9:	e9 6c f3 ff ff       	jmp    80106a2a <alltraps>

801076be <vector147>:
.globl vector147
vector147:
  pushl $0
801076be:	6a 00                	push   $0x0
  pushl $147
801076c0:	68 93 00 00 00       	push   $0x93
  jmp alltraps
801076c5:	e9 60 f3 ff ff       	jmp    80106a2a <alltraps>

801076ca <vector148>:
.globl vector148
vector148:
  pushl $0
801076ca:	6a 00                	push   $0x0
  pushl $148
801076cc:	68 94 00 00 00       	push   $0x94
  jmp alltraps
801076d1:	e9 54 f3 ff ff       	jmp    80106a2a <alltraps>

801076d6 <vector149>:
.globl vector149
vector149:
  pushl $0
801076d6:	6a 00                	push   $0x0
  pushl $149
801076d8:	68 95 00 00 00       	push   $0x95
  jmp alltraps
801076dd:	e9 48 f3 ff ff       	jmp    80106a2a <alltraps>

801076e2 <vector150>:
.globl vector150
vector150:
  pushl $0
801076e2:	6a 00                	push   $0x0
  pushl $150
801076e4:	68 96 00 00 00       	push   $0x96
  jmp alltraps
801076e9:	e9 3c f3 ff ff       	jmp    80106a2a <alltraps>

801076ee <vector151>:
.globl vector151
vector151:
  pushl $0
801076ee:	6a 00                	push   $0x0
  pushl $151
801076f0:	68 97 00 00 00       	push   $0x97
  jmp alltraps
801076f5:	e9 30 f3 ff ff       	jmp    80106a2a <alltraps>

801076fa <vector152>:
.globl vector152
vector152:
  pushl $0
801076fa:	6a 00                	push   $0x0
  pushl $152
801076fc:	68 98 00 00 00       	push   $0x98
  jmp alltraps
80107701:	e9 24 f3 ff ff       	jmp    80106a2a <alltraps>

80107706 <vector153>:
.globl vector153
vector153:
  pushl $0
80107706:	6a 00                	push   $0x0
  pushl $153
80107708:	68 99 00 00 00       	push   $0x99
  jmp alltraps
8010770d:	e9 18 f3 ff ff       	jmp    80106a2a <alltraps>

80107712 <vector154>:
.globl vector154
vector154:
  pushl $0
80107712:	6a 00                	push   $0x0
  pushl $154
80107714:	68 9a 00 00 00       	push   $0x9a
  jmp alltraps
80107719:	e9 0c f3 ff ff       	jmp    80106a2a <alltraps>

8010771e <vector155>:
.globl vector155
vector155:
  pushl $0
8010771e:	6a 00                	push   $0x0
  pushl $155
80107720:	68 9b 00 00 00       	push   $0x9b
  jmp alltraps
80107725:	e9 00 f3 ff ff       	jmp    80106a2a <alltraps>

8010772a <vector156>:
.globl vector156
vector156:
  pushl $0
8010772a:	6a 00                	push   $0x0
  pushl $156
8010772c:	68 9c 00 00 00       	push   $0x9c
  jmp alltraps
80107731:	e9 f4 f2 ff ff       	jmp    80106a2a <alltraps>

80107736 <vector157>:
.globl vector157
vector157:
  pushl $0
80107736:	6a 00                	push   $0x0
  pushl $157
80107738:	68 9d 00 00 00       	push   $0x9d
  jmp alltraps
8010773d:	e9 e8 f2 ff ff       	jmp    80106a2a <alltraps>

80107742 <vector158>:
.globl vector158
vector158:
  pushl $0
80107742:	6a 00                	push   $0x0
  pushl $158
80107744:	68 9e 00 00 00       	push   $0x9e
  jmp alltraps
80107749:	e9 dc f2 ff ff       	jmp    80106a2a <alltraps>

8010774e <vector159>:
.globl vector159
vector159:
  pushl $0
8010774e:	6a 00                	push   $0x0
  pushl $159
80107750:	68 9f 00 00 00       	push   $0x9f
  jmp alltraps
80107755:	e9 d0 f2 ff ff       	jmp    80106a2a <alltraps>

8010775a <vector160>:
.globl vector160
vector160:
  pushl $0
8010775a:	6a 00                	push   $0x0
  pushl $160
8010775c:	68 a0 00 00 00       	push   $0xa0
  jmp alltraps
80107761:	e9 c4 f2 ff ff       	jmp    80106a2a <alltraps>

80107766 <vector161>:
.globl vector161
vector161:
  pushl $0
80107766:	6a 00                	push   $0x0
  pushl $161
80107768:	68 a1 00 00 00       	push   $0xa1
  jmp alltraps
8010776d:	e9 b8 f2 ff ff       	jmp    80106a2a <alltraps>

80107772 <vector162>:
.globl vector162
vector162:
  pushl $0
80107772:	6a 00                	push   $0x0
  pushl $162
80107774:	68 a2 00 00 00       	push   $0xa2
  jmp alltraps
80107779:	e9 ac f2 ff ff       	jmp    80106a2a <alltraps>

8010777e <vector163>:
.globl vector163
vector163:
  pushl $0
8010777e:	6a 00                	push   $0x0
  pushl $163
80107780:	68 a3 00 00 00       	push   $0xa3
  jmp alltraps
80107785:	e9 a0 f2 ff ff       	jmp    80106a2a <alltraps>

8010778a <vector164>:
.globl vector164
vector164:
  pushl $0
8010778a:	6a 00                	push   $0x0
  pushl $164
8010778c:	68 a4 00 00 00       	push   $0xa4
  jmp alltraps
80107791:	e9 94 f2 ff ff       	jmp    80106a2a <alltraps>

80107796 <vector165>:
.globl vector165
vector165:
  pushl $0
80107796:	6a 00                	push   $0x0
  pushl $165
80107798:	68 a5 00 00 00       	push   $0xa5
  jmp alltraps
8010779d:	e9 88 f2 ff ff       	jmp    80106a2a <alltraps>

801077a2 <vector166>:
.globl vector166
vector166:
  pushl $0
801077a2:	6a 00                	push   $0x0
  pushl $166
801077a4:	68 a6 00 00 00       	push   $0xa6
  jmp alltraps
801077a9:	e9 7c f2 ff ff       	jmp    80106a2a <alltraps>

801077ae <vector167>:
.globl vector167
vector167:
  pushl $0
801077ae:	6a 00                	push   $0x0
  pushl $167
801077b0:	68 a7 00 00 00       	push   $0xa7
  jmp alltraps
801077b5:	e9 70 f2 ff ff       	jmp    80106a2a <alltraps>

801077ba <vector168>:
.globl vector168
vector168:
  pushl $0
801077ba:	6a 00                	push   $0x0
  pushl $168
801077bc:	68 a8 00 00 00       	push   $0xa8
  jmp alltraps
801077c1:	e9 64 f2 ff ff       	jmp    80106a2a <alltraps>

801077c6 <vector169>:
.globl vector169
vector169:
  pushl $0
801077c6:	6a 00                	push   $0x0
  pushl $169
801077c8:	68 a9 00 00 00       	push   $0xa9
  jmp alltraps
801077cd:	e9 58 f2 ff ff       	jmp    80106a2a <alltraps>

801077d2 <vector170>:
.globl vector170
vector170:
  pushl $0
801077d2:	6a 00                	push   $0x0
  pushl $170
801077d4:	68 aa 00 00 00       	push   $0xaa
  jmp alltraps
801077d9:	e9 4c f2 ff ff       	jmp    80106a2a <alltraps>

801077de <vector171>:
.globl vector171
vector171:
  pushl $0
801077de:	6a 00                	push   $0x0
  pushl $171
801077e0:	68 ab 00 00 00       	push   $0xab
  jmp alltraps
801077e5:	e9 40 f2 ff ff       	jmp    80106a2a <alltraps>

801077ea <vector172>:
.globl vector172
vector172:
  pushl $0
801077ea:	6a 00                	push   $0x0
  pushl $172
801077ec:	68 ac 00 00 00       	push   $0xac
  jmp alltraps
801077f1:	e9 34 f2 ff ff       	jmp    80106a2a <alltraps>

801077f6 <vector173>:
.globl vector173
vector173:
  pushl $0
801077f6:	6a 00                	push   $0x0
  pushl $173
801077f8:	68 ad 00 00 00       	push   $0xad
  jmp alltraps
801077fd:	e9 28 f2 ff ff       	jmp    80106a2a <alltraps>

80107802 <vector174>:
.globl vector174
vector174:
  pushl $0
80107802:	6a 00                	push   $0x0
  pushl $174
80107804:	68 ae 00 00 00       	push   $0xae
  jmp alltraps
80107809:	e9 1c f2 ff ff       	jmp    80106a2a <alltraps>

8010780e <vector175>:
.globl vector175
vector175:
  pushl $0
8010780e:	6a 00                	push   $0x0
  pushl $175
80107810:	68 af 00 00 00       	push   $0xaf
  jmp alltraps
80107815:	e9 10 f2 ff ff       	jmp    80106a2a <alltraps>

8010781a <vector176>:
.globl vector176
vector176:
  pushl $0
8010781a:	6a 00                	push   $0x0
  pushl $176
8010781c:	68 b0 00 00 00       	push   $0xb0
  jmp alltraps
80107821:	e9 04 f2 ff ff       	jmp    80106a2a <alltraps>

80107826 <vector177>:
.globl vector177
vector177:
  pushl $0
80107826:	6a 00                	push   $0x0
  pushl $177
80107828:	68 b1 00 00 00       	push   $0xb1
  jmp alltraps
8010782d:	e9 f8 f1 ff ff       	jmp    80106a2a <alltraps>

80107832 <vector178>:
.globl vector178
vector178:
  pushl $0
80107832:	6a 00                	push   $0x0
  pushl $178
80107834:	68 b2 00 00 00       	push   $0xb2
  jmp alltraps
80107839:	e9 ec f1 ff ff       	jmp    80106a2a <alltraps>

8010783e <vector179>:
.globl vector179
vector179:
  pushl $0
8010783e:	6a 00                	push   $0x0
  pushl $179
80107840:	68 b3 00 00 00       	push   $0xb3
  jmp alltraps
80107845:	e9 e0 f1 ff ff       	jmp    80106a2a <alltraps>

8010784a <vector180>:
.globl vector180
vector180:
  pushl $0
8010784a:	6a 00                	push   $0x0
  pushl $180
8010784c:	68 b4 00 00 00       	push   $0xb4
  jmp alltraps
80107851:	e9 d4 f1 ff ff       	jmp    80106a2a <alltraps>

80107856 <vector181>:
.globl vector181
vector181:
  pushl $0
80107856:	6a 00                	push   $0x0
  pushl $181
80107858:	68 b5 00 00 00       	push   $0xb5
  jmp alltraps
8010785d:	e9 c8 f1 ff ff       	jmp    80106a2a <alltraps>

80107862 <vector182>:
.globl vector182
vector182:
  pushl $0
80107862:	6a 00                	push   $0x0
  pushl $182
80107864:	68 b6 00 00 00       	push   $0xb6
  jmp alltraps
80107869:	e9 bc f1 ff ff       	jmp    80106a2a <alltraps>

8010786e <vector183>:
.globl vector183
vector183:
  pushl $0
8010786e:	6a 00                	push   $0x0
  pushl $183
80107870:	68 b7 00 00 00       	push   $0xb7
  jmp alltraps
80107875:	e9 b0 f1 ff ff       	jmp    80106a2a <alltraps>

8010787a <vector184>:
.globl vector184
vector184:
  pushl $0
8010787a:	6a 00                	push   $0x0
  pushl $184
8010787c:	68 b8 00 00 00       	push   $0xb8
  jmp alltraps
80107881:	e9 a4 f1 ff ff       	jmp    80106a2a <alltraps>

80107886 <vector185>:
.globl vector185
vector185:
  pushl $0
80107886:	6a 00                	push   $0x0
  pushl $185
80107888:	68 b9 00 00 00       	push   $0xb9
  jmp alltraps
8010788d:	e9 98 f1 ff ff       	jmp    80106a2a <alltraps>

80107892 <vector186>:
.globl vector186
vector186:
  pushl $0
80107892:	6a 00                	push   $0x0
  pushl $186
80107894:	68 ba 00 00 00       	push   $0xba
  jmp alltraps
80107899:	e9 8c f1 ff ff       	jmp    80106a2a <alltraps>

8010789e <vector187>:
.globl vector187
vector187:
  pushl $0
8010789e:	6a 00                	push   $0x0
  pushl $187
801078a0:	68 bb 00 00 00       	push   $0xbb
  jmp alltraps
801078a5:	e9 80 f1 ff ff       	jmp    80106a2a <alltraps>

801078aa <vector188>:
.globl vector188
vector188:
  pushl $0
801078aa:	6a 00                	push   $0x0
  pushl $188
801078ac:	68 bc 00 00 00       	push   $0xbc
  jmp alltraps
801078b1:	e9 74 f1 ff ff       	jmp    80106a2a <alltraps>

801078b6 <vector189>:
.globl vector189
vector189:
  pushl $0
801078b6:	6a 00                	push   $0x0
  pushl $189
801078b8:	68 bd 00 00 00       	push   $0xbd
  jmp alltraps
801078bd:	e9 68 f1 ff ff       	jmp    80106a2a <alltraps>

801078c2 <vector190>:
.globl vector190
vector190:
  pushl $0
801078c2:	6a 00                	push   $0x0
  pushl $190
801078c4:	68 be 00 00 00       	push   $0xbe
  jmp alltraps
801078c9:	e9 5c f1 ff ff       	jmp    80106a2a <alltraps>

801078ce <vector191>:
.globl vector191
vector191:
  pushl $0
801078ce:	6a 00                	push   $0x0
  pushl $191
801078d0:	68 bf 00 00 00       	push   $0xbf
  jmp alltraps
801078d5:	e9 50 f1 ff ff       	jmp    80106a2a <alltraps>

801078da <vector192>:
.globl vector192
vector192:
  pushl $0
801078da:	6a 00                	push   $0x0
  pushl $192
801078dc:	68 c0 00 00 00       	push   $0xc0
  jmp alltraps
801078e1:	e9 44 f1 ff ff       	jmp    80106a2a <alltraps>

801078e6 <vector193>:
.globl vector193
vector193:
  pushl $0
801078e6:	6a 00                	push   $0x0
  pushl $193
801078e8:	68 c1 00 00 00       	push   $0xc1
  jmp alltraps
801078ed:	e9 38 f1 ff ff       	jmp    80106a2a <alltraps>

801078f2 <vector194>:
.globl vector194
vector194:
  pushl $0
801078f2:	6a 00                	push   $0x0
  pushl $194
801078f4:	68 c2 00 00 00       	push   $0xc2
  jmp alltraps
801078f9:	e9 2c f1 ff ff       	jmp    80106a2a <alltraps>

801078fe <vector195>:
.globl vector195
vector195:
  pushl $0
801078fe:	6a 00                	push   $0x0
  pushl $195
80107900:	68 c3 00 00 00       	push   $0xc3
  jmp alltraps
80107905:	e9 20 f1 ff ff       	jmp    80106a2a <alltraps>

8010790a <vector196>:
.globl vector196
vector196:
  pushl $0
8010790a:	6a 00                	push   $0x0
  pushl $196
8010790c:	68 c4 00 00 00       	push   $0xc4
  jmp alltraps
80107911:	e9 14 f1 ff ff       	jmp    80106a2a <alltraps>

80107916 <vector197>:
.globl vector197
vector197:
  pushl $0
80107916:	6a 00                	push   $0x0
  pushl $197
80107918:	68 c5 00 00 00       	push   $0xc5
  jmp alltraps
8010791d:	e9 08 f1 ff ff       	jmp    80106a2a <alltraps>

80107922 <vector198>:
.globl vector198
vector198:
  pushl $0
80107922:	6a 00                	push   $0x0
  pushl $198
80107924:	68 c6 00 00 00       	push   $0xc6
  jmp alltraps
80107929:	e9 fc f0 ff ff       	jmp    80106a2a <alltraps>

8010792e <vector199>:
.globl vector199
vector199:
  pushl $0
8010792e:	6a 00                	push   $0x0
  pushl $199
80107930:	68 c7 00 00 00       	push   $0xc7
  jmp alltraps
80107935:	e9 f0 f0 ff ff       	jmp    80106a2a <alltraps>

8010793a <vector200>:
.globl vector200
vector200:
  pushl $0
8010793a:	6a 00                	push   $0x0
  pushl $200
8010793c:	68 c8 00 00 00       	push   $0xc8
  jmp alltraps
80107941:	e9 e4 f0 ff ff       	jmp    80106a2a <alltraps>

80107946 <vector201>:
.globl vector201
vector201:
  pushl $0
80107946:	6a 00                	push   $0x0
  pushl $201
80107948:	68 c9 00 00 00       	push   $0xc9
  jmp alltraps
8010794d:	e9 d8 f0 ff ff       	jmp    80106a2a <alltraps>

80107952 <vector202>:
.globl vector202
vector202:
  pushl $0
80107952:	6a 00                	push   $0x0
  pushl $202
80107954:	68 ca 00 00 00       	push   $0xca
  jmp alltraps
80107959:	e9 cc f0 ff ff       	jmp    80106a2a <alltraps>

8010795e <vector203>:
.globl vector203
vector203:
  pushl $0
8010795e:	6a 00                	push   $0x0
  pushl $203
80107960:	68 cb 00 00 00       	push   $0xcb
  jmp alltraps
80107965:	e9 c0 f0 ff ff       	jmp    80106a2a <alltraps>

8010796a <vector204>:
.globl vector204
vector204:
  pushl $0
8010796a:	6a 00                	push   $0x0
  pushl $204
8010796c:	68 cc 00 00 00       	push   $0xcc
  jmp alltraps
80107971:	e9 b4 f0 ff ff       	jmp    80106a2a <alltraps>

80107976 <vector205>:
.globl vector205
vector205:
  pushl $0
80107976:	6a 00                	push   $0x0
  pushl $205
80107978:	68 cd 00 00 00       	push   $0xcd
  jmp alltraps
8010797d:	e9 a8 f0 ff ff       	jmp    80106a2a <alltraps>

80107982 <vector206>:
.globl vector206
vector206:
  pushl $0
80107982:	6a 00                	push   $0x0
  pushl $206
80107984:	68 ce 00 00 00       	push   $0xce
  jmp alltraps
80107989:	e9 9c f0 ff ff       	jmp    80106a2a <alltraps>

8010798e <vector207>:
.globl vector207
vector207:
  pushl $0
8010798e:	6a 00                	push   $0x0
  pushl $207
80107990:	68 cf 00 00 00       	push   $0xcf
  jmp alltraps
80107995:	e9 90 f0 ff ff       	jmp    80106a2a <alltraps>

8010799a <vector208>:
.globl vector208
vector208:
  pushl $0
8010799a:	6a 00                	push   $0x0
  pushl $208
8010799c:	68 d0 00 00 00       	push   $0xd0
  jmp alltraps
801079a1:	e9 84 f0 ff ff       	jmp    80106a2a <alltraps>

801079a6 <vector209>:
.globl vector209
vector209:
  pushl $0
801079a6:	6a 00                	push   $0x0
  pushl $209
801079a8:	68 d1 00 00 00       	push   $0xd1
  jmp alltraps
801079ad:	e9 78 f0 ff ff       	jmp    80106a2a <alltraps>

801079b2 <vector210>:
.globl vector210
vector210:
  pushl $0
801079b2:	6a 00                	push   $0x0
  pushl $210
801079b4:	68 d2 00 00 00       	push   $0xd2
  jmp alltraps
801079b9:	e9 6c f0 ff ff       	jmp    80106a2a <alltraps>

801079be <vector211>:
.globl vector211
vector211:
  pushl $0
801079be:	6a 00                	push   $0x0
  pushl $211
801079c0:	68 d3 00 00 00       	push   $0xd3
  jmp alltraps
801079c5:	e9 60 f0 ff ff       	jmp    80106a2a <alltraps>

801079ca <vector212>:
.globl vector212
vector212:
  pushl $0
801079ca:	6a 00                	push   $0x0
  pushl $212
801079cc:	68 d4 00 00 00       	push   $0xd4
  jmp alltraps
801079d1:	e9 54 f0 ff ff       	jmp    80106a2a <alltraps>

801079d6 <vector213>:
.globl vector213
vector213:
  pushl $0
801079d6:	6a 00                	push   $0x0
  pushl $213
801079d8:	68 d5 00 00 00       	push   $0xd5
  jmp alltraps
801079dd:	e9 48 f0 ff ff       	jmp    80106a2a <alltraps>

801079e2 <vector214>:
.globl vector214
vector214:
  pushl $0
801079e2:	6a 00                	push   $0x0
  pushl $214
801079e4:	68 d6 00 00 00       	push   $0xd6
  jmp alltraps
801079e9:	e9 3c f0 ff ff       	jmp    80106a2a <alltraps>

801079ee <vector215>:
.globl vector215
vector215:
  pushl $0
801079ee:	6a 00                	push   $0x0
  pushl $215
801079f0:	68 d7 00 00 00       	push   $0xd7
  jmp alltraps
801079f5:	e9 30 f0 ff ff       	jmp    80106a2a <alltraps>

801079fa <vector216>:
.globl vector216
vector216:
  pushl $0
801079fa:	6a 00                	push   $0x0
  pushl $216
801079fc:	68 d8 00 00 00       	push   $0xd8
  jmp alltraps
80107a01:	e9 24 f0 ff ff       	jmp    80106a2a <alltraps>

80107a06 <vector217>:
.globl vector217
vector217:
  pushl $0
80107a06:	6a 00                	push   $0x0
  pushl $217
80107a08:	68 d9 00 00 00       	push   $0xd9
  jmp alltraps
80107a0d:	e9 18 f0 ff ff       	jmp    80106a2a <alltraps>

80107a12 <vector218>:
.globl vector218
vector218:
  pushl $0
80107a12:	6a 00                	push   $0x0
  pushl $218
80107a14:	68 da 00 00 00       	push   $0xda
  jmp alltraps
80107a19:	e9 0c f0 ff ff       	jmp    80106a2a <alltraps>

80107a1e <vector219>:
.globl vector219
vector219:
  pushl $0
80107a1e:	6a 00                	push   $0x0
  pushl $219
80107a20:	68 db 00 00 00       	push   $0xdb
  jmp alltraps
80107a25:	e9 00 f0 ff ff       	jmp    80106a2a <alltraps>

80107a2a <vector220>:
.globl vector220
vector220:
  pushl $0
80107a2a:	6a 00                	push   $0x0
  pushl $220
80107a2c:	68 dc 00 00 00       	push   $0xdc
  jmp alltraps
80107a31:	e9 f4 ef ff ff       	jmp    80106a2a <alltraps>

80107a36 <vector221>:
.globl vector221
vector221:
  pushl $0
80107a36:	6a 00                	push   $0x0
  pushl $221
80107a38:	68 dd 00 00 00       	push   $0xdd
  jmp alltraps
80107a3d:	e9 e8 ef ff ff       	jmp    80106a2a <alltraps>

80107a42 <vector222>:
.globl vector222
vector222:
  pushl $0
80107a42:	6a 00                	push   $0x0
  pushl $222
80107a44:	68 de 00 00 00       	push   $0xde
  jmp alltraps
80107a49:	e9 dc ef ff ff       	jmp    80106a2a <alltraps>

80107a4e <vector223>:
.globl vector223
vector223:
  pushl $0
80107a4e:	6a 00                	push   $0x0
  pushl $223
80107a50:	68 df 00 00 00       	push   $0xdf
  jmp alltraps
80107a55:	e9 d0 ef ff ff       	jmp    80106a2a <alltraps>

80107a5a <vector224>:
.globl vector224
vector224:
  pushl $0
80107a5a:	6a 00                	push   $0x0
  pushl $224
80107a5c:	68 e0 00 00 00       	push   $0xe0
  jmp alltraps
80107a61:	e9 c4 ef ff ff       	jmp    80106a2a <alltraps>

80107a66 <vector225>:
.globl vector225
vector225:
  pushl $0
80107a66:	6a 00                	push   $0x0
  pushl $225
80107a68:	68 e1 00 00 00       	push   $0xe1
  jmp alltraps
80107a6d:	e9 b8 ef ff ff       	jmp    80106a2a <alltraps>

80107a72 <vector226>:
.globl vector226
vector226:
  pushl $0
80107a72:	6a 00                	push   $0x0
  pushl $226
80107a74:	68 e2 00 00 00       	push   $0xe2
  jmp alltraps
80107a79:	e9 ac ef ff ff       	jmp    80106a2a <alltraps>

80107a7e <vector227>:
.globl vector227
vector227:
  pushl $0
80107a7e:	6a 00                	push   $0x0
  pushl $227
80107a80:	68 e3 00 00 00       	push   $0xe3
  jmp alltraps
80107a85:	e9 a0 ef ff ff       	jmp    80106a2a <alltraps>

80107a8a <vector228>:
.globl vector228
vector228:
  pushl $0
80107a8a:	6a 00                	push   $0x0
  pushl $228
80107a8c:	68 e4 00 00 00       	push   $0xe4
  jmp alltraps
80107a91:	e9 94 ef ff ff       	jmp    80106a2a <alltraps>

80107a96 <vector229>:
.globl vector229
vector229:
  pushl $0
80107a96:	6a 00                	push   $0x0
  pushl $229
80107a98:	68 e5 00 00 00       	push   $0xe5
  jmp alltraps
80107a9d:	e9 88 ef ff ff       	jmp    80106a2a <alltraps>

80107aa2 <vector230>:
.globl vector230
vector230:
  pushl $0
80107aa2:	6a 00                	push   $0x0
  pushl $230
80107aa4:	68 e6 00 00 00       	push   $0xe6
  jmp alltraps
80107aa9:	e9 7c ef ff ff       	jmp    80106a2a <alltraps>

80107aae <vector231>:
.globl vector231
vector231:
  pushl $0
80107aae:	6a 00                	push   $0x0
  pushl $231
80107ab0:	68 e7 00 00 00       	push   $0xe7
  jmp alltraps
80107ab5:	e9 70 ef ff ff       	jmp    80106a2a <alltraps>

80107aba <vector232>:
.globl vector232
vector232:
  pushl $0
80107aba:	6a 00                	push   $0x0
  pushl $232
80107abc:	68 e8 00 00 00       	push   $0xe8
  jmp alltraps
80107ac1:	e9 64 ef ff ff       	jmp    80106a2a <alltraps>

80107ac6 <vector233>:
.globl vector233
vector233:
  pushl $0
80107ac6:	6a 00                	push   $0x0
  pushl $233
80107ac8:	68 e9 00 00 00       	push   $0xe9
  jmp alltraps
80107acd:	e9 58 ef ff ff       	jmp    80106a2a <alltraps>

80107ad2 <vector234>:
.globl vector234
vector234:
  pushl $0
80107ad2:	6a 00                	push   $0x0
  pushl $234
80107ad4:	68 ea 00 00 00       	push   $0xea
  jmp alltraps
80107ad9:	e9 4c ef ff ff       	jmp    80106a2a <alltraps>

80107ade <vector235>:
.globl vector235
vector235:
  pushl $0
80107ade:	6a 00                	push   $0x0
  pushl $235
80107ae0:	68 eb 00 00 00       	push   $0xeb
  jmp alltraps
80107ae5:	e9 40 ef ff ff       	jmp    80106a2a <alltraps>

80107aea <vector236>:
.globl vector236
vector236:
  pushl $0
80107aea:	6a 00                	push   $0x0
  pushl $236
80107aec:	68 ec 00 00 00       	push   $0xec
  jmp alltraps
80107af1:	e9 34 ef ff ff       	jmp    80106a2a <alltraps>

80107af6 <vector237>:
.globl vector237
vector237:
  pushl $0
80107af6:	6a 00                	push   $0x0
  pushl $237
80107af8:	68 ed 00 00 00       	push   $0xed
  jmp alltraps
80107afd:	e9 28 ef ff ff       	jmp    80106a2a <alltraps>

80107b02 <vector238>:
.globl vector238
vector238:
  pushl $0
80107b02:	6a 00                	push   $0x0
  pushl $238
80107b04:	68 ee 00 00 00       	push   $0xee
  jmp alltraps
80107b09:	e9 1c ef ff ff       	jmp    80106a2a <alltraps>

80107b0e <vector239>:
.globl vector239
vector239:
  pushl $0
80107b0e:	6a 00                	push   $0x0
  pushl $239
80107b10:	68 ef 00 00 00       	push   $0xef
  jmp alltraps
80107b15:	e9 10 ef ff ff       	jmp    80106a2a <alltraps>

80107b1a <vector240>:
.globl vector240
vector240:
  pushl $0
80107b1a:	6a 00                	push   $0x0
  pushl $240
80107b1c:	68 f0 00 00 00       	push   $0xf0
  jmp alltraps
80107b21:	e9 04 ef ff ff       	jmp    80106a2a <alltraps>

80107b26 <vector241>:
.globl vector241
vector241:
  pushl $0
80107b26:	6a 00                	push   $0x0
  pushl $241
80107b28:	68 f1 00 00 00       	push   $0xf1
  jmp alltraps
80107b2d:	e9 f8 ee ff ff       	jmp    80106a2a <alltraps>

80107b32 <vector242>:
.globl vector242
vector242:
  pushl $0
80107b32:	6a 00                	push   $0x0
  pushl $242
80107b34:	68 f2 00 00 00       	push   $0xf2
  jmp alltraps
80107b39:	e9 ec ee ff ff       	jmp    80106a2a <alltraps>

80107b3e <vector243>:
.globl vector243
vector243:
  pushl $0
80107b3e:	6a 00                	push   $0x0
  pushl $243
80107b40:	68 f3 00 00 00       	push   $0xf3
  jmp alltraps
80107b45:	e9 e0 ee ff ff       	jmp    80106a2a <alltraps>

80107b4a <vector244>:
.globl vector244
vector244:
  pushl $0
80107b4a:	6a 00                	push   $0x0
  pushl $244
80107b4c:	68 f4 00 00 00       	push   $0xf4
  jmp alltraps
80107b51:	e9 d4 ee ff ff       	jmp    80106a2a <alltraps>

80107b56 <vector245>:
.globl vector245
vector245:
  pushl $0
80107b56:	6a 00                	push   $0x0
  pushl $245
80107b58:	68 f5 00 00 00       	push   $0xf5
  jmp alltraps
80107b5d:	e9 c8 ee ff ff       	jmp    80106a2a <alltraps>

80107b62 <vector246>:
.globl vector246
vector246:
  pushl $0
80107b62:	6a 00                	push   $0x0
  pushl $246
80107b64:	68 f6 00 00 00       	push   $0xf6
  jmp alltraps
80107b69:	e9 bc ee ff ff       	jmp    80106a2a <alltraps>

80107b6e <vector247>:
.globl vector247
vector247:
  pushl $0
80107b6e:	6a 00                	push   $0x0
  pushl $247
80107b70:	68 f7 00 00 00       	push   $0xf7
  jmp alltraps
80107b75:	e9 b0 ee ff ff       	jmp    80106a2a <alltraps>

80107b7a <vector248>:
.globl vector248
vector248:
  pushl $0
80107b7a:	6a 00                	push   $0x0
  pushl $248
80107b7c:	68 f8 00 00 00       	push   $0xf8
  jmp alltraps
80107b81:	e9 a4 ee ff ff       	jmp    80106a2a <alltraps>

80107b86 <vector249>:
.globl vector249
vector249:
  pushl $0
80107b86:	6a 00                	push   $0x0
  pushl $249
80107b88:	68 f9 00 00 00       	push   $0xf9
  jmp alltraps
80107b8d:	e9 98 ee ff ff       	jmp    80106a2a <alltraps>

80107b92 <vector250>:
.globl vector250
vector250:
  pushl $0
80107b92:	6a 00                	push   $0x0
  pushl $250
80107b94:	68 fa 00 00 00       	push   $0xfa
  jmp alltraps
80107b99:	e9 8c ee ff ff       	jmp    80106a2a <alltraps>

80107b9e <vector251>:
.globl vector251
vector251:
  pushl $0
80107b9e:	6a 00                	push   $0x0
  pushl $251
80107ba0:	68 fb 00 00 00       	push   $0xfb
  jmp alltraps
80107ba5:	e9 80 ee ff ff       	jmp    80106a2a <alltraps>

80107baa <vector252>:
.globl vector252
vector252:
  pushl $0
80107baa:	6a 00                	push   $0x0
  pushl $252
80107bac:	68 fc 00 00 00       	push   $0xfc
  jmp alltraps
80107bb1:	e9 74 ee ff ff       	jmp    80106a2a <alltraps>

80107bb6 <vector253>:
.globl vector253
vector253:
  pushl $0
80107bb6:	6a 00                	push   $0x0
  pushl $253
80107bb8:	68 fd 00 00 00       	push   $0xfd
  jmp alltraps
80107bbd:	e9 68 ee ff ff       	jmp    80106a2a <alltraps>

80107bc2 <vector254>:
.globl vector254
vector254:
  pushl $0
80107bc2:	6a 00                	push   $0x0
  pushl $254
80107bc4:	68 fe 00 00 00       	push   $0xfe
  jmp alltraps
80107bc9:	e9 5c ee ff ff       	jmp    80106a2a <alltraps>

80107bce <vector255>:
.globl vector255
vector255:
  pushl $0
80107bce:	6a 00                	push   $0x0
  pushl $255
80107bd0:	68 ff 00 00 00       	push   $0xff
  jmp alltraps
80107bd5:	e9 50 ee ff ff       	jmp    80106a2a <alltraps>

80107bda <lgdt>:
{
80107bda:	55                   	push   %ebp
80107bdb:	89 e5                	mov    %esp,%ebp
80107bdd:	83 ec 10             	sub    $0x10,%esp
  pd[0] = size-1;
80107be0:	8b 45 0c             	mov    0xc(%ebp),%eax
80107be3:	83 e8 01             	sub    $0x1,%eax
80107be6:	66 89 45 fa          	mov    %ax,-0x6(%ebp)
  pd[1] = (uint)p;
80107bea:	8b 45 08             	mov    0x8(%ebp),%eax
80107bed:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  pd[2] = (uint)p >> 16;
80107bf1:	8b 45 08             	mov    0x8(%ebp),%eax
80107bf4:	c1 e8 10             	shr    $0x10,%eax
80107bf7:	66 89 45 fe          	mov    %ax,-0x2(%ebp)
  asm volatile("lgdt (%0)" : : "r" (pd));
80107bfb:	8d 45 fa             	lea    -0x6(%ebp),%eax
80107bfe:	0f 01 10             	lgdtl  (%eax)
}
80107c01:	90                   	nop
80107c02:	c9                   	leave  
80107c03:	c3                   	ret    

80107c04 <ltr>:
{
80107c04:	55                   	push   %ebp
80107c05:	89 e5                	mov    %esp,%ebp
80107c07:	83 ec 04             	sub    $0x4,%esp
80107c0a:	8b 45 08             	mov    0x8(%ebp),%eax
80107c0d:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  asm volatile("ltr %0" : : "r" (sel));
80107c11:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
80107c15:	0f 00 d8             	ltr    %ax
}
80107c18:	90                   	nop
80107c19:	c9                   	leave  
80107c1a:	c3                   	ret    

80107c1b <loadgs>:
{
80107c1b:	55                   	push   %ebp
80107c1c:	89 e5                	mov    %esp,%ebp
80107c1e:	83 ec 04             	sub    $0x4,%esp
80107c21:	8b 45 08             	mov    0x8(%ebp),%eax
80107c24:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  asm volatile("movw %0, %%gs" : : "r" (v));
80107c28:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
80107c2c:	8e e8                	mov    %eax,%gs
}
80107c2e:	90                   	nop
80107c2f:	c9                   	leave  
80107c30:	c3                   	ret    

80107c31 <lcr3>:
{
80107c31:	55                   	push   %ebp
80107c32:	89 e5                	mov    %esp,%ebp
  asm volatile("movl %0,%%cr3" : : "r" (val));
80107c34:	8b 45 08             	mov    0x8(%ebp),%eax
80107c37:	0f 22 d8             	mov    %eax,%cr3
}
80107c3a:	90                   	nop
80107c3b:	5d                   	pop    %ebp
80107c3c:	c3                   	ret    

80107c3d <v2p>:
80107c3d:	55                   	push   %ebp
80107c3e:	89 e5                	mov    %esp,%ebp
80107c40:	8b 45 08             	mov    0x8(%ebp),%eax
80107c43:	05 00 00 00 80       	add    $0x80000000,%eax
80107c48:	5d                   	pop    %ebp
80107c49:	c3                   	ret    

80107c4a <p2v>:
static inline void *p2v(uint a) { return (void *) ((a) + KERNBASE); }
80107c4a:	55                   	push   %ebp
80107c4b:	89 e5                	mov    %esp,%ebp
80107c4d:	8b 45 08             	mov    0x8(%ebp),%eax
80107c50:	05 00 00 00 80       	add    $0x80000000,%eax
80107c55:	5d                   	pop    %ebp
80107c56:	c3                   	ret    

80107c57 <seginit>:

// Set up CPU's kernel segment descriptors.
// Run once on entry on each CPU.
void
seginit(void)
{
80107c57:	f3 0f 1e fb          	endbr32 
80107c5b:	55                   	push   %ebp
80107c5c:	89 e5                	mov    %esp,%ebp
80107c5e:	53                   	push   %ebx
80107c5f:	83 ec 14             	sub    $0x14,%esp

  // Map "logical" addresses to virtual addresses using identity map.
  // Cannot share a CODE descriptor for both kernel and user
  // because it would have to have DPL_USR, but the CPU forbids
  // an interrupt from CPL=0 to DPL=3.
  c = &cpus[cpunum()];
80107c62:	e8 a7 b4 ff ff       	call   8010310e <cpunum>
80107c67:	69 c0 bc 00 00 00    	imul   $0xbc,%eax,%eax
80107c6d:	05 80 33 11 80       	add    $0x80113380,%eax
80107c72:	89 45 f4             	mov    %eax,-0xc(%ebp)
  c->gdt[SEG_KCODE] = SEG(STA_X|STA_R, 0, 0xffffffff, 0);
80107c75:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107c78:	66 c7 40 78 ff ff    	movw   $0xffff,0x78(%eax)
80107c7e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107c81:	66 c7 40 7a 00 00    	movw   $0x0,0x7a(%eax)
80107c87:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107c8a:	c6 40 7c 00          	movb   $0x0,0x7c(%eax)
80107c8e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107c91:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
80107c95:	83 e2 f0             	and    $0xfffffff0,%edx
80107c98:	83 ca 0a             	or     $0xa,%edx
80107c9b:	88 50 7d             	mov    %dl,0x7d(%eax)
80107c9e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ca1:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
80107ca5:	83 ca 10             	or     $0x10,%edx
80107ca8:	88 50 7d             	mov    %dl,0x7d(%eax)
80107cab:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107cae:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
80107cb2:	83 e2 9f             	and    $0xffffff9f,%edx
80107cb5:	88 50 7d             	mov    %dl,0x7d(%eax)
80107cb8:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107cbb:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
80107cbf:	83 ca 80             	or     $0xffffff80,%edx
80107cc2:	88 50 7d             	mov    %dl,0x7d(%eax)
80107cc5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107cc8:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
80107ccc:	83 ca 0f             	or     $0xf,%edx
80107ccf:	88 50 7e             	mov    %dl,0x7e(%eax)
80107cd2:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107cd5:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
80107cd9:	83 e2 ef             	and    $0xffffffef,%edx
80107cdc:	88 50 7e             	mov    %dl,0x7e(%eax)
80107cdf:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ce2:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
80107ce6:	83 e2 df             	and    $0xffffffdf,%edx
80107ce9:	88 50 7e             	mov    %dl,0x7e(%eax)
80107cec:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107cef:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
80107cf3:	83 ca 40             	or     $0x40,%edx
80107cf6:	88 50 7e             	mov    %dl,0x7e(%eax)
80107cf9:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107cfc:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
80107d00:	83 ca 80             	or     $0xffffff80,%edx
80107d03:	88 50 7e             	mov    %dl,0x7e(%eax)
80107d06:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d09:	c6 40 7f 00          	movb   $0x0,0x7f(%eax)
  c->gdt[SEG_KDATA] = SEG(STA_W, 0, 0xffffffff, 0);
80107d0d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d10:	66 c7 80 80 00 00 00 	movw   $0xffff,0x80(%eax)
80107d17:	ff ff 
80107d19:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d1c:	66 c7 80 82 00 00 00 	movw   $0x0,0x82(%eax)
80107d23:	00 00 
80107d25:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d28:	c6 80 84 00 00 00 00 	movb   $0x0,0x84(%eax)
80107d2f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d32:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
80107d39:	83 e2 f0             	and    $0xfffffff0,%edx
80107d3c:	83 ca 02             	or     $0x2,%edx
80107d3f:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
80107d45:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d48:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
80107d4f:	83 ca 10             	or     $0x10,%edx
80107d52:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
80107d58:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d5b:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
80107d62:	83 e2 9f             	and    $0xffffff9f,%edx
80107d65:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
80107d6b:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d6e:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
80107d75:	83 ca 80             	or     $0xffffff80,%edx
80107d78:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
80107d7e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d81:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
80107d88:	83 ca 0f             	or     $0xf,%edx
80107d8b:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107d91:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d94:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
80107d9b:	83 e2 ef             	and    $0xffffffef,%edx
80107d9e:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107da4:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107da7:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
80107dae:	83 e2 df             	and    $0xffffffdf,%edx
80107db1:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107db7:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107dba:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
80107dc1:	83 ca 40             	or     $0x40,%edx
80107dc4:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107dca:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107dcd:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
80107dd4:	83 ca 80             	or     $0xffffff80,%edx
80107dd7:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107ddd:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107de0:	c6 80 87 00 00 00 00 	movb   $0x0,0x87(%eax)
  c->gdt[SEG_UCODE] = SEG(STA_X|STA_R, 0, 0xffffffff, DPL_USER);
80107de7:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107dea:	66 c7 80 90 00 00 00 	movw   $0xffff,0x90(%eax)
80107df1:	ff ff 
80107df3:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107df6:	66 c7 80 92 00 00 00 	movw   $0x0,0x92(%eax)
80107dfd:	00 00 
80107dff:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e02:	c6 80 94 00 00 00 00 	movb   $0x0,0x94(%eax)
80107e09:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e0c:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
80107e13:	83 e2 f0             	and    $0xfffffff0,%edx
80107e16:	83 ca 0a             	or     $0xa,%edx
80107e19:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
80107e1f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e22:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
80107e29:	83 ca 10             	or     $0x10,%edx
80107e2c:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
80107e32:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e35:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
80107e3c:	83 ca 60             	or     $0x60,%edx
80107e3f:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
80107e45:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e48:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
80107e4f:	83 ca 80             	or     $0xffffff80,%edx
80107e52:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
80107e58:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e5b:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107e62:	83 ca 0f             	or     $0xf,%edx
80107e65:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
80107e6b:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e6e:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107e75:	83 e2 ef             	and    $0xffffffef,%edx
80107e78:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
80107e7e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e81:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107e88:	83 e2 df             	and    $0xffffffdf,%edx
80107e8b:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
80107e91:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e94:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107e9b:	83 ca 40             	or     $0x40,%edx
80107e9e:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
80107ea4:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ea7:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107eae:	83 ca 80             	or     $0xffffff80,%edx
80107eb1:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
80107eb7:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107eba:	c6 80 97 00 00 00 00 	movb   $0x0,0x97(%eax)
  c->gdt[SEG_UDATA] = SEG(STA_W, 0, 0xffffffff, DPL_USER);
80107ec1:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ec4:	66 c7 80 98 00 00 00 	movw   $0xffff,0x98(%eax)
80107ecb:	ff ff 
80107ecd:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ed0:	66 c7 80 9a 00 00 00 	movw   $0x0,0x9a(%eax)
80107ed7:	00 00 
80107ed9:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107edc:	c6 80 9c 00 00 00 00 	movb   $0x0,0x9c(%eax)
80107ee3:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ee6:	0f b6 90 9d 00 00 00 	movzbl 0x9d(%eax),%edx
80107eed:	83 e2 f0             	and    $0xfffffff0,%edx
80107ef0:	83 ca 02             	or     $0x2,%edx
80107ef3:	88 90 9d 00 00 00    	mov    %dl,0x9d(%eax)
80107ef9:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107efc:	0f b6 90 9d 00 00 00 	movzbl 0x9d(%eax),%edx
80107f03:	83 ca 10             	or     $0x10,%edx
80107f06:	88 90 9d 00 00 00    	mov    %dl,0x9d(%eax)
80107f0c:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107f0f:	0f b6 90 9d 00 00 00 	movzbl 0x9d(%eax),%edx
80107f16:	83 ca 60             	or     $0x60,%edx
80107f19:	88 90 9d 00 00 00    	mov    %dl,0x9d(%eax)
80107f1f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107f22:	0f b6 90 9d 00 00 00 	movzbl 0x9d(%eax),%edx
80107f29:	83 ca 80             	or     $0xffffff80,%edx
80107f2c:	88 90 9d 00 00 00    	mov    %dl,0x9d(%eax)
80107f32:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107f35:	0f b6 90 9e 00 00 00 	movzbl 0x9e(%eax),%edx
80107f3c:	83 ca 0f             	or     $0xf,%edx
80107f3f:	88 90 9e 00 00 00    	mov    %dl,0x9e(%eax)
80107f45:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107f48:	0f b6 90 9e 00 00 00 	movzbl 0x9e(%eax),%edx
80107f4f:	83 e2 ef             	and    $0xffffffef,%edx
80107f52:	88 90 9e 00 00 00    	mov    %dl,0x9e(%eax)
80107f58:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107f5b:	0f b6 90 9e 00 00 00 	movzbl 0x9e(%eax),%edx
80107f62:	83 e2 df             	and    $0xffffffdf,%edx
80107f65:	88 90 9e 00 00 00    	mov    %dl,0x9e(%eax)
80107f6b:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107f6e:	0f b6 90 9e 00 00 00 	movzbl 0x9e(%eax),%edx
80107f75:	83 ca 40             	or     $0x40,%edx
80107f78:	88 90 9e 00 00 00    	mov    %dl,0x9e(%eax)
80107f7e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107f81:	0f b6 90 9e 00 00 00 	movzbl 0x9e(%eax),%edx
80107f88:	83 ca 80             	or     $0xffffff80,%edx
80107f8b:	88 90 9e 00 00 00    	mov    %dl,0x9e(%eax)
80107f91:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107f94:	c6 80 9f 00 00 00 00 	movb   $0x0,0x9f(%eax)

  // Map cpu, and curproc
  c->gdt[SEG_KCPU] = SEG(STA_W, &c->cpu, 8, 0);
80107f9b:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107f9e:	05 b4 00 00 00       	add    $0xb4,%eax
80107fa3:	89 c3                	mov    %eax,%ebx
80107fa5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107fa8:	05 b4 00 00 00       	add    $0xb4,%eax
80107fad:	c1 e8 10             	shr    $0x10,%eax
80107fb0:	89 c2                	mov    %eax,%edx
80107fb2:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107fb5:	05 b4 00 00 00       	add    $0xb4,%eax
80107fba:	c1 e8 18             	shr    $0x18,%eax
80107fbd:	89 c1                	mov    %eax,%ecx
80107fbf:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107fc2:	66 c7 80 88 00 00 00 	movw   $0x0,0x88(%eax)
80107fc9:	00 00 
80107fcb:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107fce:	66 89 98 8a 00 00 00 	mov    %bx,0x8a(%eax)
80107fd5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107fd8:	88 90 8c 00 00 00    	mov    %dl,0x8c(%eax)
80107fde:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107fe1:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
80107fe8:	83 e2 f0             	and    $0xfffffff0,%edx
80107feb:	83 ca 02             	or     $0x2,%edx
80107fee:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
80107ff4:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ff7:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
80107ffe:	83 ca 10             	or     $0x10,%edx
80108001:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
80108007:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010800a:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
80108011:	83 e2 9f             	and    $0xffffff9f,%edx
80108014:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
8010801a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010801d:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
80108024:	83 ca 80             	or     $0xffffff80,%edx
80108027:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
8010802d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108030:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
80108037:	83 e2 f0             	and    $0xfffffff0,%edx
8010803a:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
80108040:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108043:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
8010804a:	83 e2 ef             	and    $0xffffffef,%edx
8010804d:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
80108053:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108056:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
8010805d:	83 e2 df             	and    $0xffffffdf,%edx
80108060:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
80108066:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108069:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
80108070:	83 ca 40             	or     $0x40,%edx
80108073:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
80108079:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010807c:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
80108083:	83 ca 80             	or     $0xffffff80,%edx
80108086:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
8010808c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010808f:	88 88 8f 00 00 00    	mov    %cl,0x8f(%eax)

  lgdt(c->gdt, sizeof(c->gdt));
80108095:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108098:	83 c0 70             	add    $0x70,%eax
8010809b:	83 ec 08             	sub    $0x8,%esp
8010809e:	6a 38                	push   $0x38
801080a0:	50                   	push   %eax
801080a1:	e8 34 fb ff ff       	call   80107bda <lgdt>
801080a6:	83 c4 10             	add    $0x10,%esp
  loadgs(SEG_KCPU << 3);
801080a9:	83 ec 0c             	sub    $0xc,%esp
801080ac:	6a 18                	push   $0x18
801080ae:	e8 68 fb ff ff       	call   80107c1b <loadgs>
801080b3:	83 c4 10             	add    $0x10,%esp
  
  // Initialize cpu-local storage.
  cpu = c;
801080b6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801080b9:	65 a3 00 00 00 00    	mov    %eax,%gs:0x0
  proc = 0;
801080bf:	65 c7 05 04 00 00 00 	movl   $0x0,%gs:0x4
801080c6:	00 00 00 00 
}
801080ca:	90                   	nop
801080cb:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801080ce:	c9                   	leave  
801080cf:	c3                   	ret    

801080d0 <walkpgdir>:
// Return the address of the PTE in page table pgdir
// that corresponds to virtual address va.  If alloc!=0,
// create any required page table pages.
static pte_t *
walkpgdir(pde_t *pgdir, const void *va, int alloc)
{
801080d0:	f3 0f 1e fb          	endbr32 
801080d4:	55                   	push   %ebp
801080d5:	89 e5                	mov    %esp,%ebp
801080d7:	83 ec 18             	sub    $0x18,%esp
  pde_t *pde;
  pte_t *pgtab;

  pde = &pgdir[PDX(va)];
801080da:	8b 45 0c             	mov    0xc(%ebp),%eax
801080dd:	c1 e8 16             	shr    $0x16,%eax
801080e0:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
801080e7:	8b 45 08             	mov    0x8(%ebp),%eax
801080ea:	01 d0                	add    %edx,%eax
801080ec:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(*pde & PTE_P){
801080ef:	8b 45 f0             	mov    -0x10(%ebp),%eax
801080f2:	8b 00                	mov    (%eax),%eax
801080f4:	83 e0 01             	and    $0x1,%eax
801080f7:	85 c0                	test   %eax,%eax
801080f9:	74 18                	je     80108113 <walkpgdir+0x43>
    pgtab = (pte_t*)p2v(PTE_ADDR(*pde));
801080fb:	8b 45 f0             	mov    -0x10(%ebp),%eax
801080fe:	8b 00                	mov    (%eax),%eax
80108100:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80108105:	50                   	push   %eax
80108106:	e8 3f fb ff ff       	call   80107c4a <p2v>
8010810b:	83 c4 04             	add    $0x4,%esp
8010810e:	89 45 f4             	mov    %eax,-0xc(%ebp)
80108111:	eb 48                	jmp    8010815b <walkpgdir+0x8b>
  } else {
    if(!alloc || (pgtab = (pte_t*)kalloc()) == 0)
80108113:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80108117:	74 0e                	je     80108127 <walkpgdir+0x57>
80108119:	e8 66 ac ff ff       	call   80102d84 <kalloc>
8010811e:	89 45 f4             	mov    %eax,-0xc(%ebp)
80108121:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80108125:	75 07                	jne    8010812e <walkpgdir+0x5e>
      return 0;
80108127:	b8 00 00 00 00       	mov    $0x0,%eax
8010812c:	eb 44                	jmp    80108172 <walkpgdir+0xa2>
    // Make sure all those PTE_P bits are zero.
    memset(pgtab, 0, PGSIZE);
8010812e:	83 ec 04             	sub    $0x4,%esp
80108131:	68 00 10 00 00       	push   $0x1000
80108136:	6a 00                	push   $0x0
80108138:	ff 75 f4             	pushl  -0xc(%ebp)
8010813b:	e8 e4 d3 ff ff       	call   80105524 <memset>
80108140:	83 c4 10             	add    $0x10,%esp
    // The permissions here are overly generous, but they can
    // be further restricted by the permissions in the page table 
    // entries, if necessary.
    *pde = v2p(pgtab) | PTE_P | PTE_W | PTE_U;
80108143:	83 ec 0c             	sub    $0xc,%esp
80108146:	ff 75 f4             	pushl  -0xc(%ebp)
80108149:	e8 ef fa ff ff       	call   80107c3d <v2p>
8010814e:	83 c4 10             	add    $0x10,%esp
80108151:	83 c8 07             	or     $0x7,%eax
80108154:	89 c2                	mov    %eax,%edx
80108156:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108159:	89 10                	mov    %edx,(%eax)
  }
  return &pgtab[PTX(va)];
8010815b:	8b 45 0c             	mov    0xc(%ebp),%eax
8010815e:	c1 e8 0c             	shr    $0xc,%eax
80108161:	25 ff 03 00 00       	and    $0x3ff,%eax
80108166:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
8010816d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108170:	01 d0                	add    %edx,%eax
}
80108172:	c9                   	leave  
80108173:	c3                   	ret    

80108174 <mappages>:
// Create PTEs for virtual addresses starting at va that refer to
// physical addresses starting at pa. va and size might not
// be page-aligned.
int
mappages(pde_t *pgdir, void *va, uint size, uint pa, int perm)
{
80108174:	f3 0f 1e fb          	endbr32 
80108178:	55                   	push   %ebp
80108179:	89 e5                	mov    %esp,%ebp
8010817b:	83 ec 18             	sub    $0x18,%esp
  char *a, *last;
  pte_t *pte;
  
  a = (char*)PGROUNDDOWN((uint)va);
8010817e:	8b 45 0c             	mov    0xc(%ebp),%eax
80108181:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80108186:	89 45 f4             	mov    %eax,-0xc(%ebp)
  last = (char*)PGROUNDDOWN(((uint)va) + size - 1);
80108189:	8b 55 0c             	mov    0xc(%ebp),%edx
8010818c:	8b 45 10             	mov    0x10(%ebp),%eax
8010818f:	01 d0                	add    %edx,%eax
80108191:	83 e8 01             	sub    $0x1,%eax
80108194:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80108199:	89 45 f0             	mov    %eax,-0x10(%ebp)
  for(;;){
    if((pte = walkpgdir(pgdir, a, 1)) == 0)
8010819c:	83 ec 04             	sub    $0x4,%esp
8010819f:	6a 01                	push   $0x1
801081a1:	ff 75 f4             	pushl  -0xc(%ebp)
801081a4:	ff 75 08             	pushl  0x8(%ebp)
801081a7:	e8 24 ff ff ff       	call   801080d0 <walkpgdir>
801081ac:	83 c4 10             	add    $0x10,%esp
801081af:	89 45 ec             	mov    %eax,-0x14(%ebp)
801081b2:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
801081b6:	75 07                	jne    801081bf <mappages+0x4b>
      return -1;
801081b8:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801081bd:	eb 47                	jmp    80108206 <mappages+0x92>
    if(*pte & PTE_P)
801081bf:	8b 45 ec             	mov    -0x14(%ebp),%eax
801081c2:	8b 00                	mov    (%eax),%eax
801081c4:	83 e0 01             	and    $0x1,%eax
801081c7:	85 c0                	test   %eax,%eax
801081c9:	74 0d                	je     801081d8 <mappages+0x64>
      panic("remap");
801081cb:	83 ec 0c             	sub    $0xc,%esp
801081ce:	68 dc 90 10 80       	push   $0x801090dc
801081d3:	e8 bf 83 ff ff       	call   80100597 <panic>
    *pte = pa | perm | PTE_P;
801081d8:	8b 45 18             	mov    0x18(%ebp),%eax
801081db:	0b 45 14             	or     0x14(%ebp),%eax
801081de:	83 c8 01             	or     $0x1,%eax
801081e1:	89 c2                	mov    %eax,%edx
801081e3:	8b 45 ec             	mov    -0x14(%ebp),%eax
801081e6:	89 10                	mov    %edx,(%eax)
    if(a == last)
801081e8:	8b 45 f4             	mov    -0xc(%ebp),%eax
801081eb:	3b 45 f0             	cmp    -0x10(%ebp),%eax
801081ee:	74 10                	je     80108200 <mappages+0x8c>
      break;
    a += PGSIZE;
801081f0:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
    pa += PGSIZE;
801081f7:	81 45 14 00 10 00 00 	addl   $0x1000,0x14(%ebp)
    if((pte = walkpgdir(pgdir, a, 1)) == 0)
801081fe:	eb 9c                	jmp    8010819c <mappages+0x28>
      break;
80108200:	90                   	nop
  }
  return 0;
80108201:	b8 00 00 00 00       	mov    $0x0,%eax
}
80108206:	c9                   	leave  
80108207:	c3                   	ret    

80108208 <setupkvm>:
};

// Set up kernel part of a page table.
pde_t*
setupkvm(void)
{
80108208:	f3 0f 1e fb          	endbr32 
8010820c:	55                   	push   %ebp
8010820d:	89 e5                	mov    %esp,%ebp
8010820f:	53                   	push   %ebx
80108210:	83 ec 14             	sub    $0x14,%esp
  pde_t *pgdir;
  struct kmap *k;

  if((pgdir = (pde_t*)kalloc()) == 0)
80108213:	e8 6c ab ff ff       	call   80102d84 <kalloc>
80108218:	89 45 f0             	mov    %eax,-0x10(%ebp)
8010821b:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
8010821f:	75 0a                	jne    8010822b <setupkvm+0x23>
    return 0;
80108221:	b8 00 00 00 00       	mov    $0x0,%eax
80108226:	e9 8e 00 00 00       	jmp    801082b9 <setupkvm+0xb1>
  memset(pgdir, 0, PGSIZE);
8010822b:	83 ec 04             	sub    $0x4,%esp
8010822e:	68 00 10 00 00       	push   $0x1000
80108233:	6a 00                	push   $0x0
80108235:	ff 75 f0             	pushl  -0x10(%ebp)
80108238:	e8 e7 d2 ff ff       	call   80105524 <memset>
8010823d:	83 c4 10             	add    $0x10,%esp
  if (p2v(PHYSTOP) > (void*)DEVSPACE)
80108240:	83 ec 0c             	sub    $0xc,%esp
80108243:	68 00 00 00 0e       	push   $0xe000000
80108248:	e8 fd f9 ff ff       	call   80107c4a <p2v>
8010824d:	83 c4 10             	add    $0x10,%esp
80108250:	3d 00 00 00 fe       	cmp    $0xfe000000,%eax
80108255:	76 0d                	jbe    80108264 <setupkvm+0x5c>
    panic("PHYSTOP too high");
80108257:	83 ec 0c             	sub    $0xc,%esp
8010825a:	68 e2 90 10 80       	push   $0x801090e2
8010825f:	e8 33 83 ff ff       	call   80100597 <panic>
  for(k = kmap; k < &kmap[NELEM(kmap)]; k++)
80108264:	c7 45 f4 c0 c4 10 80 	movl   $0x8010c4c0,-0xc(%ebp)
8010826b:	eb 40                	jmp    801082ad <setupkvm+0xa5>
    if(mappages(pgdir, k->virt, k->phys_end - k->phys_start, 
8010826d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108270:	8b 48 0c             	mov    0xc(%eax),%ecx
                (uint)k->phys_start, k->perm) < 0)
80108273:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108276:	8b 50 04             	mov    0x4(%eax),%edx
    if(mappages(pgdir, k->virt, k->phys_end - k->phys_start, 
80108279:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010827c:	8b 58 08             	mov    0x8(%eax),%ebx
8010827f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108282:	8b 40 04             	mov    0x4(%eax),%eax
80108285:	29 c3                	sub    %eax,%ebx
80108287:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010828a:	8b 00                	mov    (%eax),%eax
8010828c:	83 ec 0c             	sub    $0xc,%esp
8010828f:	51                   	push   %ecx
80108290:	52                   	push   %edx
80108291:	53                   	push   %ebx
80108292:	50                   	push   %eax
80108293:	ff 75 f0             	pushl  -0x10(%ebp)
80108296:	e8 d9 fe ff ff       	call   80108174 <mappages>
8010829b:	83 c4 20             	add    $0x20,%esp
8010829e:	85 c0                	test   %eax,%eax
801082a0:	79 07                	jns    801082a9 <setupkvm+0xa1>
      return 0;
801082a2:	b8 00 00 00 00       	mov    $0x0,%eax
801082a7:	eb 10                	jmp    801082b9 <setupkvm+0xb1>
  for(k = kmap; k < &kmap[NELEM(kmap)]; k++)
801082a9:	83 45 f4 10          	addl   $0x10,-0xc(%ebp)
801082ad:	81 7d f4 00 c5 10 80 	cmpl   $0x8010c500,-0xc(%ebp)
801082b4:	72 b7                	jb     8010826d <setupkvm+0x65>
  return pgdir;
801082b6:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
801082b9:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801082bc:	c9                   	leave  
801082bd:	c3                   	ret    

801082be <kvmalloc>:

// Allocate one page table for the machine for the kernel address
// space for scheduler processes.
void
kvmalloc(void)
{
801082be:	f3 0f 1e fb          	endbr32 
801082c2:	55                   	push   %ebp
801082c3:	89 e5                	mov    %esp,%ebp
801082c5:	83 ec 08             	sub    $0x8,%esp
  kpgdir = setupkvm();
801082c8:	e8 3b ff ff ff       	call   80108208 <setupkvm>
801082cd:	a3 58 61 11 80       	mov    %eax,0x80116158
  switchkvm();
801082d2:	e8 03 00 00 00       	call   801082da <switchkvm>
}
801082d7:	90                   	nop
801082d8:	c9                   	leave  
801082d9:	c3                   	ret    

801082da <switchkvm>:

// Switch h/w page table register to the kernel-only page table,
// for when no process is running.
void
switchkvm(void)
{
801082da:	f3 0f 1e fb          	endbr32 
801082de:	55                   	push   %ebp
801082df:	89 e5                	mov    %esp,%ebp
  lcr3(v2p(kpgdir));   // switch to the kernel page table
801082e1:	a1 58 61 11 80       	mov    0x80116158,%eax
801082e6:	50                   	push   %eax
801082e7:	e8 51 f9 ff ff       	call   80107c3d <v2p>
801082ec:	83 c4 04             	add    $0x4,%esp
801082ef:	50                   	push   %eax
801082f0:	e8 3c f9 ff ff       	call   80107c31 <lcr3>
801082f5:	83 c4 04             	add    $0x4,%esp
}
801082f8:	90                   	nop
801082f9:	c9                   	leave  
801082fa:	c3                   	ret    

801082fb <switchuvm>:

// Switch TSS and h/w page table to correspond to process p.
void
switchuvm(struct proc *p)
{
801082fb:	f3 0f 1e fb          	endbr32 
801082ff:	55                   	push   %ebp
80108300:	89 e5                	mov    %esp,%ebp
80108302:	56                   	push   %esi
80108303:	53                   	push   %ebx
  pushcli();
80108304:	e8 0d d1 ff ff       	call   80105416 <pushcli>
  cpu->gdt[SEG_TSS] = SEG16(STS_T32A, &cpu->ts, sizeof(cpu->ts)-1, 0);
80108309:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
8010830f:	65 8b 15 00 00 00 00 	mov    %gs:0x0,%edx
80108316:	83 c2 08             	add    $0x8,%edx
80108319:	89 d6                	mov    %edx,%esi
8010831b:	65 8b 15 00 00 00 00 	mov    %gs:0x0,%edx
80108322:	83 c2 08             	add    $0x8,%edx
80108325:	c1 ea 10             	shr    $0x10,%edx
80108328:	89 d3                	mov    %edx,%ebx
8010832a:	65 8b 15 00 00 00 00 	mov    %gs:0x0,%edx
80108331:	83 c2 08             	add    $0x8,%edx
80108334:	c1 ea 18             	shr    $0x18,%edx
80108337:	89 d1                	mov    %edx,%ecx
80108339:	66 c7 80 a0 00 00 00 	movw   $0x67,0xa0(%eax)
80108340:	67 00 
80108342:	66 89 b0 a2 00 00 00 	mov    %si,0xa2(%eax)
80108349:	88 98 a4 00 00 00    	mov    %bl,0xa4(%eax)
8010834f:	0f b6 90 a5 00 00 00 	movzbl 0xa5(%eax),%edx
80108356:	83 e2 f0             	and    $0xfffffff0,%edx
80108359:	83 ca 09             	or     $0x9,%edx
8010835c:	88 90 a5 00 00 00    	mov    %dl,0xa5(%eax)
80108362:	0f b6 90 a5 00 00 00 	movzbl 0xa5(%eax),%edx
80108369:	83 ca 10             	or     $0x10,%edx
8010836c:	88 90 a5 00 00 00    	mov    %dl,0xa5(%eax)
80108372:	0f b6 90 a5 00 00 00 	movzbl 0xa5(%eax),%edx
80108379:	83 e2 9f             	and    $0xffffff9f,%edx
8010837c:	88 90 a5 00 00 00    	mov    %dl,0xa5(%eax)
80108382:	0f b6 90 a5 00 00 00 	movzbl 0xa5(%eax),%edx
80108389:	83 ca 80             	or     $0xffffff80,%edx
8010838c:	88 90 a5 00 00 00    	mov    %dl,0xa5(%eax)
80108392:	0f b6 90 a6 00 00 00 	movzbl 0xa6(%eax),%edx
80108399:	83 e2 f0             	and    $0xfffffff0,%edx
8010839c:	88 90 a6 00 00 00    	mov    %dl,0xa6(%eax)
801083a2:	0f b6 90 a6 00 00 00 	movzbl 0xa6(%eax),%edx
801083a9:	83 e2 ef             	and    $0xffffffef,%edx
801083ac:	88 90 a6 00 00 00    	mov    %dl,0xa6(%eax)
801083b2:	0f b6 90 a6 00 00 00 	movzbl 0xa6(%eax),%edx
801083b9:	83 e2 df             	and    $0xffffffdf,%edx
801083bc:	88 90 a6 00 00 00    	mov    %dl,0xa6(%eax)
801083c2:	0f b6 90 a6 00 00 00 	movzbl 0xa6(%eax),%edx
801083c9:	83 ca 40             	or     $0x40,%edx
801083cc:	88 90 a6 00 00 00    	mov    %dl,0xa6(%eax)
801083d2:	0f b6 90 a6 00 00 00 	movzbl 0xa6(%eax),%edx
801083d9:	83 e2 7f             	and    $0x7f,%edx
801083dc:	88 90 a6 00 00 00    	mov    %dl,0xa6(%eax)
801083e2:	88 88 a7 00 00 00    	mov    %cl,0xa7(%eax)
  cpu->gdt[SEG_TSS].s = 0;
801083e8:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
801083ee:	0f b6 90 a5 00 00 00 	movzbl 0xa5(%eax),%edx
801083f5:	83 e2 ef             	and    $0xffffffef,%edx
801083f8:	88 90 a5 00 00 00    	mov    %dl,0xa5(%eax)
  cpu->ts.ss0 = SEG_KDATA << 3;
801083fe:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80108404:	66 c7 40 10 10 00    	movw   $0x10,0x10(%eax)
  cpu->ts.esp0 = (uint)proc->kstack + KSTACKSIZE;
8010840a:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80108410:	8b 40 08             	mov    0x8(%eax),%eax
80108413:	89 c2                	mov    %eax,%edx
80108415:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
8010841b:	81 c2 00 10 00 00    	add    $0x1000,%edx
80108421:	89 50 0c             	mov    %edx,0xc(%eax)
  ltr(SEG_TSS << 3);
80108424:	83 ec 0c             	sub    $0xc,%esp
80108427:	6a 30                	push   $0x30
80108429:	e8 d6 f7 ff ff       	call   80107c04 <ltr>
8010842e:	83 c4 10             	add    $0x10,%esp
  if(p->pgdir == 0)
80108431:	8b 45 08             	mov    0x8(%ebp),%eax
80108434:	8b 40 04             	mov    0x4(%eax),%eax
80108437:	85 c0                	test   %eax,%eax
80108439:	75 0d                	jne    80108448 <switchuvm+0x14d>
    panic("switchuvm: no pgdir");
8010843b:	83 ec 0c             	sub    $0xc,%esp
8010843e:	68 f3 90 10 80       	push   $0x801090f3
80108443:	e8 4f 81 ff ff       	call   80100597 <panic>
  lcr3(v2p(p->pgdir));  // switch to new address space
80108448:	8b 45 08             	mov    0x8(%ebp),%eax
8010844b:	8b 40 04             	mov    0x4(%eax),%eax
8010844e:	83 ec 0c             	sub    $0xc,%esp
80108451:	50                   	push   %eax
80108452:	e8 e6 f7 ff ff       	call   80107c3d <v2p>
80108457:	83 c4 10             	add    $0x10,%esp
8010845a:	83 ec 0c             	sub    $0xc,%esp
8010845d:	50                   	push   %eax
8010845e:	e8 ce f7 ff ff       	call   80107c31 <lcr3>
80108463:	83 c4 10             	add    $0x10,%esp
  popcli();
80108466:	e8 f4 cf ff ff       	call   8010545f <popcli>
}
8010846b:	90                   	nop
8010846c:	8d 65 f8             	lea    -0x8(%ebp),%esp
8010846f:	5b                   	pop    %ebx
80108470:	5e                   	pop    %esi
80108471:	5d                   	pop    %ebp
80108472:	c3                   	ret    

80108473 <inituvm>:

// Load the initcode into address 0 of pgdir.
// sz must be less than a page.
void
inituvm(pde_t *pgdir, char *init, uint sz)
{
80108473:	f3 0f 1e fb          	endbr32 
80108477:	55                   	push   %ebp
80108478:	89 e5                	mov    %esp,%ebp
8010847a:	83 ec 18             	sub    $0x18,%esp
  char *mem;
  
  if(sz >= PGSIZE)
8010847d:	81 7d 10 ff 0f 00 00 	cmpl   $0xfff,0x10(%ebp)
80108484:	76 0d                	jbe    80108493 <inituvm+0x20>
    panic("inituvm: more than a page");
80108486:	83 ec 0c             	sub    $0xc,%esp
80108489:	68 07 91 10 80       	push   $0x80109107
8010848e:	e8 04 81 ff ff       	call   80100597 <panic>
  mem = kalloc();
80108493:	e8 ec a8 ff ff       	call   80102d84 <kalloc>
80108498:	89 45 f4             	mov    %eax,-0xc(%ebp)
  memset(mem, 0, PGSIZE);
8010849b:	83 ec 04             	sub    $0x4,%esp
8010849e:	68 00 10 00 00       	push   $0x1000
801084a3:	6a 00                	push   $0x0
801084a5:	ff 75 f4             	pushl  -0xc(%ebp)
801084a8:	e8 77 d0 ff ff       	call   80105524 <memset>
801084ad:	83 c4 10             	add    $0x10,%esp
  mappages(pgdir, 0, PGSIZE, v2p(mem), PTE_W|PTE_U);
801084b0:	83 ec 0c             	sub    $0xc,%esp
801084b3:	ff 75 f4             	pushl  -0xc(%ebp)
801084b6:	e8 82 f7 ff ff       	call   80107c3d <v2p>
801084bb:	83 c4 10             	add    $0x10,%esp
801084be:	83 ec 0c             	sub    $0xc,%esp
801084c1:	6a 06                	push   $0x6
801084c3:	50                   	push   %eax
801084c4:	68 00 10 00 00       	push   $0x1000
801084c9:	6a 00                	push   $0x0
801084cb:	ff 75 08             	pushl  0x8(%ebp)
801084ce:	e8 a1 fc ff ff       	call   80108174 <mappages>
801084d3:	83 c4 20             	add    $0x20,%esp
  memmove(mem, init, sz);
801084d6:	83 ec 04             	sub    $0x4,%esp
801084d9:	ff 75 10             	pushl  0x10(%ebp)
801084dc:	ff 75 0c             	pushl  0xc(%ebp)
801084df:	ff 75 f4             	pushl  -0xc(%ebp)
801084e2:	e8 04 d1 ff ff       	call   801055eb <memmove>
801084e7:	83 c4 10             	add    $0x10,%esp
}
801084ea:	90                   	nop
801084eb:	c9                   	leave  
801084ec:	c3                   	ret    

801084ed <loaduvm>:

// Load a program segment into pgdir.  addr must be page-aligned
// and the pages from addr to addr+sz must already be mapped.
int
loaduvm(pde_t *pgdir, char *addr, struct inode *ip, uint offset, uint sz)
{
801084ed:	f3 0f 1e fb          	endbr32 
801084f1:	55                   	push   %ebp
801084f2:	89 e5                	mov    %esp,%ebp
801084f4:	53                   	push   %ebx
801084f5:	83 ec 14             	sub    $0x14,%esp
  uint i, pa, n;
  pte_t *pte;

  if((uint) addr % PGSIZE != 0)
801084f8:	8b 45 0c             	mov    0xc(%ebp),%eax
801084fb:	25 ff 0f 00 00       	and    $0xfff,%eax
80108500:	85 c0                	test   %eax,%eax
80108502:	74 0d                	je     80108511 <loaduvm+0x24>
    panic("loaduvm: addr must be page aligned");
80108504:	83 ec 0c             	sub    $0xc,%esp
80108507:	68 24 91 10 80       	push   $0x80109124
8010850c:	e8 86 80 ff ff       	call   80100597 <panic>
  for(i = 0; i < sz; i += PGSIZE){
80108511:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80108518:	e9 95 00 00 00       	jmp    801085b2 <loaduvm+0xc5>
    if((pte = walkpgdir(pgdir, addr+i, 0)) == 0)
8010851d:	8b 55 0c             	mov    0xc(%ebp),%edx
80108520:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108523:	01 d0                	add    %edx,%eax
80108525:	83 ec 04             	sub    $0x4,%esp
80108528:	6a 00                	push   $0x0
8010852a:	50                   	push   %eax
8010852b:	ff 75 08             	pushl  0x8(%ebp)
8010852e:	e8 9d fb ff ff       	call   801080d0 <walkpgdir>
80108533:	83 c4 10             	add    $0x10,%esp
80108536:	89 45 ec             	mov    %eax,-0x14(%ebp)
80108539:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
8010853d:	75 0d                	jne    8010854c <loaduvm+0x5f>
      panic("loaduvm: address should exist");
8010853f:	83 ec 0c             	sub    $0xc,%esp
80108542:	68 47 91 10 80       	push   $0x80109147
80108547:	e8 4b 80 ff ff       	call   80100597 <panic>
    pa = PTE_ADDR(*pte);
8010854c:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010854f:	8b 00                	mov    (%eax),%eax
80108551:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80108556:	89 45 e8             	mov    %eax,-0x18(%ebp)
    if(sz - i < PGSIZE)
80108559:	8b 45 18             	mov    0x18(%ebp),%eax
8010855c:	2b 45 f4             	sub    -0xc(%ebp),%eax
8010855f:	3d ff 0f 00 00       	cmp    $0xfff,%eax
80108564:	77 0b                	ja     80108571 <loaduvm+0x84>
      n = sz - i;
80108566:	8b 45 18             	mov    0x18(%ebp),%eax
80108569:	2b 45 f4             	sub    -0xc(%ebp),%eax
8010856c:	89 45 f0             	mov    %eax,-0x10(%ebp)
8010856f:	eb 07                	jmp    80108578 <loaduvm+0x8b>
    else
      n = PGSIZE;
80108571:	c7 45 f0 00 10 00 00 	movl   $0x1000,-0x10(%ebp)
    if(readi(ip, p2v(pa), offset+i, n) != n)
80108578:	8b 55 14             	mov    0x14(%ebp),%edx
8010857b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010857e:	8d 1c 02             	lea    (%edx,%eax,1),%ebx
80108581:	83 ec 0c             	sub    $0xc,%esp
80108584:	ff 75 e8             	pushl  -0x18(%ebp)
80108587:	e8 be f6 ff ff       	call   80107c4a <p2v>
8010858c:	83 c4 10             	add    $0x10,%esp
8010858f:	ff 75 f0             	pushl  -0x10(%ebp)
80108592:	53                   	push   %ebx
80108593:	50                   	push   %eax
80108594:	ff 75 10             	pushl  0x10(%ebp)
80108597:	e8 fa 99 ff ff       	call   80101f96 <readi>
8010859c:	83 c4 10             	add    $0x10,%esp
8010859f:	39 45 f0             	cmp    %eax,-0x10(%ebp)
801085a2:	74 07                	je     801085ab <loaduvm+0xbe>
      return -1;
801085a4:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801085a9:	eb 18                	jmp    801085c3 <loaduvm+0xd6>
  for(i = 0; i < sz; i += PGSIZE){
801085ab:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
801085b2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801085b5:	3b 45 18             	cmp    0x18(%ebp),%eax
801085b8:	0f 82 5f ff ff ff    	jb     8010851d <loaduvm+0x30>
  }
  return 0;
801085be:	b8 00 00 00 00       	mov    $0x0,%eax
}
801085c3:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801085c6:	c9                   	leave  
801085c7:	c3                   	ret    

801085c8 <allocuvm>:

// Allocate page tables and physical memory to grow process from oldsz to
// newsz, which need not be page aligned.  Returns new size or 0 on error.
int
allocuvm(pde_t *pgdir, uint oldsz, uint newsz)
{
801085c8:	f3 0f 1e fb          	endbr32 
801085cc:	55                   	push   %ebp
801085cd:	89 e5                	mov    %esp,%ebp
801085cf:	83 ec 18             	sub    $0x18,%esp
  char *mem;
  uint a;

  if(newsz >= KERNBASE)
801085d2:	8b 45 10             	mov    0x10(%ebp),%eax
801085d5:	85 c0                	test   %eax,%eax
801085d7:	79 0a                	jns    801085e3 <allocuvm+0x1b>
    return 0;
801085d9:	b8 00 00 00 00       	mov    $0x0,%eax
801085de:	e9 ae 00 00 00       	jmp    80108691 <allocuvm+0xc9>
  if(newsz < oldsz)
801085e3:	8b 45 10             	mov    0x10(%ebp),%eax
801085e6:	3b 45 0c             	cmp    0xc(%ebp),%eax
801085e9:	73 08                	jae    801085f3 <allocuvm+0x2b>
    return oldsz;
801085eb:	8b 45 0c             	mov    0xc(%ebp),%eax
801085ee:	e9 9e 00 00 00       	jmp    80108691 <allocuvm+0xc9>

  a = PGROUNDUP(oldsz);
801085f3:	8b 45 0c             	mov    0xc(%ebp),%eax
801085f6:	05 ff 0f 00 00       	add    $0xfff,%eax
801085fb:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80108600:	89 45 f4             	mov    %eax,-0xc(%ebp)
  for(; a < newsz; a += PGSIZE){
80108603:	eb 7d                	jmp    80108682 <allocuvm+0xba>
    mem = kalloc();
80108605:	e8 7a a7 ff ff       	call   80102d84 <kalloc>
8010860a:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(mem == 0){
8010860d:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80108611:	75 2b                	jne    8010863e <allocuvm+0x76>
      cprintf("allocuvm out of memory\n");
80108613:	83 ec 0c             	sub    $0xc,%esp
80108616:	68 65 91 10 80       	push   $0x80109165
8010861b:	e8 be 7d ff ff       	call   801003de <cprintf>
80108620:	83 c4 10             	add    $0x10,%esp
      deallocuvm(pgdir, newsz, oldsz);
80108623:	83 ec 04             	sub    $0x4,%esp
80108626:	ff 75 0c             	pushl  0xc(%ebp)
80108629:	ff 75 10             	pushl  0x10(%ebp)
8010862c:	ff 75 08             	pushl  0x8(%ebp)
8010862f:	e8 5f 00 00 00       	call   80108693 <deallocuvm>
80108634:	83 c4 10             	add    $0x10,%esp
      return 0;
80108637:	b8 00 00 00 00       	mov    $0x0,%eax
8010863c:	eb 53                	jmp    80108691 <allocuvm+0xc9>
    }
    memset(mem, 0, PGSIZE);
8010863e:	83 ec 04             	sub    $0x4,%esp
80108641:	68 00 10 00 00       	push   $0x1000
80108646:	6a 00                	push   $0x0
80108648:	ff 75 f0             	pushl  -0x10(%ebp)
8010864b:	e8 d4 ce ff ff       	call   80105524 <memset>
80108650:	83 c4 10             	add    $0x10,%esp
    mappages(pgdir, (char*)a, PGSIZE, v2p(mem), PTE_W|PTE_U);
80108653:	83 ec 0c             	sub    $0xc,%esp
80108656:	ff 75 f0             	pushl  -0x10(%ebp)
80108659:	e8 df f5 ff ff       	call   80107c3d <v2p>
8010865e:	83 c4 10             	add    $0x10,%esp
80108661:	8b 55 f4             	mov    -0xc(%ebp),%edx
80108664:	83 ec 0c             	sub    $0xc,%esp
80108667:	6a 06                	push   $0x6
80108669:	50                   	push   %eax
8010866a:	68 00 10 00 00       	push   $0x1000
8010866f:	52                   	push   %edx
80108670:	ff 75 08             	pushl  0x8(%ebp)
80108673:	e8 fc fa ff ff       	call   80108174 <mappages>
80108678:	83 c4 20             	add    $0x20,%esp
  for(; a < newsz; a += PGSIZE){
8010867b:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80108682:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108685:	3b 45 10             	cmp    0x10(%ebp),%eax
80108688:	0f 82 77 ff ff ff    	jb     80108605 <allocuvm+0x3d>
  }
  return newsz;
8010868e:	8b 45 10             	mov    0x10(%ebp),%eax
}
80108691:	c9                   	leave  
80108692:	c3                   	ret    

80108693 <deallocuvm>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
int
deallocuvm(pde_t *pgdir, uint oldsz, uint newsz)
{
80108693:	f3 0f 1e fb          	endbr32 
80108697:	55                   	push   %ebp
80108698:	89 e5                	mov    %esp,%ebp
8010869a:	83 ec 18             	sub    $0x18,%esp
  pte_t *pte;
  uint a, pa;

  if(newsz >= oldsz)
8010869d:	8b 45 10             	mov    0x10(%ebp),%eax
801086a0:	3b 45 0c             	cmp    0xc(%ebp),%eax
801086a3:	72 08                	jb     801086ad <deallocuvm+0x1a>
    return oldsz;
801086a5:	8b 45 0c             	mov    0xc(%ebp),%eax
801086a8:	e9 a5 00 00 00       	jmp    80108752 <deallocuvm+0xbf>

  a = PGROUNDUP(newsz);
801086ad:	8b 45 10             	mov    0x10(%ebp),%eax
801086b0:	05 ff 0f 00 00       	add    $0xfff,%eax
801086b5:	25 00 f0 ff ff       	and    $0xfffff000,%eax
801086ba:	89 45 f4             	mov    %eax,-0xc(%ebp)
  for(; a  < oldsz; a += PGSIZE){
801086bd:	e9 81 00 00 00       	jmp    80108743 <deallocuvm+0xb0>
    pte = walkpgdir(pgdir, (char*)a, 0);
801086c2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801086c5:	83 ec 04             	sub    $0x4,%esp
801086c8:	6a 00                	push   $0x0
801086ca:	50                   	push   %eax
801086cb:	ff 75 08             	pushl  0x8(%ebp)
801086ce:	e8 fd f9 ff ff       	call   801080d0 <walkpgdir>
801086d3:	83 c4 10             	add    $0x10,%esp
801086d6:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(!pte)
801086d9:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801086dd:	75 09                	jne    801086e8 <deallocuvm+0x55>
      a += (NPTENTRIES - 1) * PGSIZE;
801086df:	81 45 f4 00 f0 3f 00 	addl   $0x3ff000,-0xc(%ebp)
801086e6:	eb 54                	jmp    8010873c <deallocuvm+0xa9>
    else if((*pte & PTE_P) != 0){
801086e8:	8b 45 f0             	mov    -0x10(%ebp),%eax
801086eb:	8b 00                	mov    (%eax),%eax
801086ed:	83 e0 01             	and    $0x1,%eax
801086f0:	85 c0                	test   %eax,%eax
801086f2:	74 48                	je     8010873c <deallocuvm+0xa9>
      pa = PTE_ADDR(*pte);
801086f4:	8b 45 f0             	mov    -0x10(%ebp),%eax
801086f7:	8b 00                	mov    (%eax),%eax
801086f9:	25 00 f0 ff ff       	and    $0xfffff000,%eax
801086fe:	89 45 ec             	mov    %eax,-0x14(%ebp)
      if(pa == 0)
80108701:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80108705:	75 0d                	jne    80108714 <deallocuvm+0x81>
        panic("kfree");
80108707:	83 ec 0c             	sub    $0xc,%esp
8010870a:	68 7d 91 10 80       	push   $0x8010917d
8010870f:	e8 83 7e ff ff       	call   80100597 <panic>
      char *v = p2v(pa);
80108714:	83 ec 0c             	sub    $0xc,%esp
80108717:	ff 75 ec             	pushl  -0x14(%ebp)
8010871a:	e8 2b f5 ff ff       	call   80107c4a <p2v>
8010871f:	83 c4 10             	add    $0x10,%esp
80108722:	89 45 e8             	mov    %eax,-0x18(%ebp)
      kfree(v);
80108725:	83 ec 0c             	sub    $0xc,%esp
80108728:	ff 75 e8             	pushl  -0x18(%ebp)
8010872b:	e8 a6 a5 ff ff       	call   80102cd6 <kfree>
80108730:	83 c4 10             	add    $0x10,%esp
      *pte = 0;
80108733:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108736:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  for(; a  < oldsz; a += PGSIZE){
8010873c:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80108743:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108746:	3b 45 0c             	cmp    0xc(%ebp),%eax
80108749:	0f 82 73 ff ff ff    	jb     801086c2 <deallocuvm+0x2f>
    }
  }
  return newsz;
8010874f:	8b 45 10             	mov    0x10(%ebp),%eax
}
80108752:	c9                   	leave  
80108753:	c3                   	ret    

80108754 <freevm>:

// Free a page table and all the physical memory pages
// in the user part.
void
freevm(pde_t *pgdir)
{
80108754:	f3 0f 1e fb          	endbr32 
80108758:	55                   	push   %ebp
80108759:	89 e5                	mov    %esp,%ebp
8010875b:	83 ec 18             	sub    $0x18,%esp
  uint i;

  if(pgdir == 0)
8010875e:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
80108762:	75 0d                	jne    80108771 <freevm+0x1d>
    panic("freevm: no pgdir");
80108764:	83 ec 0c             	sub    $0xc,%esp
80108767:	68 83 91 10 80       	push   $0x80109183
8010876c:	e8 26 7e ff ff       	call   80100597 <panic>
  deallocuvm(pgdir, KERNBASE, 0);
80108771:	83 ec 04             	sub    $0x4,%esp
80108774:	6a 00                	push   $0x0
80108776:	68 00 00 00 80       	push   $0x80000000
8010877b:	ff 75 08             	pushl  0x8(%ebp)
8010877e:	e8 10 ff ff ff       	call   80108693 <deallocuvm>
80108783:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < NPDENTRIES; i++){
80108786:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010878d:	eb 4f                	jmp    801087de <freevm+0x8a>
    if(pgdir[i] & PTE_P){
8010878f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108792:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80108799:	8b 45 08             	mov    0x8(%ebp),%eax
8010879c:	01 d0                	add    %edx,%eax
8010879e:	8b 00                	mov    (%eax),%eax
801087a0:	83 e0 01             	and    $0x1,%eax
801087a3:	85 c0                	test   %eax,%eax
801087a5:	74 33                	je     801087da <freevm+0x86>
      char * v = p2v(PTE_ADDR(pgdir[i]));
801087a7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801087aa:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
801087b1:	8b 45 08             	mov    0x8(%ebp),%eax
801087b4:	01 d0                	add    %edx,%eax
801087b6:	8b 00                	mov    (%eax),%eax
801087b8:	25 00 f0 ff ff       	and    $0xfffff000,%eax
801087bd:	83 ec 0c             	sub    $0xc,%esp
801087c0:	50                   	push   %eax
801087c1:	e8 84 f4 ff ff       	call   80107c4a <p2v>
801087c6:	83 c4 10             	add    $0x10,%esp
801087c9:	89 45 f0             	mov    %eax,-0x10(%ebp)
      kfree(v);
801087cc:	83 ec 0c             	sub    $0xc,%esp
801087cf:	ff 75 f0             	pushl  -0x10(%ebp)
801087d2:	e8 ff a4 ff ff       	call   80102cd6 <kfree>
801087d7:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < NPDENTRIES; i++){
801087da:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801087de:	81 7d f4 ff 03 00 00 	cmpl   $0x3ff,-0xc(%ebp)
801087e5:	76 a8                	jbe    8010878f <freevm+0x3b>
    }
  }
  kfree((char*)pgdir);
801087e7:	83 ec 0c             	sub    $0xc,%esp
801087ea:	ff 75 08             	pushl  0x8(%ebp)
801087ed:	e8 e4 a4 ff ff       	call   80102cd6 <kfree>
801087f2:	83 c4 10             	add    $0x10,%esp
}
801087f5:	90                   	nop
801087f6:	c9                   	leave  
801087f7:	c3                   	ret    

801087f8 <clearpteu>:

// Clear PTE_U on a page. Used to create an inaccessible
// page beneath the user stack.
void
clearpteu(pde_t *pgdir, char *uva)
{
801087f8:	f3 0f 1e fb          	endbr32 
801087fc:	55                   	push   %ebp
801087fd:	89 e5                	mov    %esp,%ebp
801087ff:	83 ec 18             	sub    $0x18,%esp
  pte_t *pte;

  pte = walkpgdir(pgdir, uva, 0);
80108802:	83 ec 04             	sub    $0x4,%esp
80108805:	6a 00                	push   $0x0
80108807:	ff 75 0c             	pushl  0xc(%ebp)
8010880a:	ff 75 08             	pushl  0x8(%ebp)
8010880d:	e8 be f8 ff ff       	call   801080d0 <walkpgdir>
80108812:	83 c4 10             	add    $0x10,%esp
80108815:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(pte == 0)
80108818:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010881c:	75 0d                	jne    8010882b <clearpteu+0x33>
    panic("clearpteu");
8010881e:	83 ec 0c             	sub    $0xc,%esp
80108821:	68 94 91 10 80       	push   $0x80109194
80108826:	e8 6c 7d ff ff       	call   80100597 <panic>
  *pte &= ~PTE_U;
8010882b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010882e:	8b 00                	mov    (%eax),%eax
80108830:	83 e0 fb             	and    $0xfffffffb,%eax
80108833:	89 c2                	mov    %eax,%edx
80108835:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108838:	89 10                	mov    %edx,(%eax)
}
8010883a:	90                   	nop
8010883b:	c9                   	leave  
8010883c:	c3                   	ret    

8010883d <copyuvm>:

// Given a parent process's page table, create a copy
// of it for a child.
pde_t*
copyuvm(pde_t *pgdir, uint sz)
{
8010883d:	f3 0f 1e fb          	endbr32 
80108841:	55                   	push   %ebp
80108842:	89 e5                	mov    %esp,%ebp
80108844:	53                   	push   %ebx
80108845:	83 ec 24             	sub    $0x24,%esp
  pde_t *d;
  pte_t *pte;
  uint pa, i, flags;
  char *mem;

  if((d = setupkvm()) == 0)
80108848:	e8 bb f9 ff ff       	call   80108208 <setupkvm>
8010884d:	89 45 f0             	mov    %eax,-0x10(%ebp)
80108850:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80108854:	75 0a                	jne    80108860 <copyuvm+0x23>
    return 0;
80108856:	b8 00 00 00 00       	mov    $0x0,%eax
8010885b:	e9 f6 00 00 00       	jmp    80108956 <copyuvm+0x119>
  for(i = 0; i < sz; i += PGSIZE){
80108860:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80108867:	e9 c2 00 00 00       	jmp    8010892e <copyuvm+0xf1>
    if((pte = walkpgdir(pgdir, (void *) i, 0)) == 0)
8010886c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010886f:	83 ec 04             	sub    $0x4,%esp
80108872:	6a 00                	push   $0x0
80108874:	50                   	push   %eax
80108875:	ff 75 08             	pushl  0x8(%ebp)
80108878:	e8 53 f8 ff ff       	call   801080d0 <walkpgdir>
8010887d:	83 c4 10             	add    $0x10,%esp
80108880:	89 45 ec             	mov    %eax,-0x14(%ebp)
80108883:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80108887:	75 0d                	jne    80108896 <copyuvm+0x59>
      panic("copyuvm: pte should exist");
80108889:	83 ec 0c             	sub    $0xc,%esp
8010888c:	68 9e 91 10 80       	push   $0x8010919e
80108891:	e8 01 7d ff ff       	call   80100597 <panic>
    if(!(*pte & PTE_P))
80108896:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108899:	8b 00                	mov    (%eax),%eax
8010889b:	83 e0 01             	and    $0x1,%eax
8010889e:	85 c0                	test   %eax,%eax
801088a0:	75 0d                	jne    801088af <copyuvm+0x72>
      panic("copyuvm: page not present");
801088a2:	83 ec 0c             	sub    $0xc,%esp
801088a5:	68 b8 91 10 80       	push   $0x801091b8
801088aa:	e8 e8 7c ff ff       	call   80100597 <panic>
    pa = PTE_ADDR(*pte);
801088af:	8b 45 ec             	mov    -0x14(%ebp),%eax
801088b2:	8b 00                	mov    (%eax),%eax
801088b4:	25 00 f0 ff ff       	and    $0xfffff000,%eax
801088b9:	89 45 e8             	mov    %eax,-0x18(%ebp)
    flags = PTE_FLAGS(*pte);
801088bc:	8b 45 ec             	mov    -0x14(%ebp),%eax
801088bf:	8b 00                	mov    (%eax),%eax
801088c1:	25 ff 0f 00 00       	and    $0xfff,%eax
801088c6:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if((mem = kalloc()) == 0)
801088c9:	e8 b6 a4 ff ff       	call   80102d84 <kalloc>
801088ce:	89 45 e0             	mov    %eax,-0x20(%ebp)
801088d1:	83 7d e0 00          	cmpl   $0x0,-0x20(%ebp)
801088d5:	74 68                	je     8010893f <copyuvm+0x102>
      goto bad;
    memmove(mem, (char*)p2v(pa), PGSIZE);
801088d7:	83 ec 0c             	sub    $0xc,%esp
801088da:	ff 75 e8             	pushl  -0x18(%ebp)
801088dd:	e8 68 f3 ff ff       	call   80107c4a <p2v>
801088e2:	83 c4 10             	add    $0x10,%esp
801088e5:	83 ec 04             	sub    $0x4,%esp
801088e8:	68 00 10 00 00       	push   $0x1000
801088ed:	50                   	push   %eax
801088ee:	ff 75 e0             	pushl  -0x20(%ebp)
801088f1:	e8 f5 cc ff ff       	call   801055eb <memmove>
801088f6:	83 c4 10             	add    $0x10,%esp
    if(mappages(d, (void*)i, PGSIZE, v2p(mem), flags) < 0)
801088f9:	8b 5d e4             	mov    -0x1c(%ebp),%ebx
801088fc:	83 ec 0c             	sub    $0xc,%esp
801088ff:	ff 75 e0             	pushl  -0x20(%ebp)
80108902:	e8 36 f3 ff ff       	call   80107c3d <v2p>
80108907:	83 c4 10             	add    $0x10,%esp
8010890a:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010890d:	83 ec 0c             	sub    $0xc,%esp
80108910:	53                   	push   %ebx
80108911:	50                   	push   %eax
80108912:	68 00 10 00 00       	push   $0x1000
80108917:	52                   	push   %edx
80108918:	ff 75 f0             	pushl  -0x10(%ebp)
8010891b:	e8 54 f8 ff ff       	call   80108174 <mappages>
80108920:	83 c4 20             	add    $0x20,%esp
80108923:	85 c0                	test   %eax,%eax
80108925:	78 1b                	js     80108942 <copyuvm+0x105>
  for(i = 0; i < sz; i += PGSIZE){
80108927:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
8010892e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108931:	3b 45 0c             	cmp    0xc(%ebp),%eax
80108934:	0f 82 32 ff ff ff    	jb     8010886c <copyuvm+0x2f>
      goto bad;
  }
  return d;
8010893a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010893d:	eb 17                	jmp    80108956 <copyuvm+0x119>
      goto bad;
8010893f:	90                   	nop
80108940:	eb 01                	jmp    80108943 <copyuvm+0x106>
      goto bad;
80108942:	90                   	nop

bad:
  freevm(d);
80108943:	83 ec 0c             	sub    $0xc,%esp
80108946:	ff 75 f0             	pushl  -0x10(%ebp)
80108949:	e8 06 fe ff ff       	call   80108754 <freevm>
8010894e:	83 c4 10             	add    $0x10,%esp
  return 0;
80108951:	b8 00 00 00 00       	mov    $0x0,%eax
}
80108956:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80108959:	c9                   	leave  
8010895a:	c3                   	ret    

8010895b <uva2ka>:

//PAGEBREAK!
// Map user virtual address to kernel address.
char*
uva2ka(pde_t *pgdir, char *uva)
{
8010895b:	f3 0f 1e fb          	endbr32 
8010895f:	55                   	push   %ebp
80108960:	89 e5                	mov    %esp,%ebp
80108962:	83 ec 18             	sub    $0x18,%esp
  pte_t *pte;

  pte = walkpgdir(pgdir, uva, 0);
80108965:	83 ec 04             	sub    $0x4,%esp
80108968:	6a 00                	push   $0x0
8010896a:	ff 75 0c             	pushl  0xc(%ebp)
8010896d:	ff 75 08             	pushl  0x8(%ebp)
80108970:	e8 5b f7 ff ff       	call   801080d0 <walkpgdir>
80108975:	83 c4 10             	add    $0x10,%esp
80108978:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if((*pte & PTE_P) == 0)
8010897b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010897e:	8b 00                	mov    (%eax),%eax
80108980:	83 e0 01             	and    $0x1,%eax
80108983:	85 c0                	test   %eax,%eax
80108985:	75 07                	jne    8010898e <uva2ka+0x33>
    return 0;
80108987:	b8 00 00 00 00       	mov    $0x0,%eax
8010898c:	eb 2a                	jmp    801089b8 <uva2ka+0x5d>
  if((*pte & PTE_U) == 0)
8010898e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108991:	8b 00                	mov    (%eax),%eax
80108993:	83 e0 04             	and    $0x4,%eax
80108996:	85 c0                	test   %eax,%eax
80108998:	75 07                	jne    801089a1 <uva2ka+0x46>
    return 0;
8010899a:	b8 00 00 00 00       	mov    $0x0,%eax
8010899f:	eb 17                	jmp    801089b8 <uva2ka+0x5d>
  return (char*)p2v(PTE_ADDR(*pte));
801089a1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801089a4:	8b 00                	mov    (%eax),%eax
801089a6:	25 00 f0 ff ff       	and    $0xfffff000,%eax
801089ab:	83 ec 0c             	sub    $0xc,%esp
801089ae:	50                   	push   %eax
801089af:	e8 96 f2 ff ff       	call   80107c4a <p2v>
801089b4:	83 c4 10             	add    $0x10,%esp
801089b7:	90                   	nop
}
801089b8:	c9                   	leave  
801089b9:	c3                   	ret    

801089ba <copyout>:
// Copy len bytes from p to user address va in page table pgdir.
// Most useful when pgdir is not the current page table.
// uva2ka ensures this only works for PTE_U pages.
int
copyout(pde_t *pgdir, uint va, void *p, uint len)
{
801089ba:	f3 0f 1e fb          	endbr32 
801089be:	55                   	push   %ebp
801089bf:	89 e5                	mov    %esp,%ebp
801089c1:	83 ec 18             	sub    $0x18,%esp
  char *buf, *pa0;
  uint n, va0;

  buf = (char*)p;
801089c4:	8b 45 10             	mov    0x10(%ebp),%eax
801089c7:	89 45 f4             	mov    %eax,-0xc(%ebp)
  while(len > 0){
801089ca:	eb 7f                	jmp    80108a4b <copyout+0x91>
    va0 = (uint)PGROUNDDOWN(va);
801089cc:	8b 45 0c             	mov    0xc(%ebp),%eax
801089cf:	25 00 f0 ff ff       	and    $0xfffff000,%eax
801089d4:	89 45 ec             	mov    %eax,-0x14(%ebp)
    pa0 = uva2ka(pgdir, (char*)va0);
801089d7:	8b 45 ec             	mov    -0x14(%ebp),%eax
801089da:	83 ec 08             	sub    $0x8,%esp
801089dd:	50                   	push   %eax
801089de:	ff 75 08             	pushl  0x8(%ebp)
801089e1:	e8 75 ff ff ff       	call   8010895b <uva2ka>
801089e6:	83 c4 10             	add    $0x10,%esp
801089e9:	89 45 e8             	mov    %eax,-0x18(%ebp)
    if(pa0 == 0)
801089ec:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
801089f0:	75 07                	jne    801089f9 <copyout+0x3f>
      return -1;
801089f2:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801089f7:	eb 61                	jmp    80108a5a <copyout+0xa0>
    n = PGSIZE - (va - va0);
801089f9:	8b 45 ec             	mov    -0x14(%ebp),%eax
801089fc:	2b 45 0c             	sub    0xc(%ebp),%eax
801089ff:	05 00 10 00 00       	add    $0x1000,%eax
80108a04:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(n > len)
80108a07:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108a0a:	3b 45 14             	cmp    0x14(%ebp),%eax
80108a0d:	76 06                	jbe    80108a15 <copyout+0x5b>
      n = len;
80108a0f:	8b 45 14             	mov    0x14(%ebp),%eax
80108a12:	89 45 f0             	mov    %eax,-0x10(%ebp)
    memmove(pa0 + (va - va0), buf, n);
80108a15:	8b 45 0c             	mov    0xc(%ebp),%eax
80108a18:	2b 45 ec             	sub    -0x14(%ebp),%eax
80108a1b:	89 c2                	mov    %eax,%edx
80108a1d:	8b 45 e8             	mov    -0x18(%ebp),%eax
80108a20:	01 d0                	add    %edx,%eax
80108a22:	83 ec 04             	sub    $0x4,%esp
80108a25:	ff 75 f0             	pushl  -0x10(%ebp)
80108a28:	ff 75 f4             	pushl  -0xc(%ebp)
80108a2b:	50                   	push   %eax
80108a2c:	e8 ba cb ff ff       	call   801055eb <memmove>
80108a31:	83 c4 10             	add    $0x10,%esp
    len -= n;
80108a34:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108a37:	29 45 14             	sub    %eax,0x14(%ebp)
    buf += n;
80108a3a:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108a3d:	01 45 f4             	add    %eax,-0xc(%ebp)
    va = va0 + PGSIZE;
80108a40:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108a43:	05 00 10 00 00       	add    $0x1000,%eax
80108a48:	89 45 0c             	mov    %eax,0xc(%ebp)
  while(len > 0){
80108a4b:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
80108a4f:	0f 85 77 ff ff ff    	jne    801089cc <copyout+0x12>
  }
  return 0;
80108a55:	b8 00 00 00 00       	mov    $0x0,%eax
}
80108a5a:	c9                   	leave  
80108a5b:	c3                   	ret    
