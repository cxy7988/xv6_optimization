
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
80100015:	b8 00 a0 10 00       	mov    $0x10a000,%eax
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
80100028:	bc 50 c6 10 80       	mov    $0x8010c650,%esp

  # Jump to main(), and switch to executing at
  # high addresses. The indirect call is needed because
  # the assembler produces a PC-relative instruction
  # for a direct jump.
  mov $main, %eax
8010002d:	b8 f4 39 10 80       	mov    $0x801039f4,%eax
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
80100041:	68 8c 88 10 80       	push   $0x8010888c
80100046:	68 60 c6 10 80       	push   $0x8010c660
8010004b:	e8 d7 51 00 00       	call   80105227 <initlock>
80100050:	83 c4 10             	add    $0x10,%esp

//PAGEBREAK!
  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
80100053:	c7 05 70 05 11 80 64 	movl   $0x80110564,0x80110570
8010005a:	05 11 80 
  bcache.head.next = &bcache.head;
8010005d:	c7 05 74 05 11 80 64 	movl   $0x80110564,0x80110574
80100064:	05 11 80 
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
80100067:	c7 45 f4 94 c6 10 80 	movl   $0x8010c694,-0xc(%ebp)
8010006e:	eb 3a                	jmp    801000aa <binit+0x76>
    b->next = bcache.head.next;
80100070:	8b 15 74 05 11 80    	mov    0x80110574,%edx
80100076:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100079:	89 50 10             	mov    %edx,0x10(%eax)
    b->prev = &bcache.head;
8010007c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010007f:	c7 40 0c 64 05 11 80 	movl   $0x80110564,0xc(%eax)
    b->dev = -1;
80100086:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100089:	c7 40 04 ff ff ff ff 	movl   $0xffffffff,0x4(%eax)
    bcache.head.next->prev = b;
80100090:	a1 74 05 11 80       	mov    0x80110574,%eax
80100095:	8b 55 f4             	mov    -0xc(%ebp),%edx
80100098:	89 50 0c             	mov    %edx,0xc(%eax)
    bcache.head.next = b;
8010009b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010009e:	a3 74 05 11 80       	mov    %eax,0x80110574
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
801000a3:	81 45 f4 18 02 00 00 	addl   $0x218,-0xc(%ebp)
801000aa:	b8 64 05 11 80       	mov    $0x80110564,%eax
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
801000c5:	68 60 c6 10 80       	push   $0x8010c660
801000ca:	e8 7e 51 00 00       	call   8010524d <acquire>
801000cf:	83 c4 10             	add    $0x10,%esp

 loop:
  // Is the block already cached?
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
801000d2:	a1 74 05 11 80       	mov    0x80110574,%eax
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
80100110:	68 60 c6 10 80       	push   $0x8010c660
80100115:	e8 9e 51 00 00       	call   801052b8 <release>
8010011a:	83 c4 10             	add    $0x10,%esp
        return b;
8010011d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80100120:	e9 98 00 00 00       	jmp    801001bd <bget+0x105>
      }
      sleep(b, &bcache.lock);
80100125:	83 ec 08             	sub    $0x8,%esp
80100128:	68 60 c6 10 80       	push   $0x8010c660
8010012d:	ff 75 f4             	pushl  -0xc(%ebp)
80100130:	e8 05 4e 00 00       	call   80104f3a <sleep>
80100135:	83 c4 10             	add    $0x10,%esp
      goto loop;
80100138:	eb 98                	jmp    801000d2 <bget+0x1a>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
8010013a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010013d:	8b 40 10             	mov    0x10(%eax),%eax
80100140:	89 45 f4             	mov    %eax,-0xc(%ebp)
80100143:	81 7d f4 64 05 11 80 	cmpl   $0x80110564,-0xc(%ebp)
8010014a:	75 90                	jne    801000dc <bget+0x24>
  }

  // Not cached; recycle some non-busy and clean buffer.
  // "clean" because B_DIRTY and !B_BUSY means log.c
  // hasn't yet committed the changes to the buffer.
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
8010014c:	a1 70 05 11 80       	mov    0x80110570,%eax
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
8010018c:	68 60 c6 10 80       	push   $0x8010c660
80100191:	e8 22 51 00 00       	call   801052b8 <release>
80100196:	83 c4 10             	add    $0x10,%esp
      return b;
80100199:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010019c:	eb 1f                	jmp    801001bd <bget+0x105>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
8010019e:	8b 45 f4             	mov    -0xc(%ebp),%eax
801001a1:	8b 40 0c             	mov    0xc(%eax),%eax
801001a4:	89 45 f4             	mov    %eax,-0xc(%ebp)
801001a7:	81 7d f4 64 05 11 80 	cmpl   $0x80110564,-0xc(%ebp)
801001ae:	75 a6                	jne    80100156 <bget+0x9e>
    }
  }
  panic("bget: no buffers");
801001b0:	83 ec 0c             	sub    $0xc,%esp
801001b3:	68 93 88 10 80       	push   $0x80108893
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
80100215:	68 a4 88 10 80       	push   $0x801088a4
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
80100258:	68 ab 88 10 80       	push   $0x801088ab
8010025d:	e8 35 03 00 00       	call   80100597 <panic>

  acquire(&bcache.lock);
80100262:	83 ec 0c             	sub    $0xc,%esp
80100265:	68 60 c6 10 80       	push   $0x8010c660
8010026a:	e8 de 4f 00 00       	call   8010524d <acquire>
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
80100290:	8b 15 74 05 11 80    	mov    0x80110574,%edx
80100296:	8b 45 08             	mov    0x8(%ebp),%eax
80100299:	89 50 10             	mov    %edx,0x10(%eax)
  b->prev = &bcache.head;
8010029c:	8b 45 08             	mov    0x8(%ebp),%eax
8010029f:	c7 40 0c 64 05 11 80 	movl   $0x80110564,0xc(%eax)
  bcache.head.next->prev = b;
801002a6:	a1 74 05 11 80       	mov    0x80110574,%eax
801002ab:	8b 55 08             	mov    0x8(%ebp),%edx
801002ae:	89 50 0c             	mov    %edx,0xc(%eax)
  bcache.head.next = b;
801002b1:	8b 45 08             	mov    0x8(%ebp),%eax
801002b4:	a3 74 05 11 80       	mov    %eax,0x80110574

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
801002ce:	e8 5b 4d 00 00       	call   8010502e <wakeup>
801002d3:	83 c4 10             	add    $0x10,%esp

  release(&bcache.lock);
801002d6:	83 ec 0c             	sub    $0xc,%esp
801002d9:	68 60 c6 10 80       	push   $0x8010c660
801002de:	e8 d5 4f 00 00       	call   801052b8 <release>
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
8010037f:	0f b6 91 04 90 10 80 	movzbl -0x7fef6ffc(%ecx),%edx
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
801003e8:	a1 f4 b5 10 80       	mov    0x8010b5f4,%eax
801003ed:	89 45 e8             	mov    %eax,-0x18(%ebp)
  if(locking)
801003f0:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
801003f4:	74 10                	je     80100406 <cprintf+0x28>
    acquire(&cons.lock);
801003f6:	83 ec 0c             	sub    $0xc,%esp
801003f9:	68 c0 b5 10 80       	push   $0x8010b5c0
801003fe:	e8 4a 4e 00 00       	call   8010524d <acquire>
80100403:	83 c4 10             	add    $0x10,%esp

  if (fmt == 0)
80100406:	8b 45 08             	mov    0x8(%ebp),%eax
80100409:	85 c0                	test   %eax,%eax
8010040b:	75 0d                	jne    8010041a <cprintf+0x3c>
    panic("null fmt");
8010040d:	83 ec 0c             	sub    $0xc,%esp
80100410:	68 b2 88 10 80       	push   $0x801088b2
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
801004fe:	c7 45 ec bb 88 10 80 	movl   $0x801088bb,-0x14(%ebp)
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
80100587:	68 c0 b5 10 80       	push   $0x8010b5c0
8010058c:	e8 27 4d 00 00       	call   801052b8 <release>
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
801005a6:	c7 05 f4 b5 10 80 00 	movl   $0x0,0x8010b5f4
801005ad:	00 00 00 
  cprintf("cpu%d: panic: ", cpu->id);
801005b0:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
801005b6:	0f b6 00             	movzbl (%eax),%eax
801005b9:	0f b6 c0             	movzbl %al,%eax
801005bc:	83 ec 08             	sub    $0x8,%esp
801005bf:	50                   	push   %eax
801005c0:	68 c2 88 10 80       	push   $0x801088c2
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
801005df:	68 d1 88 10 80       	push   $0x801088d1
801005e4:	e8 f5 fd ff ff       	call   801003de <cprintf>
801005e9:	83 c4 10             	add    $0x10,%esp
  getcallerpcs(&s, pcs);
801005ec:	83 ec 08             	sub    $0x8,%esp
801005ef:	8d 45 cc             	lea    -0x34(%ebp),%eax
801005f2:	50                   	push   %eax
801005f3:	8d 45 08             	lea    0x8(%ebp),%eax
801005f6:	50                   	push   %eax
801005f7:	e8 12 4d 00 00       	call   8010530e <getcallerpcs>
801005fc:	83 c4 10             	add    $0x10,%esp
  for(i=0; i<10; i++)
801005ff:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80100606:	eb 1c                	jmp    80100624 <panic+0x8d>
    cprintf(" %p", pcs[i]);
80100608:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010060b:	8b 44 85 cc          	mov    -0x34(%ebp,%eax,4),%eax
8010060f:	83 ec 08             	sub    $0x8,%esp
80100612:	50                   	push   %eax
80100613:	68 d3 88 10 80       	push   $0x801088d3
80100618:	e8 c1 fd ff ff       	call   801003de <cprintf>
8010061d:	83 c4 10             	add    $0x10,%esp
  for(i=0; i<10; i++)
80100620:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80100624:	83 7d f4 09          	cmpl   $0x9,-0xc(%ebp)
80100628:	7e de                	jle    80100608 <panic+0x71>
  panicked = 1; // freeze other CPU
8010062a:	c7 05 a0 b5 10 80 01 	movl   $0x1,0x8010b5a0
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
801006de:	8b 0d 00 90 10 80    	mov    0x80109000,%ecx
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
80100708:	68 d7 88 10 80       	push   $0x801088d7
8010070d:	e8 85 fe ff ff       	call   80100597 <panic>
  
  if((pos/80) >= 24){  // Scroll up.
80100712:	81 7d f4 7f 07 00 00 	cmpl   $0x77f,-0xc(%ebp)
80100719:	7e 4c                	jle    80100767 <cgaputc+0x131>
    memmove(crt, crt+80, sizeof(crt[0])*23*80);
8010071b:	a1 00 90 10 80       	mov    0x80109000,%eax
80100720:	8d 90 a0 00 00 00    	lea    0xa0(%eax),%edx
80100726:	a1 00 90 10 80       	mov    0x80109000,%eax
8010072b:	83 ec 04             	sub    $0x4,%esp
8010072e:	68 60 0e 00 00       	push   $0xe60
80100733:	52                   	push   %edx
80100734:	50                   	push   %eax
80100735:	e8 56 4e 00 00       	call   80105590 <memmove>
8010073a:	83 c4 10             	add    $0x10,%esp
    pos -= 80;
8010073d:	83 6d f4 50          	subl   $0x50,-0xc(%ebp)
    memset(crt+pos, 0, sizeof(crt[0])*(24*80 - pos));
80100741:	b8 80 07 00 00       	mov    $0x780,%eax
80100746:	2b 45 f4             	sub    -0xc(%ebp),%eax
80100749:	8d 14 00             	lea    (%eax,%eax,1),%edx
8010074c:	a1 00 90 10 80       	mov    0x80109000,%eax
80100751:	8b 4d f4             	mov    -0xc(%ebp),%ecx
80100754:	01 c9                	add    %ecx,%ecx
80100756:	01 c8                	add    %ecx,%eax
80100758:	83 ec 04             	sub    $0x4,%esp
8010075b:	52                   	push   %edx
8010075c:	6a 00                	push   $0x0
8010075e:	50                   	push   %eax
8010075f:	e8 65 4d 00 00       	call   801054c9 <memset>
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
801007bc:	a1 00 90 10 80       	mov    0x80109000,%eax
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
801007dd:	a1 a0 b5 10 80       	mov    0x8010b5a0,%eax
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
801007fb:	e8 cb 66 00 00       	call   80106ecb <uartputc>
80100800:	83 c4 10             	add    $0x10,%esp
80100803:	83 ec 0c             	sub    $0xc,%esp
80100806:	6a 20                	push   $0x20
80100808:	e8 be 66 00 00       	call   80106ecb <uartputc>
8010080d:	83 c4 10             	add    $0x10,%esp
80100810:	83 ec 0c             	sub    $0xc,%esp
80100813:	6a 08                	push   $0x8
80100815:	e8 b1 66 00 00       	call   80106ecb <uartputc>
8010081a:	83 c4 10             	add    $0x10,%esp
8010081d:	eb 0e                	jmp    8010082d <consputc+0x5a>
  } else
    uartputc(c);
8010081f:	83 ec 0c             	sub    $0xc,%esp
80100822:	ff 75 08             	pushl  0x8(%ebp)
80100825:	e8 a1 66 00 00       	call   80106ecb <uartputc>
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
80100852:	68 c0 b5 10 80       	push   $0x8010b5c0
80100857:	e8 f1 49 00 00       	call   8010524d <acquire>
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
801008a4:	a1 08 08 11 80       	mov    0x80110808,%eax
801008a9:	83 e8 01             	sub    $0x1,%eax
801008ac:	a3 08 08 11 80       	mov    %eax,0x80110808
        consputc(BACKSPACE);
801008b1:	83 ec 0c             	sub    $0xc,%esp
801008b4:	68 00 01 00 00       	push   $0x100
801008b9:	e8 15 ff ff ff       	call   801007d3 <consputc>
801008be:	83 c4 10             	add    $0x10,%esp
      while(input.e != input.w &&
801008c1:	8b 15 08 08 11 80    	mov    0x80110808,%edx
801008c7:	a1 04 08 11 80       	mov    0x80110804,%eax
801008cc:	39 c2                	cmp    %eax,%edx
801008ce:	0f 84 e2 00 00 00    	je     801009b6 <consoleintr+0x178>
            input.buf[(input.e-1) % INPUT_BUF] != '\n'){
801008d4:	a1 08 08 11 80       	mov    0x80110808,%eax
801008d9:	83 e8 01             	sub    $0x1,%eax
801008dc:	83 e0 7f             	and    $0x7f,%eax
801008df:	0f b6 80 80 07 11 80 	movzbl -0x7feef880(%eax),%eax
      while(input.e != input.w &&
801008e6:	3c 0a                	cmp    $0xa,%al
801008e8:	75 ba                	jne    801008a4 <consoleintr+0x66>
      }
      break;
801008ea:	e9 c7 00 00 00       	jmp    801009b6 <consoleintr+0x178>
    case C('H'): case '\x7f':  // Backspace
      if(input.e != input.w){
801008ef:	8b 15 08 08 11 80    	mov    0x80110808,%edx
801008f5:	a1 04 08 11 80       	mov    0x80110804,%eax
801008fa:	39 c2                	cmp    %eax,%edx
801008fc:	0f 84 b4 00 00 00    	je     801009b6 <consoleintr+0x178>
        input.e--;
80100902:	a1 08 08 11 80       	mov    0x80110808,%eax
80100907:	83 e8 01             	sub    $0x1,%eax
8010090a:	a3 08 08 11 80       	mov    %eax,0x80110808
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
8010092e:	8b 15 08 08 11 80    	mov    0x80110808,%edx
80100934:	a1 00 08 11 80       	mov    0x80110800,%eax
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
80100955:	a1 08 08 11 80       	mov    0x80110808,%eax
8010095a:	8d 50 01             	lea    0x1(%eax),%edx
8010095d:	89 15 08 08 11 80    	mov    %edx,0x80110808
80100963:	83 e0 7f             	and    $0x7f,%eax
80100966:	8b 55 f0             	mov    -0x10(%ebp),%edx
80100969:	88 90 80 07 11 80    	mov    %dl,-0x7feef880(%eax)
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
80100989:	a1 08 08 11 80       	mov    0x80110808,%eax
8010098e:	8b 15 00 08 11 80    	mov    0x80110800,%edx
80100994:	83 ea 80             	sub    $0xffffff80,%edx
80100997:	39 d0                	cmp    %edx,%eax
80100999:	75 1a                	jne    801009b5 <consoleintr+0x177>
          input.w = input.e;
8010099b:	a1 08 08 11 80       	mov    0x80110808,%eax
801009a0:	a3 04 08 11 80       	mov    %eax,0x80110804
          wakeup(&input.r);
801009a5:	83 ec 0c             	sub    $0xc,%esp
801009a8:	68 00 08 11 80       	push   $0x80110800
801009ad:	e8 7c 46 00 00       	call   8010502e <wakeup>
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
801009cb:	68 c0 b5 10 80       	push   $0x8010b5c0
801009d0:	e8 e3 48 00 00       	call   801052b8 <release>
801009d5:	83 c4 10             	add    $0x10,%esp
  if(doprocdump) {
801009d8:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801009dc:	74 05                	je     801009e3 <consoleintr+0x1a5>
    procdump();  // now call procdump() wo. cons.lock held
801009de:	e8 0e 47 00 00       	call   801050f1 <procdump>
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
80100a07:	68 c0 b5 10 80       	push   $0x8010b5c0
80100a0c:	e8 3c 48 00 00       	call   8010524d <acquire>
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
80100a29:	68 c0 b5 10 80       	push   $0x8010b5c0
80100a2e:	e8 85 48 00 00       	call   801052b8 <release>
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
80100a51:	68 c0 b5 10 80       	push   $0x8010b5c0
80100a56:	68 00 08 11 80       	push   $0x80110800
80100a5b:	e8 da 44 00 00       	call   80104f3a <sleep>
80100a60:	83 c4 10             	add    $0x10,%esp
    while(input.r == input.w){
80100a63:	8b 15 00 08 11 80    	mov    0x80110800,%edx
80100a69:	a1 04 08 11 80       	mov    0x80110804,%eax
80100a6e:	39 c2                	cmp    %eax,%edx
80100a70:	74 a7                	je     80100a19 <consoleread+0x33>
    }
    c = input.buf[input.r++ % INPUT_BUF];
80100a72:	a1 00 08 11 80       	mov    0x80110800,%eax
80100a77:	8d 50 01             	lea    0x1(%eax),%edx
80100a7a:	89 15 00 08 11 80    	mov    %edx,0x80110800
80100a80:	83 e0 7f             	and    $0x7f,%eax
80100a83:	0f b6 80 80 07 11 80 	movzbl -0x7feef880(%eax),%eax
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
80100a9e:	a1 00 08 11 80       	mov    0x80110800,%eax
80100aa3:	83 e8 01             	sub    $0x1,%eax
80100aa6:	a3 00 08 11 80       	mov    %eax,0x80110800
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
80100ad4:	68 c0 b5 10 80       	push   $0x8010b5c0
80100ad9:	e8 da 47 00 00       	call   801052b8 <release>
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
80100b16:	68 c0 b5 10 80       	push   $0x8010b5c0
80100b1b:	e8 2d 47 00 00       	call   8010524d <acquire>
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
80100b58:	68 c0 b5 10 80       	push   $0x8010b5c0
80100b5d:	e8 56 47 00 00       	call   801052b8 <release>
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
80100b85:	68 ea 88 10 80       	push   $0x801088ea
80100b8a:	68 c0 b5 10 80       	push   $0x8010b5c0
80100b8f:	e8 93 46 00 00       	call   80105227 <initlock>
80100b94:	83 c4 10             	add    $0x10,%esp

  devsw[CONSOLE].write = consolewrite;
80100b97:	c7 05 cc 11 11 80 fb 	movl   $0x80100afb,0x801111cc
80100b9e:	0a 10 80 
  devsw[CONSOLE].read = consoleread;
80100ba1:	c7 05 c8 11 11 80 e6 	movl   $0x801009e6,0x801111c8
80100ba8:	09 10 80 
  cons.locking = 1;
80100bab:	c7 05 f4 b5 10 80 01 	movl   $0x1,0x8010b5f4
80100bb2:	00 00 00 

  picenable(IRQ_KBD);
80100bb5:	83 ec 0c             	sub    $0xc,%esp
80100bb8:	6a 01                	push   $0x1
80100bba:	e8 37 35 00 00       	call   801040f6 <picenable>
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
80100be1:	e8 b7 2a 00 00       	call   8010369d <begin_op>
  if((ip = namei(path)) == 0){
80100be6:	83 ec 0c             	sub    $0xc,%esp
80100be9:	ff 75 08             	pushl  0x8(%ebp)
80100bec:	e8 09 1a 00 00       	call   801025fa <namei>
80100bf1:	83 c4 10             	add    $0x10,%esp
80100bf4:	89 45 d8             	mov    %eax,-0x28(%ebp)
80100bf7:	83 7d d8 00          	cmpl   $0x0,-0x28(%ebp)
80100bfb:	75 0f                	jne    80100c0c <exec+0x38>
    end_op();
80100bfd:	e8 2b 2b 00 00       	call   8010372d <end_op>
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
80100c51:	e8 e2 73 00 00       	call   80108038 <setupkvm>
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
80100cd7:	e8 1c 77 00 00       	call   801083f8 <allocuvm>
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
80100d0a:	e8 0e 76 00 00       	call   8010831d <loaduvm>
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
80100d4b:	e8 dd 29 00 00       	call   8010372d <end_op>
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
80100d79:	e8 7a 76 00 00       	call   801083f8 <allocuvm>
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
80100d9d:	e8 86 78 00 00       	call   80108628 <clearpteu>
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
80100dd6:	e8 57 49 00 00       	call   80105732 <strlen>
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
80100e03:	e8 2a 49 00 00       	call   80105732 <strlen>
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
80100e29:	e8 bc 79 00 00       	call   801087ea <copyout>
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
80100ec5:	e8 20 79 00 00       	call   801087ea <copyout>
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
80100f16:	e8 c9 47 00 00       	call   801056e4 <safestrcpy>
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
80100f6c:	e8 ba 71 00 00       	call   8010812b <switchuvm>
80100f71:	83 c4 10             	add    $0x10,%esp
  freevm(oldpgdir);
80100f74:	83 ec 0c             	sub    $0xc,%esp
80100f77:	ff 75 d0             	pushl  -0x30(%ebp)
80100f7a:	e8 05 76 00 00       	call   80108584 <freevm>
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
80100fb4:	e8 cb 75 00 00       	call   80108584 <freevm>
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
80100fd0:	e8 58 27 00 00       	call   8010372d <end_op>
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
80100fe9:	68 f2 88 10 80       	push   $0x801088f2
80100fee:	68 20 08 11 80       	push   $0x80110820
80100ff3:	e8 2f 42 00 00       	call   80105227 <initlock>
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
8010100b:	68 20 08 11 80       	push   $0x80110820
80101010:	e8 38 42 00 00       	call   8010524d <acquire>
80101015:	83 c4 10             	add    $0x10,%esp
  for(f = ftable.file; f < ftable.file + NFILE; f++){
80101018:	c7 45 f4 54 08 11 80 	movl   $0x80110854,-0xc(%ebp)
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
80101038:	68 20 08 11 80       	push   $0x80110820
8010103d:	e8 76 42 00 00       	call   801052b8 <release>
80101042:	83 c4 10             	add    $0x10,%esp
      return f;
80101045:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101048:	eb 23                	jmp    8010106d <filealloc+0x6f>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
8010104a:	83 45 f4 18          	addl   $0x18,-0xc(%ebp)
8010104e:	b8 b4 11 11 80       	mov    $0x801111b4,%eax
80101053:	39 45 f4             	cmp    %eax,-0xc(%ebp)
80101056:	72 c9                	jb     80101021 <filealloc+0x23>
    }
  }
  release(&ftable.lock);
80101058:	83 ec 0c             	sub    $0xc,%esp
8010105b:	68 20 08 11 80       	push   $0x80110820
80101060:	e8 53 42 00 00       	call   801052b8 <release>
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
8010107c:	68 20 08 11 80       	push   $0x80110820
80101081:	e8 c7 41 00 00       	call   8010524d <acquire>
80101086:	83 c4 10             	add    $0x10,%esp
  if(f->ref < 1)
80101089:	8b 45 08             	mov    0x8(%ebp),%eax
8010108c:	8b 40 04             	mov    0x4(%eax),%eax
8010108f:	85 c0                	test   %eax,%eax
80101091:	7f 0d                	jg     801010a0 <filedup+0x31>
    panic("filedup");
80101093:	83 ec 0c             	sub    $0xc,%esp
80101096:	68 f9 88 10 80       	push   $0x801088f9
8010109b:	e8 f7 f4 ff ff       	call   80100597 <panic>
  f->ref++;
801010a0:	8b 45 08             	mov    0x8(%ebp),%eax
801010a3:	8b 40 04             	mov    0x4(%eax),%eax
801010a6:	8d 50 01             	lea    0x1(%eax),%edx
801010a9:	8b 45 08             	mov    0x8(%ebp),%eax
801010ac:	89 50 04             	mov    %edx,0x4(%eax)
  release(&ftable.lock);
801010af:	83 ec 0c             	sub    $0xc,%esp
801010b2:	68 20 08 11 80       	push   $0x80110820
801010b7:	e8 fc 41 00 00       	call   801052b8 <release>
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
801010d1:	68 20 08 11 80       	push   $0x80110820
801010d6:	e8 72 41 00 00       	call   8010524d <acquire>
801010db:	83 c4 10             	add    $0x10,%esp
  if(f->ref < 1)
801010de:	8b 45 08             	mov    0x8(%ebp),%eax
801010e1:	8b 40 04             	mov    0x4(%eax),%eax
801010e4:	85 c0                	test   %eax,%eax
801010e6:	7f 0d                	jg     801010f5 <fileclose+0x31>
    panic("fileclose");
801010e8:	83 ec 0c             	sub    $0xc,%esp
801010eb:	68 01 89 10 80       	push   $0x80108901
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
80101111:	68 20 08 11 80       	push   $0x80110820
80101116:	e8 9d 41 00 00       	call   801052b8 <release>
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
8010115f:	68 20 08 11 80       	push   $0x80110820
80101164:	e8 4f 41 00 00       	call   801052b8 <release>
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
80101183:	e8 e2 31 00 00       	call   8010436a <pipeclose>
80101188:	83 c4 10             	add    $0x10,%esp
8010118b:	eb 21                	jmp    801011ae <fileclose+0xea>
  else if(ff.type == FD_INODE){
8010118d:	8b 45 e0             	mov    -0x20(%ebp),%eax
80101190:	83 f8 02             	cmp    $0x2,%eax
80101193:	75 19                	jne    801011ae <fileclose+0xea>
    begin_op();
80101195:	e8 03 25 00 00       	call   8010369d <begin_op>
    iput(ff.ip);
8010119a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010119d:	83 ec 0c             	sub    $0xc,%esp
801011a0:	50                   	push   %eax
801011a1:	e8 43 0a 00 00       	call   80101be9 <iput>
801011a6:	83 c4 10             	add    $0x10,%esp
    end_op();
801011a9:	e8 7f 25 00 00       	call   8010372d <end_op>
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
80101244:	e8 d7 32 00 00       	call   80104520 <piperead>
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
801012bb:	68 0b 89 10 80       	push   $0x8010890b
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
80101301:	e8 13 31 00 00       	call   80104419 <pipewrite>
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
80101346:	e8 52 23 00 00       	call   8010369d <begin_op>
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
801013ac:	e8 7c 23 00 00       	call   8010372d <end_op>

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
801013c2:	68 14 89 10 80       	push   $0x80108914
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
801013f8:	68 24 89 10 80       	push   $0x80108924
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
80101434:	e8 57 41 00 00       	call   80105590 <memmove>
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
8010147e:	e8 46 40 00 00       	call   801054c9 <memset>
80101483:	83 c4 10             	add    $0x10,%esp
  log_write(bp);
80101486:	83 ec 0c             	sub    $0xc,%esp
80101489:	ff 75 f4             	pushl  -0xc(%ebp)
8010148c:	e8 55 24 00 00       	call   801038e6 <log_write>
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
801014d5:	a1 38 12 11 80       	mov    0x80111238,%eax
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
80101564:	e8 7d 23 00 00       	call   801038e6 <log_write>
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
801015b3:	a1 20 12 11 80       	mov    0x80111220,%eax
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
801015d5:	8b 15 20 12 11 80    	mov    0x80111220,%edx
801015db:	8b 45 f4             	mov    -0xc(%ebp),%eax
801015de:	39 c2                	cmp    %eax,%edx
801015e0:	0f 87 dc fe ff ff    	ja     801014c2 <balloc+0x1d>
  }
  panic("balloc: out of blocks");
801015e6:	83 ec 0c             	sub    $0xc,%esp
801015e9:	68 30 89 10 80       	push   $0x80108930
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
80101602:	68 20 12 11 80       	push   $0x80111220
80101607:	ff 75 08             	pushl  0x8(%ebp)
8010160a:	e8 f8 fd ff ff       	call   80101407 <readsb>
8010160f:	83 c4 10             	add    $0x10,%esp
  bp = bread(dev, BBLOCK(b, sb));
80101612:	8b 45 0c             	mov    0xc(%ebp),%eax
80101615:	c1 e8 0c             	shr    $0xc,%eax
80101618:	89 c2                	mov    %eax,%edx
8010161a:	a1 38 12 11 80       	mov    0x80111238,%eax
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
80101680:	68 46 89 10 80       	push   $0x80108946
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
801016b8:	e8 29 22 00 00       	call   801038e6 <log_write>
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
801016e1:	68 59 89 10 80       	push   $0x80108959
801016e6:	68 40 12 11 80       	push   $0x80111240
801016eb:	e8 37 3b 00 00       	call   80105227 <initlock>
801016f0:	83 c4 10             	add    $0x10,%esp
  readsb(dev, &sb);
801016f3:	83 ec 08             	sub    $0x8,%esp
801016f6:	68 20 12 11 80       	push   $0x80111220
801016fb:	ff 75 08             	pushl  0x8(%ebp)
801016fe:	e8 04 fd ff ff       	call   80101407 <readsb>
80101703:	83 c4 10             	add    $0x10,%esp
  cprintf("sb: size %d nblocks %d ninodes %d nlog %d logstart %d inodestart %d bmap start %d\n", sb.size,
80101706:	a1 38 12 11 80       	mov    0x80111238,%eax
8010170b:	89 45 e4             	mov    %eax,-0x1c(%ebp)
8010170e:	8b 3d 34 12 11 80    	mov    0x80111234,%edi
80101714:	8b 35 30 12 11 80    	mov    0x80111230,%esi
8010171a:	8b 1d 2c 12 11 80    	mov    0x8011122c,%ebx
80101720:	8b 0d 28 12 11 80    	mov    0x80111228,%ecx
80101726:	8b 15 24 12 11 80    	mov    0x80111224,%edx
8010172c:	a1 20 12 11 80       	mov    0x80111220,%eax
80101731:	ff 75 e4             	pushl  -0x1c(%ebp)
80101734:	57                   	push   %edi
80101735:	56                   	push   %esi
80101736:	53                   	push   %ebx
80101737:	51                   	push   %ecx
80101738:	52                   	push   %edx
80101739:	50                   	push   %eax
8010173a:	68 60 89 10 80       	push   $0x80108960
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
80101775:	a1 34 12 11 80       	mov    0x80111234,%eax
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
801017b7:	e8 0d 3d 00 00       	call   801054c9 <memset>
801017bc:	83 c4 10             	add    $0x10,%esp
      dip->type = type;
801017bf:	8b 45 ec             	mov    -0x14(%ebp),%eax
801017c2:	0f b7 55 e4          	movzwl -0x1c(%ebp),%edx
801017c6:	66 89 10             	mov    %dx,(%eax)
      log_write(bp);   // mark it allocated on the disk
801017c9:	83 ec 0c             	sub    $0xc,%esp
801017cc:	ff 75 f0             	pushl  -0x10(%ebp)
801017cf:	e8 12 21 00 00       	call   801038e6 <log_write>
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
8010180b:	8b 15 28 12 11 80    	mov    0x80111228,%edx
80101811:	8b 45 f4             	mov    -0xc(%ebp),%eax
80101814:	39 c2                	cmp    %eax,%edx
80101816:	0f 87 51 ff ff ff    	ja     8010176d <ialloc+0x1d>
  }
  panic("ialloc: no inodes");
8010181c:	83 ec 0c             	sub    $0xc,%esp
8010181f:	68 b3 89 10 80       	push   $0x801089b3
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
80101840:	a1 34 12 11 80       	mov    0x80111234,%eax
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
801018c9:	e8 c2 3c 00 00       	call   80105590 <memmove>
801018ce:	83 c4 10             	add    $0x10,%esp
  log_write(bp);
801018d1:	83 ec 0c             	sub    $0xc,%esp
801018d4:	ff 75 f4             	pushl  -0xc(%ebp)
801018d7:	e8 0a 20 00 00       	call   801038e6 <log_write>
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
801018fd:	68 40 12 11 80       	push   $0x80111240
80101902:	e8 46 39 00 00       	call   8010524d <acquire>
80101907:	83 c4 10             	add    $0x10,%esp

  // Is the inode already cached?
  empty = 0;
8010190a:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
  for(ip = &icache.inode[0]; ip < &icache.inode[NINODE]; ip++){
80101911:	c7 45 f4 74 12 11 80 	movl   $0x80111274,-0xc(%ebp)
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
8010194b:	68 40 12 11 80       	push   $0x80111240
80101950:	e8 63 39 00 00       	call   801052b8 <release>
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
80101977:	81 7d f4 14 22 11 80 	cmpl   $0x80112214,-0xc(%ebp)
8010197e:	72 9a                	jb     8010191a <iget+0x2a>
  }

  // Recycle an inode cache entry.
  if(empty == 0)
80101980:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80101984:	75 0d                	jne    80101993 <iget+0xa3>
    panic("iget: no inodes");
80101986:	83 ec 0c             	sub    $0xc,%esp
80101989:	68 c5 89 10 80       	push   $0x801089c5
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
801019c1:	68 40 12 11 80       	push   $0x80111240
801019c6:	e8 ed 38 00 00       	call   801052b8 <release>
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
801019e0:	68 40 12 11 80       	push   $0x80111240
801019e5:	e8 63 38 00 00       	call   8010524d <acquire>
801019ea:	83 c4 10             	add    $0x10,%esp
  ip->ref++;
801019ed:	8b 45 08             	mov    0x8(%ebp),%eax
801019f0:	8b 40 08             	mov    0x8(%eax),%eax
801019f3:	8d 50 01             	lea    0x1(%eax),%edx
801019f6:	8b 45 08             	mov    0x8(%ebp),%eax
801019f9:	89 50 08             	mov    %edx,0x8(%eax)
  release(&icache.lock);
801019fc:	83 ec 0c             	sub    $0xc,%esp
801019ff:	68 40 12 11 80       	push   $0x80111240
80101a04:	e8 af 38 00 00       	call   801052b8 <release>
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
80101a2e:	68 d5 89 10 80       	push   $0x801089d5
80101a33:	e8 5f eb ff ff       	call   80100597 <panic>

  acquire(&icache.lock);
80101a38:	83 ec 0c             	sub    $0xc,%esp
80101a3b:	68 40 12 11 80       	push   $0x80111240
80101a40:	e8 08 38 00 00       	call   8010524d <acquire>
80101a45:	83 c4 10             	add    $0x10,%esp
  while(ip->flags & I_BUSY)
80101a48:	eb 13                	jmp    80101a5d <ilock+0x4c>
    sleep(ip, &icache.lock);
80101a4a:	83 ec 08             	sub    $0x8,%esp
80101a4d:	68 40 12 11 80       	push   $0x80111240
80101a52:	ff 75 08             	pushl  0x8(%ebp)
80101a55:	e8 e0 34 00 00       	call   80104f3a <sleep>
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
80101a7e:	68 40 12 11 80       	push   $0x80111240
80101a83:	e8 30 38 00 00       	call   801052b8 <release>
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
80101aa7:	a1 34 12 11 80       	mov    0x80111234,%eax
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
80101b30:	e8 5b 3a 00 00       	call   80105590 <memmove>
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
80101b66:	68 db 89 10 80       	push   $0x801089db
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
80101b9d:	68 ea 89 10 80       	push   $0x801089ea
80101ba2:	e8 f0 e9 ff ff       	call   80100597 <panic>

  acquire(&icache.lock);
80101ba7:	83 ec 0c             	sub    $0xc,%esp
80101baa:	68 40 12 11 80       	push   $0x80111240
80101baf:	e8 99 36 00 00       	call   8010524d <acquire>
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
80101bce:	e8 5b 34 00 00       	call   8010502e <wakeup>
80101bd3:	83 c4 10             	add    $0x10,%esp
  release(&icache.lock);
80101bd6:	83 ec 0c             	sub    $0xc,%esp
80101bd9:	68 40 12 11 80       	push   $0x80111240
80101bde:	e8 d5 36 00 00       	call   801052b8 <release>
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
80101bf6:	68 40 12 11 80       	push   $0x80111240
80101bfb:	e8 4d 36 00 00       	call   8010524d <acquire>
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
80101c43:	68 f2 89 10 80       	push   $0x801089f2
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
80101c61:	68 40 12 11 80       	push   $0x80111240
80101c66:	e8 4d 36 00 00       	call   801052b8 <release>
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
80101c96:	68 40 12 11 80       	push   $0x80111240
80101c9b:	e8 ad 35 00 00       	call   8010524d <acquire>
80101ca0:	83 c4 10             	add    $0x10,%esp
    ip->flags = 0;
80101ca3:	8b 45 08             	mov    0x8(%ebp),%eax
80101ca6:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
    wakeup(ip);
80101cad:	83 ec 0c             	sub    $0xc,%esp
80101cb0:	ff 75 08             	pushl  0x8(%ebp)
80101cb3:	e8 76 33 00 00       	call   8010502e <wakeup>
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
80101ccd:	68 40 12 11 80       	push   $0x80111240
80101cd2:	e8 e1 35 00 00       	call   801052b8 <release>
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
80101dfa:	e8 e7 1a 00 00       	call   801038e6 <log_write>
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
80101e18:	68 fc 89 10 80       	push   $0x801089fc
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
80101fce:	8b 04 c5 c0 11 11 80 	mov    -0x7feeee40(,%eax,8),%eax
80101fd5:	85 c0                	test   %eax,%eax
80101fd7:	75 0a                	jne    80101fe3 <readi+0x4d>
      return -1;
80101fd9:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80101fde:	e9 0a 01 00 00       	jmp    801020ed <readi+0x157>
    return devsw[ip->major].read(ip, dst, n);
80101fe3:	8b 45 08             	mov    0x8(%ebp),%eax
80101fe6:	0f b7 40 12          	movzwl 0x12(%eax),%eax
80101fea:	98                   	cwtl   
80101feb:	8b 04 c5 c0 11 11 80 	mov    -0x7feeee40(,%eax,8),%eax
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
801020b6:	e8 d5 34 00 00       	call   80105590 <memmove>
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
80102127:	8b 04 c5 c4 11 11 80 	mov    -0x7feeee3c(,%eax,8),%eax
8010212e:	85 c0                	test   %eax,%eax
80102130:	75 0a                	jne    8010213c <writei+0x4d>
      return -1;
80102132:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80102137:	e9 3b 01 00 00       	jmp    80102277 <writei+0x188>
    return devsw[ip->major].write(ip, src, n);
8010213c:	8b 45 08             	mov    0x8(%ebp),%eax
8010213f:	0f b7 40 12          	movzwl 0x12(%eax),%eax
80102143:	98                   	cwtl   
80102144:	8b 04 c5 c4 11 11 80 	mov    -0x7feeee3c(,%eax,8),%eax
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
8010220a:	e8 81 33 00 00       	call   80105590 <memmove>
8010220f:	83 c4 10             	add    $0x10,%esp
    log_write(bp);
80102212:	83 ec 0c             	sub    $0xc,%esp
80102215:	ff 75 f0             	pushl  -0x10(%ebp)
80102218:	e8 c9 16 00 00       	call   801038e6 <log_write>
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
8010228e:	e8 9b 33 00 00       	call   8010562e <strncmp>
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
801022b2:	68 0f 8a 10 80       	push   $0x80108a0f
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
801022e1:	68 21 8a 10 80       	push   $0x80108a21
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
801023ba:	68 21 8a 10 80       	push   $0x80108a21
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
801023f5:	e8 8e 32 00 00       	call   80105688 <strncpy>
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
80102421:	68 2e 8a 10 80       	push   $0x80108a2e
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
80102497:	e8 f4 30 00 00       	call   80105590 <memmove>
8010249c:	83 c4 10             	add    $0x10,%esp
8010249f:	eb 26                	jmp    801024c7 <skipelem+0x95>
  else {
    memmove(name, s, len);
801024a1:	8b 45 f0             	mov    -0x10(%ebp),%eax
801024a4:	83 ec 04             	sub    $0x4,%esp
801024a7:	50                   	push   %eax
801024a8:	ff 75 f4             	pushl  -0xc(%ebp)
801024ab:	ff 75 0c             	pushl  0xc(%ebp)
801024ae:	e8 dd 30 00 00       	call   80105590 <memmove>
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
80102719:	68 36 8a 10 80       	push   $0x80108a36
8010271e:	68 00 b6 10 80       	push   $0x8010b600
80102723:	e8 ff 2a 00 00       	call   80105227 <initlock>
80102728:	83 c4 10             	add    $0x10,%esp
  picenable(IRQ_IDE);
8010272b:	83 ec 0c             	sub    $0xc,%esp
8010272e:	6a 0e                	push   $0xe
80102730:	e8 c1 19 00 00       	call   801040f6 <picenable>
80102735:	83 c4 10             	add    $0x10,%esp
  ioapicenable(IRQ_IDE, ncpu - 1);
80102738:	a1 40 29 11 80       	mov    0x80112940,%eax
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
8010278d:	c7 05 38 b6 10 80 01 	movl   $0x1,0x8010b638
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
801027d1:	68 3a 8a 10 80       	push   $0x80108a3a
801027d6:	e8 bc dd ff ff       	call   80100597 <panic>
  if(b->blockno >= FSSIZE)
801027db:	8b 45 08             	mov    0x8(%ebp),%eax
801027de:	8b 40 08             	mov    0x8(%eax),%eax
801027e1:	3d e7 03 00 00       	cmp    $0x3e7,%eax
801027e6:	76 0d                	jbe    801027f5 <idestart+0x37>
    panic("incorrect blockno");
801027e8:	83 ec 0c             	sub    $0xc,%esp
801027eb:	68 43 8a 10 80       	push   $0x80108a43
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
80102814:	68 3a 8a 10 80       	push   $0x80108a3a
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
8010292d:	68 00 b6 10 80       	push   $0x8010b600
80102932:	e8 16 29 00 00       	call   8010524d <acquire>
80102937:	83 c4 10             	add    $0x10,%esp
  if((b = idequeue) == 0){
8010293a:	a1 34 b6 10 80       	mov    0x8010b634,%eax
8010293f:	89 45 f4             	mov    %eax,-0xc(%ebp)
80102942:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80102946:	75 15                	jne    8010295d <ideintr+0x3d>
    release(&idelock);
80102948:	83 ec 0c             	sub    $0xc,%esp
8010294b:	68 00 b6 10 80       	push   $0x8010b600
80102950:	e8 63 29 00 00       	call   801052b8 <release>
80102955:	83 c4 10             	add    $0x10,%esp
    // cprintf("spurious IDE interrupt\n");
    return;
80102958:	e9 9a 00 00 00       	jmp    801029f7 <ideintr+0xd7>
  }
  idequeue = b->qnext;
8010295d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102960:	8b 40 14             	mov    0x14(%eax),%eax
80102963:	a3 34 b6 10 80       	mov    %eax,0x8010b634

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
801029c5:	e8 64 26 00 00       	call   8010502e <wakeup>
801029ca:	83 c4 10             	add    $0x10,%esp
  
  // Start disk on next buf in queue.
  if(idequeue != 0)
801029cd:	a1 34 b6 10 80       	mov    0x8010b634,%eax
801029d2:	85 c0                	test   %eax,%eax
801029d4:	74 11                	je     801029e7 <ideintr+0xc7>
    idestart(idequeue);
801029d6:	a1 34 b6 10 80       	mov    0x8010b634,%eax
801029db:	83 ec 0c             	sub    $0xc,%esp
801029de:	50                   	push   %eax
801029df:	e8 da fd ff ff       	call   801027be <idestart>
801029e4:	83 c4 10             	add    $0x10,%esp

  release(&idelock);
801029e7:	83 ec 0c             	sub    $0xc,%esp
801029ea:	68 00 b6 10 80       	push   $0x8010b600
801029ef:	e8 c4 28 00 00       	call   801052b8 <release>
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
80102a12:	68 55 8a 10 80       	push   $0x80108a55
80102a17:	e8 7b db ff ff       	call   80100597 <panic>
  if((b->flags & (B_VALID|B_DIRTY)) == B_VALID)
80102a1c:	8b 45 08             	mov    0x8(%ebp),%eax
80102a1f:	8b 00                	mov    (%eax),%eax
80102a21:	83 e0 06             	and    $0x6,%eax
80102a24:	83 f8 02             	cmp    $0x2,%eax
80102a27:	75 0d                	jne    80102a36 <iderw+0x3d>
    panic("iderw: nothing to do");
80102a29:	83 ec 0c             	sub    $0xc,%esp
80102a2c:	68 69 8a 10 80       	push   $0x80108a69
80102a31:	e8 61 db ff ff       	call   80100597 <panic>
  if(b->dev != 0 && !havedisk1)
80102a36:	8b 45 08             	mov    0x8(%ebp),%eax
80102a39:	8b 40 04             	mov    0x4(%eax),%eax
80102a3c:	85 c0                	test   %eax,%eax
80102a3e:	74 16                	je     80102a56 <iderw+0x5d>
80102a40:	a1 38 b6 10 80       	mov    0x8010b638,%eax
80102a45:	85 c0                	test   %eax,%eax
80102a47:	75 0d                	jne    80102a56 <iderw+0x5d>
    panic("iderw: ide disk 1 not present");
80102a49:	83 ec 0c             	sub    $0xc,%esp
80102a4c:	68 7e 8a 10 80       	push   $0x80108a7e
80102a51:	e8 41 db ff ff       	call   80100597 <panic>

  acquire(&idelock);  //DOC:acquire-lock
80102a56:	83 ec 0c             	sub    $0xc,%esp
80102a59:	68 00 b6 10 80       	push   $0x8010b600
80102a5e:	e8 ea 27 00 00       	call   8010524d <acquire>
80102a63:	83 c4 10             	add    $0x10,%esp

  // Append b to idequeue.
  b->qnext = 0;
80102a66:	8b 45 08             	mov    0x8(%ebp),%eax
80102a69:	c7 40 14 00 00 00 00 	movl   $0x0,0x14(%eax)
  for(pp=&idequeue; *pp; pp=&(*pp)->qnext)  //DOC:insert-queue
80102a70:	c7 45 f4 34 b6 10 80 	movl   $0x8010b634,-0xc(%ebp)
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
80102a95:	a1 34 b6 10 80       	mov    0x8010b634,%eax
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
80102ab2:	68 00 b6 10 80       	push   $0x8010b600
80102ab7:	ff 75 08             	pushl  0x8(%ebp)
80102aba:	e8 7b 24 00 00       	call   80104f3a <sleep>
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
80102ad2:	68 00 b6 10 80       	push   $0x8010b600
80102ad7:	e8 dc 27 00 00       	call   801052b8 <release>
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
80102ae9:	a1 14 22 11 80       	mov    0x80112214,%eax
80102aee:	8b 55 08             	mov    0x8(%ebp),%edx
80102af1:	89 10                	mov    %edx,(%eax)
  return ioapic->data;
80102af3:	a1 14 22 11 80       	mov    0x80112214,%eax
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
80102b04:	a1 14 22 11 80       	mov    0x80112214,%eax
80102b09:	8b 55 08             	mov    0x8(%ebp),%edx
80102b0c:	89 10                	mov    %edx,(%eax)
  ioapic->data = data;
80102b0e:	a1 14 22 11 80       	mov    0x80112214,%eax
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
80102b26:	a1 44 23 11 80       	mov    0x80112344,%eax
80102b2b:	85 c0                	test   %eax,%eax
80102b2d:	0f 84 a0 00 00 00    	je     80102bd3 <ioapicinit+0xb7>
    return;

  ioapic = (volatile struct ioapic*)IOAPIC;
80102b33:	c7 05 14 22 11 80 00 	movl   $0xfec00000,0x80112214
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
80102b62:	0f b6 05 40 23 11 80 	movzbl 0x80112340,%eax
80102b69:	0f b6 c0             	movzbl %al,%eax
80102b6c:	39 45 ec             	cmp    %eax,-0x14(%ebp)
80102b6f:	74 10                	je     80102b81 <ioapicinit+0x65>
    cprintf("ioapicinit: id isn't equal to ioapicid; not a MP\n");
80102b71:	83 ec 0c             	sub    $0xc,%esp
80102b74:	68 9c 8a 10 80       	push   $0x80108a9c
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
80102bdd:	a1 44 23 11 80       	mov    0x80112344,%eax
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
80102c3c:	68 ce 8a 10 80       	push   $0x80108ace
80102c41:	68 20 22 11 80       	push   $0x80112220
80102c46:	e8 dc 25 00 00       	call   80105227 <initlock>
80102c4b:	83 c4 10             	add    $0x10,%esp
  kmem.use_lock = 0;
80102c4e:	c7 05 54 22 11 80 00 	movl   $0x0,0x80112254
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
80102c87:	c7 05 54 22 11 80 01 	movl   $0x1,0x80112254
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
80102cec:	81 7d 08 3c 51 11 80 	cmpl   $0x8011513c,0x8(%ebp)
80102cf3:	72 12                	jb     80102d07 <kfree+0x31>
80102cf5:	ff 75 08             	pushl  0x8(%ebp)
80102cf8:	e8 25 ff ff ff       	call   80102c22 <v2p>
80102cfd:	83 c4 04             	add    $0x4,%esp
80102d00:	3d ff ff ff 0d       	cmp    $0xdffffff,%eax
80102d05:	76 0d                	jbe    80102d14 <kfree+0x3e>
    panic("kfree");
80102d07:	83 ec 0c             	sub    $0xc,%esp
80102d0a:	68 d3 8a 10 80       	push   $0x80108ad3
80102d0f:	e8 83 d8 ff ff       	call   80100597 <panic>

  // Fill with junk to catch dangling refs.
  memset(v, 1, PGSIZE);
80102d14:	83 ec 04             	sub    $0x4,%esp
80102d17:	68 00 10 00 00       	push   $0x1000
80102d1c:	6a 01                	push   $0x1
80102d1e:	ff 75 08             	pushl  0x8(%ebp)
80102d21:	e8 a3 27 00 00       	call   801054c9 <memset>
80102d26:	83 c4 10             	add    $0x10,%esp

  if(kmem.use_lock)
80102d29:	a1 54 22 11 80       	mov    0x80112254,%eax
80102d2e:	85 c0                	test   %eax,%eax
80102d30:	74 10                	je     80102d42 <kfree+0x6c>
    acquire(&kmem.lock);
80102d32:	83 ec 0c             	sub    $0xc,%esp
80102d35:	68 20 22 11 80       	push   $0x80112220
80102d3a:	e8 0e 25 00 00       	call   8010524d <acquire>
80102d3f:	83 c4 10             	add    $0x10,%esp
  r = (struct run*)v;
80102d42:	8b 45 08             	mov    0x8(%ebp),%eax
80102d45:	89 45 f4             	mov    %eax,-0xc(%ebp)
  r->next = kmem.freelist;
80102d48:	8b 15 58 22 11 80    	mov    0x80112258,%edx
80102d4e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102d51:	89 10                	mov    %edx,(%eax)
  kmem.freelist = r;
80102d53:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102d56:	a3 58 22 11 80       	mov    %eax,0x80112258
  if(kmem.use_lock)
80102d5b:	a1 54 22 11 80       	mov    0x80112254,%eax
80102d60:	85 c0                	test   %eax,%eax
80102d62:	74 10                	je     80102d74 <kfree+0x9e>
    release(&kmem.lock);
80102d64:	83 ec 0c             	sub    $0xc,%esp
80102d67:	68 20 22 11 80       	push   $0x80112220
80102d6c:	e8 47 25 00 00       	call   801052b8 <release>
80102d71:	83 c4 10             	add    $0x10,%esp
}
80102d74:	90                   	nop
80102d75:	c9                   	leave  
80102d76:	c3                   	ret    

80102d77 <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
char*
kalloc(void)
{
80102d77:	f3 0f 1e fb          	endbr32 
80102d7b:	55                   	push   %ebp
80102d7c:	89 e5                	mov    %esp,%ebp
80102d7e:	83 ec 18             	sub    $0x18,%esp
  struct run *r;

  if(kmem.use_lock)
80102d81:	a1 54 22 11 80       	mov    0x80112254,%eax
80102d86:	85 c0                	test   %eax,%eax
80102d88:	74 10                	je     80102d9a <kalloc+0x23>
    acquire(&kmem.lock);
80102d8a:	83 ec 0c             	sub    $0xc,%esp
80102d8d:	68 20 22 11 80       	push   $0x80112220
80102d92:	e8 b6 24 00 00       	call   8010524d <acquire>
80102d97:	83 c4 10             	add    $0x10,%esp
  r = kmem.freelist;
80102d9a:	a1 58 22 11 80       	mov    0x80112258,%eax
80102d9f:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(r)
80102da2:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80102da6:	74 0a                	je     80102db2 <kalloc+0x3b>
    kmem.freelist = r->next;
80102da8:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102dab:	8b 00                	mov    (%eax),%eax
80102dad:	a3 58 22 11 80       	mov    %eax,0x80112258
  if(kmem.use_lock)
80102db2:	a1 54 22 11 80       	mov    0x80112254,%eax
80102db7:	85 c0                	test   %eax,%eax
80102db9:	74 10                	je     80102dcb <kalloc+0x54>
    release(&kmem.lock);
80102dbb:	83 ec 0c             	sub    $0xc,%esp
80102dbe:	68 20 22 11 80       	push   $0x80112220
80102dc3:	e8 f0 24 00 00       	call   801052b8 <release>
80102dc8:	83 c4 10             	add    $0x10,%esp
  return (char*)r;
80102dcb:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80102dce:	c9                   	leave  
80102dcf:	c3                   	ret    

80102dd0 <inb>:
{
80102dd0:	55                   	push   %ebp
80102dd1:	89 e5                	mov    %esp,%ebp
80102dd3:	83 ec 14             	sub    $0x14,%esp
80102dd6:	8b 45 08             	mov    0x8(%ebp),%eax
80102dd9:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80102ddd:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
80102de1:	89 c2                	mov    %eax,%edx
80102de3:	ec                   	in     (%dx),%al
80102de4:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80102de7:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
80102deb:	c9                   	leave  
80102dec:	c3                   	ret    

80102ded <kbdgetc>:
#include "defs.h"
#include "kbd.h"

int
kbdgetc(void)
{
80102ded:	f3 0f 1e fb          	endbr32 
80102df1:	55                   	push   %ebp
80102df2:	89 e5                	mov    %esp,%ebp
80102df4:	83 ec 10             	sub    $0x10,%esp
  static uchar *charcode[4] = {
    normalmap, shiftmap, ctlmap, ctlmap
  };
  uint st, data, c;

  st = inb(KBSTATP);
80102df7:	6a 64                	push   $0x64
80102df9:	e8 d2 ff ff ff       	call   80102dd0 <inb>
80102dfe:	83 c4 04             	add    $0x4,%esp
80102e01:	0f b6 c0             	movzbl %al,%eax
80102e04:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if((st & KBS_DIB) == 0)
80102e07:	8b 45 f4             	mov    -0xc(%ebp),%eax
80102e0a:	83 e0 01             	and    $0x1,%eax
80102e0d:	85 c0                	test   %eax,%eax
80102e0f:	75 0a                	jne    80102e1b <kbdgetc+0x2e>
    return -1;
80102e11:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80102e16:	e9 23 01 00 00       	jmp    80102f3e <kbdgetc+0x151>
  data = inb(KBDATAP);
80102e1b:	6a 60                	push   $0x60
80102e1d:	e8 ae ff ff ff       	call   80102dd0 <inb>
80102e22:	83 c4 04             	add    $0x4,%esp
80102e25:	0f b6 c0             	movzbl %al,%eax
80102e28:	89 45 fc             	mov    %eax,-0x4(%ebp)

  if(data == 0xE0){
80102e2b:	81 7d fc e0 00 00 00 	cmpl   $0xe0,-0x4(%ebp)
80102e32:	75 17                	jne    80102e4b <kbdgetc+0x5e>
    shift |= E0ESC;
80102e34:	a1 3c b6 10 80       	mov    0x8010b63c,%eax
80102e39:	83 c8 40             	or     $0x40,%eax
80102e3c:	a3 3c b6 10 80       	mov    %eax,0x8010b63c
    return 0;
80102e41:	b8 00 00 00 00       	mov    $0x0,%eax
80102e46:	e9 f3 00 00 00       	jmp    80102f3e <kbdgetc+0x151>
  } else if(data & 0x80){
80102e4b:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102e4e:	25 80 00 00 00       	and    $0x80,%eax
80102e53:	85 c0                	test   %eax,%eax
80102e55:	74 45                	je     80102e9c <kbdgetc+0xaf>
    // Key released
    data = (shift & E0ESC ? data : data & 0x7F);
80102e57:	a1 3c b6 10 80       	mov    0x8010b63c,%eax
80102e5c:	83 e0 40             	and    $0x40,%eax
80102e5f:	85 c0                	test   %eax,%eax
80102e61:	75 08                	jne    80102e6b <kbdgetc+0x7e>
80102e63:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102e66:	83 e0 7f             	and    $0x7f,%eax
80102e69:	eb 03                	jmp    80102e6e <kbdgetc+0x81>
80102e6b:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102e6e:	89 45 fc             	mov    %eax,-0x4(%ebp)
    shift &= ~(shiftcode[data] | E0ESC);
80102e71:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102e74:	05 20 90 10 80       	add    $0x80109020,%eax
80102e79:	0f b6 00             	movzbl (%eax),%eax
80102e7c:	83 c8 40             	or     $0x40,%eax
80102e7f:	0f b6 c0             	movzbl %al,%eax
80102e82:	f7 d0                	not    %eax
80102e84:	89 c2                	mov    %eax,%edx
80102e86:	a1 3c b6 10 80       	mov    0x8010b63c,%eax
80102e8b:	21 d0                	and    %edx,%eax
80102e8d:	a3 3c b6 10 80       	mov    %eax,0x8010b63c
    return 0;
80102e92:	b8 00 00 00 00       	mov    $0x0,%eax
80102e97:	e9 a2 00 00 00       	jmp    80102f3e <kbdgetc+0x151>
  } else if(shift & E0ESC){
80102e9c:	a1 3c b6 10 80       	mov    0x8010b63c,%eax
80102ea1:	83 e0 40             	and    $0x40,%eax
80102ea4:	85 c0                	test   %eax,%eax
80102ea6:	74 14                	je     80102ebc <kbdgetc+0xcf>
    // Last character was an E0 escape; or with 0x80
    data |= 0x80;
80102ea8:	81 4d fc 80 00 00 00 	orl    $0x80,-0x4(%ebp)
    shift &= ~E0ESC;
80102eaf:	a1 3c b6 10 80       	mov    0x8010b63c,%eax
80102eb4:	83 e0 bf             	and    $0xffffffbf,%eax
80102eb7:	a3 3c b6 10 80       	mov    %eax,0x8010b63c
  }

  shift |= shiftcode[data];
80102ebc:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102ebf:	05 20 90 10 80       	add    $0x80109020,%eax
80102ec4:	0f b6 00             	movzbl (%eax),%eax
80102ec7:	0f b6 d0             	movzbl %al,%edx
80102eca:	a1 3c b6 10 80       	mov    0x8010b63c,%eax
80102ecf:	09 d0                	or     %edx,%eax
80102ed1:	a3 3c b6 10 80       	mov    %eax,0x8010b63c
  shift ^= togglecode[data];
80102ed6:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102ed9:	05 20 91 10 80       	add    $0x80109120,%eax
80102ede:	0f b6 00             	movzbl (%eax),%eax
80102ee1:	0f b6 d0             	movzbl %al,%edx
80102ee4:	a1 3c b6 10 80       	mov    0x8010b63c,%eax
80102ee9:	31 d0                	xor    %edx,%eax
80102eeb:	a3 3c b6 10 80       	mov    %eax,0x8010b63c
  c = charcode[shift & (CTL | SHIFT)][data];
80102ef0:	a1 3c b6 10 80       	mov    0x8010b63c,%eax
80102ef5:	83 e0 03             	and    $0x3,%eax
80102ef8:	8b 14 85 20 95 10 80 	mov    -0x7fef6ae0(,%eax,4),%edx
80102eff:	8b 45 fc             	mov    -0x4(%ebp),%eax
80102f02:	01 d0                	add    %edx,%eax
80102f04:	0f b6 00             	movzbl (%eax),%eax
80102f07:	0f b6 c0             	movzbl %al,%eax
80102f0a:	89 45 f8             	mov    %eax,-0x8(%ebp)
  if(shift & CAPSLOCK){
80102f0d:	a1 3c b6 10 80       	mov    0x8010b63c,%eax
80102f12:	83 e0 08             	and    $0x8,%eax
80102f15:	85 c0                	test   %eax,%eax
80102f17:	74 22                	je     80102f3b <kbdgetc+0x14e>
    if('a' <= c && c <= 'z')
80102f19:	83 7d f8 60          	cmpl   $0x60,-0x8(%ebp)
80102f1d:	76 0c                	jbe    80102f2b <kbdgetc+0x13e>
80102f1f:	83 7d f8 7a          	cmpl   $0x7a,-0x8(%ebp)
80102f23:	77 06                	ja     80102f2b <kbdgetc+0x13e>
      c += 'A' - 'a';
80102f25:	83 6d f8 20          	subl   $0x20,-0x8(%ebp)
80102f29:	eb 10                	jmp    80102f3b <kbdgetc+0x14e>
    else if('A' <= c && c <= 'Z')
80102f2b:	83 7d f8 40          	cmpl   $0x40,-0x8(%ebp)
80102f2f:	76 0a                	jbe    80102f3b <kbdgetc+0x14e>
80102f31:	83 7d f8 5a          	cmpl   $0x5a,-0x8(%ebp)
80102f35:	77 04                	ja     80102f3b <kbdgetc+0x14e>
      c += 'a' - 'A';
80102f37:	83 45 f8 20          	addl   $0x20,-0x8(%ebp)
  }
  return c;
80102f3b:	8b 45 f8             	mov    -0x8(%ebp),%eax
}
80102f3e:	c9                   	leave  
80102f3f:	c3                   	ret    

80102f40 <kbdintr>:

void
kbdintr(void)
{
80102f40:	f3 0f 1e fb          	endbr32 
80102f44:	55                   	push   %ebp
80102f45:	89 e5                	mov    %esp,%ebp
80102f47:	83 ec 08             	sub    $0x8,%esp
  consoleintr(kbdgetc);
80102f4a:	83 ec 0c             	sub    $0xc,%esp
80102f4d:	68 ed 2d 10 80       	push   $0x80102ded
80102f52:	e8 e7 d8 ff ff       	call   8010083e <consoleintr>
80102f57:	83 c4 10             	add    $0x10,%esp
}
80102f5a:	90                   	nop
80102f5b:	c9                   	leave  
80102f5c:	c3                   	ret    

80102f5d <inb>:
{
80102f5d:	55                   	push   %ebp
80102f5e:	89 e5                	mov    %esp,%ebp
80102f60:	83 ec 14             	sub    $0x14,%esp
80102f63:	8b 45 08             	mov    0x8(%ebp),%eax
80102f66:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80102f6a:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
80102f6e:	89 c2                	mov    %eax,%edx
80102f70:	ec                   	in     (%dx),%al
80102f71:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80102f74:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
80102f78:	c9                   	leave  
80102f79:	c3                   	ret    

80102f7a <outb>:
{
80102f7a:	55                   	push   %ebp
80102f7b:	89 e5                	mov    %esp,%ebp
80102f7d:	83 ec 08             	sub    $0x8,%esp
80102f80:	8b 45 08             	mov    0x8(%ebp),%eax
80102f83:	8b 55 0c             	mov    0xc(%ebp),%edx
80102f86:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
80102f8a:	89 d0                	mov    %edx,%eax
80102f8c:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80102f8f:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
80102f93:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
80102f97:	ee                   	out    %al,(%dx)
}
80102f98:	90                   	nop
80102f99:	c9                   	leave  
80102f9a:	c3                   	ret    

80102f9b <readeflags>:
{
80102f9b:	55                   	push   %ebp
80102f9c:	89 e5                	mov    %esp,%ebp
80102f9e:	83 ec 10             	sub    $0x10,%esp
  asm volatile("pushfl; popl %0" : "=r" (eflags));
80102fa1:	9c                   	pushf  
80102fa2:	58                   	pop    %eax
80102fa3:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return eflags;
80102fa6:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80102fa9:	c9                   	leave  
80102faa:	c3                   	ret    

80102fab <lapicw>:

volatile uint *lapic;  // Initialized in mp.c

static void
lapicw(int index, int value)
{
80102fab:	f3 0f 1e fb          	endbr32 
80102faf:	55                   	push   %ebp
80102fb0:	89 e5                	mov    %esp,%ebp
  lapic[index] = value;
80102fb2:	a1 5c 22 11 80       	mov    0x8011225c,%eax
80102fb7:	8b 55 08             	mov    0x8(%ebp),%edx
80102fba:	c1 e2 02             	shl    $0x2,%edx
80102fbd:	01 c2                	add    %eax,%edx
80102fbf:	8b 45 0c             	mov    0xc(%ebp),%eax
80102fc2:	89 02                	mov    %eax,(%edx)
  lapic[ID];  // wait for write to finish, by reading
80102fc4:	a1 5c 22 11 80       	mov    0x8011225c,%eax
80102fc9:	83 c0 20             	add    $0x20,%eax
80102fcc:	8b 00                	mov    (%eax),%eax
}
80102fce:	90                   	nop
80102fcf:	5d                   	pop    %ebp
80102fd0:	c3                   	ret    

80102fd1 <lapicinit>:
//PAGEBREAK!

void
lapicinit(void)
{
80102fd1:	f3 0f 1e fb          	endbr32 
80102fd5:	55                   	push   %ebp
80102fd6:	89 e5                	mov    %esp,%ebp
  if(!lapic) 
80102fd8:	a1 5c 22 11 80       	mov    0x8011225c,%eax
80102fdd:	85 c0                	test   %eax,%eax
80102fdf:	0f 84 0c 01 00 00    	je     801030f1 <lapicinit+0x120>
    return;

  // Enable local APIC; set spurious interrupt vector.
  lapicw(SVR, ENABLE | (T_IRQ0 + IRQ_SPURIOUS));
80102fe5:	68 3f 01 00 00       	push   $0x13f
80102fea:	6a 3c                	push   $0x3c
80102fec:	e8 ba ff ff ff       	call   80102fab <lapicw>
80102ff1:	83 c4 08             	add    $0x8,%esp

  // The timer repeatedly counts down at bus frequency
  // from lapic[TICR] and then issues an interrupt.  
  // If xv6 cared more about precise timekeeping,
  // TICR would be calibrated using an external time source.
  lapicw(TDCR, X1);
80102ff4:	6a 0b                	push   $0xb
80102ff6:	68 f8 00 00 00       	push   $0xf8
80102ffb:	e8 ab ff ff ff       	call   80102fab <lapicw>
80103000:	83 c4 08             	add    $0x8,%esp
  lapicw(TIMER, PERIODIC | (T_IRQ0 + IRQ_TIMER));
80103003:	68 20 00 02 00       	push   $0x20020
80103008:	68 c8 00 00 00       	push   $0xc8
8010300d:	e8 99 ff ff ff       	call   80102fab <lapicw>
80103012:	83 c4 08             	add    $0x8,%esp
  lapicw(TICR, 10000000); 
80103015:	68 80 96 98 00       	push   $0x989680
8010301a:	68 e0 00 00 00       	push   $0xe0
8010301f:	e8 87 ff ff ff       	call   80102fab <lapicw>
80103024:	83 c4 08             	add    $0x8,%esp

  // Disable logical interrupt lines.
  lapicw(LINT0, MASKED);
80103027:	68 00 00 01 00       	push   $0x10000
8010302c:	68 d4 00 00 00       	push   $0xd4
80103031:	e8 75 ff ff ff       	call   80102fab <lapicw>
80103036:	83 c4 08             	add    $0x8,%esp
  lapicw(LINT1, MASKED);
80103039:	68 00 00 01 00       	push   $0x10000
8010303e:	68 d8 00 00 00       	push   $0xd8
80103043:	e8 63 ff ff ff       	call   80102fab <lapicw>
80103048:	83 c4 08             	add    $0x8,%esp

  // Disable performance counter overflow interrupts
  // on machines that provide that interrupt entry.
  if(((lapic[VER]>>16) & 0xFF) >= 4)
8010304b:	a1 5c 22 11 80       	mov    0x8011225c,%eax
80103050:	83 c0 30             	add    $0x30,%eax
80103053:	8b 00                	mov    (%eax),%eax
80103055:	c1 e8 10             	shr    $0x10,%eax
80103058:	25 fc 00 00 00       	and    $0xfc,%eax
8010305d:	85 c0                	test   %eax,%eax
8010305f:	74 12                	je     80103073 <lapicinit+0xa2>
    lapicw(PCINT, MASKED);
80103061:	68 00 00 01 00       	push   $0x10000
80103066:	68 d0 00 00 00       	push   $0xd0
8010306b:	e8 3b ff ff ff       	call   80102fab <lapicw>
80103070:	83 c4 08             	add    $0x8,%esp

  // Map error interrupt to IRQ_ERROR.
  lapicw(ERROR, T_IRQ0 + IRQ_ERROR);
80103073:	6a 33                	push   $0x33
80103075:	68 dc 00 00 00       	push   $0xdc
8010307a:	e8 2c ff ff ff       	call   80102fab <lapicw>
8010307f:	83 c4 08             	add    $0x8,%esp

  // Clear error status register (requires back-to-back writes).
  lapicw(ESR, 0);
80103082:	6a 00                	push   $0x0
80103084:	68 a0 00 00 00       	push   $0xa0
80103089:	e8 1d ff ff ff       	call   80102fab <lapicw>
8010308e:	83 c4 08             	add    $0x8,%esp
  lapicw(ESR, 0);
80103091:	6a 00                	push   $0x0
80103093:	68 a0 00 00 00       	push   $0xa0
80103098:	e8 0e ff ff ff       	call   80102fab <lapicw>
8010309d:	83 c4 08             	add    $0x8,%esp

  // Ack any outstanding interrupts.
  lapicw(EOI, 0);
801030a0:	6a 00                	push   $0x0
801030a2:	6a 2c                	push   $0x2c
801030a4:	e8 02 ff ff ff       	call   80102fab <lapicw>
801030a9:	83 c4 08             	add    $0x8,%esp

  // Send an Init Level De-Assert to synchronise arbitration ID's.
  lapicw(ICRHI, 0);
801030ac:	6a 00                	push   $0x0
801030ae:	68 c4 00 00 00       	push   $0xc4
801030b3:	e8 f3 fe ff ff       	call   80102fab <lapicw>
801030b8:	83 c4 08             	add    $0x8,%esp
  lapicw(ICRLO, BCAST | INIT | LEVEL);
801030bb:	68 00 85 08 00       	push   $0x88500
801030c0:	68 c0 00 00 00       	push   $0xc0
801030c5:	e8 e1 fe ff ff       	call   80102fab <lapicw>
801030ca:	83 c4 08             	add    $0x8,%esp
  while(lapic[ICRLO] & DELIVS)
801030cd:	90                   	nop
801030ce:	a1 5c 22 11 80       	mov    0x8011225c,%eax
801030d3:	05 00 03 00 00       	add    $0x300,%eax
801030d8:	8b 00                	mov    (%eax),%eax
801030da:	25 00 10 00 00       	and    $0x1000,%eax
801030df:	85 c0                	test   %eax,%eax
801030e1:	75 eb                	jne    801030ce <lapicinit+0xfd>
    ;

  // Enable interrupts on the APIC (but not on the processor).
  lapicw(TPR, 0);
801030e3:	6a 00                	push   $0x0
801030e5:	6a 20                	push   $0x20
801030e7:	e8 bf fe ff ff       	call   80102fab <lapicw>
801030ec:	83 c4 08             	add    $0x8,%esp
801030ef:	eb 01                	jmp    801030f2 <lapicinit+0x121>
    return;
801030f1:	90                   	nop
}
801030f2:	c9                   	leave  
801030f3:	c3                   	ret    

801030f4 <cpunum>:

int
cpunum(void)
{
801030f4:	f3 0f 1e fb          	endbr32 
801030f8:	55                   	push   %ebp
801030f9:	89 e5                	mov    %esp,%ebp
801030fb:	83 ec 08             	sub    $0x8,%esp
  // Cannot call cpu when interrupts are enabled:
  // result not guaranteed to last long enough to be used!
  // Would prefer to panic but even printing is chancy here:
  // almost everything, including cprintf and panic, calls cpu,
  // often indirectly through acquire and release.
  if(readeflags()&FL_IF){
801030fe:	e8 98 fe ff ff       	call   80102f9b <readeflags>
80103103:	25 00 02 00 00       	and    $0x200,%eax
80103108:	85 c0                	test   %eax,%eax
8010310a:	74 26                	je     80103132 <cpunum+0x3e>
    static int n;
    if(n++ == 0)
8010310c:	a1 40 b6 10 80       	mov    0x8010b640,%eax
80103111:	8d 50 01             	lea    0x1(%eax),%edx
80103114:	89 15 40 b6 10 80    	mov    %edx,0x8010b640
8010311a:	85 c0                	test   %eax,%eax
8010311c:	75 14                	jne    80103132 <cpunum+0x3e>
      cprintf("cpu called from %x with interrupts enabled\n",
8010311e:	8b 45 04             	mov    0x4(%ebp),%eax
80103121:	83 ec 08             	sub    $0x8,%esp
80103124:	50                   	push   %eax
80103125:	68 dc 8a 10 80       	push   $0x80108adc
8010312a:	e8 af d2 ff ff       	call   801003de <cprintf>
8010312f:	83 c4 10             	add    $0x10,%esp
        __builtin_return_address(0));
  }

  if(lapic)
80103132:	a1 5c 22 11 80       	mov    0x8011225c,%eax
80103137:	85 c0                	test   %eax,%eax
80103139:	74 0f                	je     8010314a <cpunum+0x56>
    return lapic[ID]>>24;
8010313b:	a1 5c 22 11 80       	mov    0x8011225c,%eax
80103140:	83 c0 20             	add    $0x20,%eax
80103143:	8b 00                	mov    (%eax),%eax
80103145:	c1 e8 18             	shr    $0x18,%eax
80103148:	eb 05                	jmp    8010314f <cpunum+0x5b>
  return 0;
8010314a:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010314f:	c9                   	leave  
80103150:	c3                   	ret    

80103151 <lapiceoi>:

// Acknowledge interrupt.
void
lapiceoi(void)
{
80103151:	f3 0f 1e fb          	endbr32 
80103155:	55                   	push   %ebp
80103156:	89 e5                	mov    %esp,%ebp
  if(lapic)
80103158:	a1 5c 22 11 80       	mov    0x8011225c,%eax
8010315d:	85 c0                	test   %eax,%eax
8010315f:	74 0c                	je     8010316d <lapiceoi+0x1c>
    lapicw(EOI, 0);
80103161:	6a 00                	push   $0x0
80103163:	6a 2c                	push   $0x2c
80103165:	e8 41 fe ff ff       	call   80102fab <lapicw>
8010316a:	83 c4 08             	add    $0x8,%esp
}
8010316d:	90                   	nop
8010316e:	c9                   	leave  
8010316f:	c3                   	ret    

80103170 <microdelay>:

// Spin for a given number of microseconds.
// On real hardware would want to tune this dynamically.
void
microdelay(int us)
{
80103170:	f3 0f 1e fb          	endbr32 
80103174:	55                   	push   %ebp
80103175:	89 e5                	mov    %esp,%ebp
}
80103177:	90                   	nop
80103178:	5d                   	pop    %ebp
80103179:	c3                   	ret    

8010317a <lapicstartap>:

// Start additional processor running entry code at addr.
// See Appendix B of MultiProcessor Specification.
void
lapicstartap(uchar apicid, uint addr)
{
8010317a:	f3 0f 1e fb          	endbr32 
8010317e:	55                   	push   %ebp
8010317f:	89 e5                	mov    %esp,%ebp
80103181:	83 ec 14             	sub    $0x14,%esp
80103184:	8b 45 08             	mov    0x8(%ebp),%eax
80103187:	88 45 ec             	mov    %al,-0x14(%ebp)
  ushort *wrv;
  
  // "The BSP must initialize CMOS shutdown code to 0AH
  // and the warm reset vector (DWORD based at 40:67) to point at
  // the AP startup code prior to the [universal startup algorithm]."
  outb(CMOS_PORT, 0xF);  // offset 0xF is shutdown code
8010318a:	6a 0f                	push   $0xf
8010318c:	6a 70                	push   $0x70
8010318e:	e8 e7 fd ff ff       	call   80102f7a <outb>
80103193:	83 c4 08             	add    $0x8,%esp
  outb(CMOS_PORT+1, 0x0A);
80103196:	6a 0a                	push   $0xa
80103198:	6a 71                	push   $0x71
8010319a:	e8 db fd ff ff       	call   80102f7a <outb>
8010319f:	83 c4 08             	add    $0x8,%esp
  wrv = (ushort*)P2V((0x40<<4 | 0x67));  // Warm reset vector
801031a2:	c7 45 f8 67 04 00 80 	movl   $0x80000467,-0x8(%ebp)
  wrv[0] = 0;
801031a9:	8b 45 f8             	mov    -0x8(%ebp),%eax
801031ac:	66 c7 00 00 00       	movw   $0x0,(%eax)
  wrv[1] = addr >> 4;
801031b1:	8b 45 0c             	mov    0xc(%ebp),%eax
801031b4:	c1 e8 04             	shr    $0x4,%eax
801031b7:	89 c2                	mov    %eax,%edx
801031b9:	8b 45 f8             	mov    -0x8(%ebp),%eax
801031bc:	83 c0 02             	add    $0x2,%eax
801031bf:	66 89 10             	mov    %dx,(%eax)

  // "Universal startup algorithm."
  // Send INIT (level-triggered) interrupt to reset other CPU.
  lapicw(ICRHI, apicid<<24);
801031c2:	0f b6 45 ec          	movzbl -0x14(%ebp),%eax
801031c6:	c1 e0 18             	shl    $0x18,%eax
801031c9:	50                   	push   %eax
801031ca:	68 c4 00 00 00       	push   $0xc4
801031cf:	e8 d7 fd ff ff       	call   80102fab <lapicw>
801031d4:	83 c4 08             	add    $0x8,%esp
  lapicw(ICRLO, INIT | LEVEL | ASSERT);
801031d7:	68 00 c5 00 00       	push   $0xc500
801031dc:	68 c0 00 00 00       	push   $0xc0
801031e1:	e8 c5 fd ff ff       	call   80102fab <lapicw>
801031e6:	83 c4 08             	add    $0x8,%esp
  microdelay(200);
801031e9:	68 c8 00 00 00       	push   $0xc8
801031ee:	e8 7d ff ff ff       	call   80103170 <microdelay>
801031f3:	83 c4 04             	add    $0x4,%esp
  lapicw(ICRLO, INIT | LEVEL);
801031f6:	68 00 85 00 00       	push   $0x8500
801031fb:	68 c0 00 00 00       	push   $0xc0
80103200:	e8 a6 fd ff ff       	call   80102fab <lapicw>
80103205:	83 c4 08             	add    $0x8,%esp
  microdelay(100);    // should be 10ms, but too slow in Bochs!
80103208:	6a 64                	push   $0x64
8010320a:	e8 61 ff ff ff       	call   80103170 <microdelay>
8010320f:	83 c4 04             	add    $0x4,%esp
  // Send startup IPI (twice!) to enter code.
  // Regular hardware is supposed to only accept a STARTUP
  // when it is in the halted state due to an INIT.  So the second
  // should be ignored, but it is part of the official Intel algorithm.
  // Bochs complains about the second one.  Too bad for Bochs.
  for(i = 0; i < 2; i++){
80103212:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
80103219:	eb 3d                	jmp    80103258 <lapicstartap+0xde>
    lapicw(ICRHI, apicid<<24);
8010321b:	0f b6 45 ec          	movzbl -0x14(%ebp),%eax
8010321f:	c1 e0 18             	shl    $0x18,%eax
80103222:	50                   	push   %eax
80103223:	68 c4 00 00 00       	push   $0xc4
80103228:	e8 7e fd ff ff       	call   80102fab <lapicw>
8010322d:	83 c4 08             	add    $0x8,%esp
    lapicw(ICRLO, STARTUP | (addr>>12));
80103230:	8b 45 0c             	mov    0xc(%ebp),%eax
80103233:	c1 e8 0c             	shr    $0xc,%eax
80103236:	80 cc 06             	or     $0x6,%ah
80103239:	50                   	push   %eax
8010323a:	68 c0 00 00 00       	push   $0xc0
8010323f:	e8 67 fd ff ff       	call   80102fab <lapicw>
80103244:	83 c4 08             	add    $0x8,%esp
    microdelay(200);
80103247:	68 c8 00 00 00       	push   $0xc8
8010324c:	e8 1f ff ff ff       	call   80103170 <microdelay>
80103251:	83 c4 04             	add    $0x4,%esp
  for(i = 0; i < 2; i++){
80103254:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
80103258:	83 7d fc 01          	cmpl   $0x1,-0x4(%ebp)
8010325c:	7e bd                	jle    8010321b <lapicstartap+0xa1>
  }
}
8010325e:	90                   	nop
8010325f:	90                   	nop
80103260:	c9                   	leave  
80103261:	c3                   	ret    

80103262 <cmos_read>:
#define DAY     0x07
#define MONTH   0x08
#define YEAR    0x09

static uint cmos_read(uint reg)
{
80103262:	f3 0f 1e fb          	endbr32 
80103266:	55                   	push   %ebp
80103267:	89 e5                	mov    %esp,%ebp
  outb(CMOS_PORT,  reg);
80103269:	8b 45 08             	mov    0x8(%ebp),%eax
8010326c:	0f b6 c0             	movzbl %al,%eax
8010326f:	50                   	push   %eax
80103270:	6a 70                	push   $0x70
80103272:	e8 03 fd ff ff       	call   80102f7a <outb>
80103277:	83 c4 08             	add    $0x8,%esp
  microdelay(200);
8010327a:	68 c8 00 00 00       	push   $0xc8
8010327f:	e8 ec fe ff ff       	call   80103170 <microdelay>
80103284:	83 c4 04             	add    $0x4,%esp

  return inb(CMOS_RETURN);
80103287:	6a 71                	push   $0x71
80103289:	e8 cf fc ff ff       	call   80102f5d <inb>
8010328e:	83 c4 04             	add    $0x4,%esp
80103291:	0f b6 c0             	movzbl %al,%eax
}
80103294:	c9                   	leave  
80103295:	c3                   	ret    

80103296 <fill_rtcdate>:

static void fill_rtcdate(struct rtcdate *r)
{
80103296:	f3 0f 1e fb          	endbr32 
8010329a:	55                   	push   %ebp
8010329b:	89 e5                	mov    %esp,%ebp
  r->second = cmos_read(SECS);
8010329d:	6a 00                	push   $0x0
8010329f:	e8 be ff ff ff       	call   80103262 <cmos_read>
801032a4:	83 c4 04             	add    $0x4,%esp
801032a7:	8b 55 08             	mov    0x8(%ebp),%edx
801032aa:	89 02                	mov    %eax,(%edx)
  r->minute = cmos_read(MINS);
801032ac:	6a 02                	push   $0x2
801032ae:	e8 af ff ff ff       	call   80103262 <cmos_read>
801032b3:	83 c4 04             	add    $0x4,%esp
801032b6:	8b 55 08             	mov    0x8(%ebp),%edx
801032b9:	89 42 04             	mov    %eax,0x4(%edx)
  r->hour   = cmos_read(HOURS);
801032bc:	6a 04                	push   $0x4
801032be:	e8 9f ff ff ff       	call   80103262 <cmos_read>
801032c3:	83 c4 04             	add    $0x4,%esp
801032c6:	8b 55 08             	mov    0x8(%ebp),%edx
801032c9:	89 42 08             	mov    %eax,0x8(%edx)
  r->day    = cmos_read(DAY);
801032cc:	6a 07                	push   $0x7
801032ce:	e8 8f ff ff ff       	call   80103262 <cmos_read>
801032d3:	83 c4 04             	add    $0x4,%esp
801032d6:	8b 55 08             	mov    0x8(%ebp),%edx
801032d9:	89 42 0c             	mov    %eax,0xc(%edx)
  r->month  = cmos_read(MONTH);
801032dc:	6a 08                	push   $0x8
801032de:	e8 7f ff ff ff       	call   80103262 <cmos_read>
801032e3:	83 c4 04             	add    $0x4,%esp
801032e6:	8b 55 08             	mov    0x8(%ebp),%edx
801032e9:	89 42 10             	mov    %eax,0x10(%edx)
  r->year   = cmos_read(YEAR);
801032ec:	6a 09                	push   $0x9
801032ee:	e8 6f ff ff ff       	call   80103262 <cmos_read>
801032f3:	83 c4 04             	add    $0x4,%esp
801032f6:	8b 55 08             	mov    0x8(%ebp),%edx
801032f9:	89 42 14             	mov    %eax,0x14(%edx)
}
801032fc:	90                   	nop
801032fd:	c9                   	leave  
801032fe:	c3                   	ret    

801032ff <cmostime>:

// qemu seems to use 24-hour GWT and the values are BCD encoded
void cmostime(struct rtcdate *r)
{
801032ff:	f3 0f 1e fb          	endbr32 
80103303:	55                   	push   %ebp
80103304:	89 e5                	mov    %esp,%ebp
80103306:	83 ec 48             	sub    $0x48,%esp
  struct rtcdate t1, t2;
  int sb, bcd;

  sb = cmos_read(CMOS_STATB);
80103309:	6a 0b                	push   $0xb
8010330b:	e8 52 ff ff ff       	call   80103262 <cmos_read>
80103310:	83 c4 04             	add    $0x4,%esp
80103313:	89 45 f4             	mov    %eax,-0xc(%ebp)

  bcd = (sb & (1 << 2)) == 0;
80103316:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103319:	83 e0 04             	and    $0x4,%eax
8010331c:	85 c0                	test   %eax,%eax
8010331e:	0f 94 c0             	sete   %al
80103321:	0f b6 c0             	movzbl %al,%eax
80103324:	89 45 f0             	mov    %eax,-0x10(%ebp)

  // make sure CMOS doesn't modify time while we read it
  for (;;) {
    fill_rtcdate(&t1);
80103327:	8d 45 d8             	lea    -0x28(%ebp),%eax
8010332a:	50                   	push   %eax
8010332b:	e8 66 ff ff ff       	call   80103296 <fill_rtcdate>
80103330:	83 c4 04             	add    $0x4,%esp
    if (cmos_read(CMOS_STATA) & CMOS_UIP)
80103333:	6a 0a                	push   $0xa
80103335:	e8 28 ff ff ff       	call   80103262 <cmos_read>
8010333a:	83 c4 04             	add    $0x4,%esp
8010333d:	25 80 00 00 00       	and    $0x80,%eax
80103342:	85 c0                	test   %eax,%eax
80103344:	75 27                	jne    8010336d <cmostime+0x6e>
        continue;
    fill_rtcdate(&t2);
80103346:	8d 45 c0             	lea    -0x40(%ebp),%eax
80103349:	50                   	push   %eax
8010334a:	e8 47 ff ff ff       	call   80103296 <fill_rtcdate>
8010334f:	83 c4 04             	add    $0x4,%esp
    if (memcmp(&t1, &t2, sizeof(t1)) == 0)
80103352:	83 ec 04             	sub    $0x4,%esp
80103355:	6a 18                	push   $0x18
80103357:	8d 45 c0             	lea    -0x40(%ebp),%eax
8010335a:	50                   	push   %eax
8010335b:	8d 45 d8             	lea    -0x28(%ebp),%eax
8010335e:	50                   	push   %eax
8010335f:	e8 d0 21 00 00       	call   80105534 <memcmp>
80103364:	83 c4 10             	add    $0x10,%esp
80103367:	85 c0                	test   %eax,%eax
80103369:	74 05                	je     80103370 <cmostime+0x71>
8010336b:	eb ba                	jmp    80103327 <cmostime+0x28>
        continue;
8010336d:	90                   	nop
    fill_rtcdate(&t1);
8010336e:	eb b7                	jmp    80103327 <cmostime+0x28>
      break;
80103370:	90                   	nop
  }

  // convert
  if (bcd) {
80103371:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80103375:	0f 84 b4 00 00 00    	je     8010342f <cmostime+0x130>
#define    CONV(x)     (t1.x = ((t1.x >> 4) * 10) + (t1.x & 0xf))
    CONV(second);
8010337b:	8b 45 d8             	mov    -0x28(%ebp),%eax
8010337e:	c1 e8 04             	shr    $0x4,%eax
80103381:	89 c2                	mov    %eax,%edx
80103383:	89 d0                	mov    %edx,%eax
80103385:	c1 e0 02             	shl    $0x2,%eax
80103388:	01 d0                	add    %edx,%eax
8010338a:	01 c0                	add    %eax,%eax
8010338c:	89 c2                	mov    %eax,%edx
8010338e:	8b 45 d8             	mov    -0x28(%ebp),%eax
80103391:	83 e0 0f             	and    $0xf,%eax
80103394:	01 d0                	add    %edx,%eax
80103396:	89 45 d8             	mov    %eax,-0x28(%ebp)
    CONV(minute);
80103399:	8b 45 dc             	mov    -0x24(%ebp),%eax
8010339c:	c1 e8 04             	shr    $0x4,%eax
8010339f:	89 c2                	mov    %eax,%edx
801033a1:	89 d0                	mov    %edx,%eax
801033a3:	c1 e0 02             	shl    $0x2,%eax
801033a6:	01 d0                	add    %edx,%eax
801033a8:	01 c0                	add    %eax,%eax
801033aa:	89 c2                	mov    %eax,%edx
801033ac:	8b 45 dc             	mov    -0x24(%ebp),%eax
801033af:	83 e0 0f             	and    $0xf,%eax
801033b2:	01 d0                	add    %edx,%eax
801033b4:	89 45 dc             	mov    %eax,-0x24(%ebp)
    CONV(hour  );
801033b7:	8b 45 e0             	mov    -0x20(%ebp),%eax
801033ba:	c1 e8 04             	shr    $0x4,%eax
801033bd:	89 c2                	mov    %eax,%edx
801033bf:	89 d0                	mov    %edx,%eax
801033c1:	c1 e0 02             	shl    $0x2,%eax
801033c4:	01 d0                	add    %edx,%eax
801033c6:	01 c0                	add    %eax,%eax
801033c8:	89 c2                	mov    %eax,%edx
801033ca:	8b 45 e0             	mov    -0x20(%ebp),%eax
801033cd:	83 e0 0f             	and    $0xf,%eax
801033d0:	01 d0                	add    %edx,%eax
801033d2:	89 45 e0             	mov    %eax,-0x20(%ebp)
    CONV(day   );
801033d5:	8b 45 e4             	mov    -0x1c(%ebp),%eax
801033d8:	c1 e8 04             	shr    $0x4,%eax
801033db:	89 c2                	mov    %eax,%edx
801033dd:	89 d0                	mov    %edx,%eax
801033df:	c1 e0 02             	shl    $0x2,%eax
801033e2:	01 d0                	add    %edx,%eax
801033e4:	01 c0                	add    %eax,%eax
801033e6:	89 c2                	mov    %eax,%edx
801033e8:	8b 45 e4             	mov    -0x1c(%ebp),%eax
801033eb:	83 e0 0f             	and    $0xf,%eax
801033ee:	01 d0                	add    %edx,%eax
801033f0:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    CONV(month );
801033f3:	8b 45 e8             	mov    -0x18(%ebp),%eax
801033f6:	c1 e8 04             	shr    $0x4,%eax
801033f9:	89 c2                	mov    %eax,%edx
801033fb:	89 d0                	mov    %edx,%eax
801033fd:	c1 e0 02             	shl    $0x2,%eax
80103400:	01 d0                	add    %edx,%eax
80103402:	01 c0                	add    %eax,%eax
80103404:	89 c2                	mov    %eax,%edx
80103406:	8b 45 e8             	mov    -0x18(%ebp),%eax
80103409:	83 e0 0f             	and    $0xf,%eax
8010340c:	01 d0                	add    %edx,%eax
8010340e:	89 45 e8             	mov    %eax,-0x18(%ebp)
    CONV(year  );
80103411:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103414:	c1 e8 04             	shr    $0x4,%eax
80103417:	89 c2                	mov    %eax,%edx
80103419:	89 d0                	mov    %edx,%eax
8010341b:	c1 e0 02             	shl    $0x2,%eax
8010341e:	01 d0                	add    %edx,%eax
80103420:	01 c0                	add    %eax,%eax
80103422:	89 c2                	mov    %eax,%edx
80103424:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103427:	83 e0 0f             	and    $0xf,%eax
8010342a:	01 d0                	add    %edx,%eax
8010342c:	89 45 ec             	mov    %eax,-0x14(%ebp)
#undef     CONV
  }

  *r = t1;
8010342f:	8b 45 08             	mov    0x8(%ebp),%eax
80103432:	8b 55 d8             	mov    -0x28(%ebp),%edx
80103435:	89 10                	mov    %edx,(%eax)
80103437:	8b 55 dc             	mov    -0x24(%ebp),%edx
8010343a:	89 50 04             	mov    %edx,0x4(%eax)
8010343d:	8b 55 e0             	mov    -0x20(%ebp),%edx
80103440:	89 50 08             	mov    %edx,0x8(%eax)
80103443:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80103446:	89 50 0c             	mov    %edx,0xc(%eax)
80103449:	8b 55 e8             	mov    -0x18(%ebp),%edx
8010344c:	89 50 10             	mov    %edx,0x10(%eax)
8010344f:	8b 55 ec             	mov    -0x14(%ebp),%edx
80103452:	89 50 14             	mov    %edx,0x14(%eax)
  r->year += 2000;
80103455:	8b 45 08             	mov    0x8(%ebp),%eax
80103458:	8b 40 14             	mov    0x14(%eax),%eax
8010345b:	8d 90 d0 07 00 00    	lea    0x7d0(%eax),%edx
80103461:	8b 45 08             	mov    0x8(%ebp),%eax
80103464:	89 50 14             	mov    %edx,0x14(%eax)
}
80103467:	90                   	nop
80103468:	c9                   	leave  
80103469:	c3                   	ret    

8010346a <initlog>:
static void recover_from_log(void);
static void commit();

void
initlog(int dev)
{
8010346a:	f3 0f 1e fb          	endbr32 
8010346e:	55                   	push   %ebp
8010346f:	89 e5                	mov    %esp,%ebp
80103471:	83 ec 28             	sub    $0x28,%esp
  if (sizeof(struct logheader) >= BSIZE)
    panic("initlog: too big logheader");

  struct superblock sb;
  initlock(&log.lock, "log");
80103474:	83 ec 08             	sub    $0x8,%esp
80103477:	68 08 8b 10 80       	push   $0x80108b08
8010347c:	68 60 22 11 80       	push   $0x80112260
80103481:	e8 a1 1d 00 00       	call   80105227 <initlock>
80103486:	83 c4 10             	add    $0x10,%esp
  readsb(dev, &sb);
80103489:	83 ec 08             	sub    $0x8,%esp
8010348c:	8d 45 dc             	lea    -0x24(%ebp),%eax
8010348f:	50                   	push   %eax
80103490:	ff 75 08             	pushl  0x8(%ebp)
80103493:	e8 6f df ff ff       	call   80101407 <readsb>
80103498:	83 c4 10             	add    $0x10,%esp
  log.start = sb.logstart;
8010349b:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010349e:	a3 94 22 11 80       	mov    %eax,0x80112294
  log.size = sb.nlog;
801034a3:	8b 45 e8             	mov    -0x18(%ebp),%eax
801034a6:	a3 98 22 11 80       	mov    %eax,0x80112298
  log.dev = dev;
801034ab:	8b 45 08             	mov    0x8(%ebp),%eax
801034ae:	a3 a4 22 11 80       	mov    %eax,0x801122a4
  recover_from_log();
801034b3:	e8 bf 01 00 00       	call   80103677 <recover_from_log>
}
801034b8:	90                   	nop
801034b9:	c9                   	leave  
801034ba:	c3                   	ret    

801034bb <install_trans>:

// Copy committed blocks from log to their home location
static void 
install_trans(void)
{
801034bb:	f3 0f 1e fb          	endbr32 
801034bf:	55                   	push   %ebp
801034c0:	89 e5                	mov    %esp,%ebp
801034c2:	83 ec 18             	sub    $0x18,%esp
  int tail;

  for (tail = 0; tail < log.lh.n; tail++) {
801034c5:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801034cc:	e9 95 00 00 00       	jmp    80103566 <install_trans+0xab>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
801034d1:	8b 15 94 22 11 80    	mov    0x80112294,%edx
801034d7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801034da:	01 d0                	add    %edx,%eax
801034dc:	83 c0 01             	add    $0x1,%eax
801034df:	89 c2                	mov    %eax,%edx
801034e1:	a1 a4 22 11 80       	mov    0x801122a4,%eax
801034e6:	83 ec 08             	sub    $0x8,%esp
801034e9:	52                   	push   %edx
801034ea:	50                   	push   %eax
801034eb:	e8 cf cc ff ff       	call   801001bf <bread>
801034f0:	83 c4 10             	add    $0x10,%esp
801034f3:	89 45 f0             	mov    %eax,-0x10(%ebp)
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
801034f6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801034f9:	83 c0 10             	add    $0x10,%eax
801034fc:	8b 04 85 6c 22 11 80 	mov    -0x7feedd94(,%eax,4),%eax
80103503:	89 c2                	mov    %eax,%edx
80103505:	a1 a4 22 11 80       	mov    0x801122a4,%eax
8010350a:	83 ec 08             	sub    $0x8,%esp
8010350d:	52                   	push   %edx
8010350e:	50                   	push   %eax
8010350f:	e8 ab cc ff ff       	call   801001bf <bread>
80103514:	83 c4 10             	add    $0x10,%esp
80103517:	89 45 ec             	mov    %eax,-0x14(%ebp)
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
8010351a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010351d:	8d 50 18             	lea    0x18(%eax),%edx
80103520:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103523:	83 c0 18             	add    $0x18,%eax
80103526:	83 ec 04             	sub    $0x4,%esp
80103529:	68 00 02 00 00       	push   $0x200
8010352e:	52                   	push   %edx
8010352f:	50                   	push   %eax
80103530:	e8 5b 20 00 00       	call   80105590 <memmove>
80103535:	83 c4 10             	add    $0x10,%esp
    bwrite(dbuf);  // write dst to disk
80103538:	83 ec 0c             	sub    $0xc,%esp
8010353b:	ff 75 ec             	pushl  -0x14(%ebp)
8010353e:	e8 b9 cc ff ff       	call   801001fc <bwrite>
80103543:	83 c4 10             	add    $0x10,%esp
    brelse(lbuf); 
80103546:	83 ec 0c             	sub    $0xc,%esp
80103549:	ff 75 f0             	pushl  -0x10(%ebp)
8010354c:	e8 ee cc ff ff       	call   8010023f <brelse>
80103551:	83 c4 10             	add    $0x10,%esp
    brelse(dbuf);
80103554:	83 ec 0c             	sub    $0xc,%esp
80103557:	ff 75 ec             	pushl  -0x14(%ebp)
8010355a:	e8 e0 cc ff ff       	call   8010023f <brelse>
8010355f:	83 c4 10             	add    $0x10,%esp
  for (tail = 0; tail < log.lh.n; tail++) {
80103562:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80103566:	a1 a8 22 11 80       	mov    0x801122a8,%eax
8010356b:	39 45 f4             	cmp    %eax,-0xc(%ebp)
8010356e:	0f 8c 5d ff ff ff    	jl     801034d1 <install_trans+0x16>
  }
}
80103574:	90                   	nop
80103575:	90                   	nop
80103576:	c9                   	leave  
80103577:	c3                   	ret    

80103578 <read_head>:

// Read the log header from disk into the in-memory log header
static void
read_head(void)
{
80103578:	f3 0f 1e fb          	endbr32 
8010357c:	55                   	push   %ebp
8010357d:	89 e5                	mov    %esp,%ebp
8010357f:	83 ec 18             	sub    $0x18,%esp
  struct buf *buf = bread(log.dev, log.start);
80103582:	a1 94 22 11 80       	mov    0x80112294,%eax
80103587:	89 c2                	mov    %eax,%edx
80103589:	a1 a4 22 11 80       	mov    0x801122a4,%eax
8010358e:	83 ec 08             	sub    $0x8,%esp
80103591:	52                   	push   %edx
80103592:	50                   	push   %eax
80103593:	e8 27 cc ff ff       	call   801001bf <bread>
80103598:	83 c4 10             	add    $0x10,%esp
8010359b:	89 45 f0             	mov    %eax,-0x10(%ebp)
  struct logheader *lh = (struct logheader *) (buf->data);
8010359e:	8b 45 f0             	mov    -0x10(%ebp),%eax
801035a1:	83 c0 18             	add    $0x18,%eax
801035a4:	89 45 ec             	mov    %eax,-0x14(%ebp)
  int i;
  log.lh.n = lh->n;
801035a7:	8b 45 ec             	mov    -0x14(%ebp),%eax
801035aa:	8b 00                	mov    (%eax),%eax
801035ac:	a3 a8 22 11 80       	mov    %eax,0x801122a8
  for (i = 0; i < log.lh.n; i++) {
801035b1:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801035b8:	eb 1b                	jmp    801035d5 <read_head+0x5d>
    log.lh.block[i] = lh->block[i];
801035ba:	8b 45 ec             	mov    -0x14(%ebp),%eax
801035bd:	8b 55 f4             	mov    -0xc(%ebp),%edx
801035c0:	8b 44 90 04          	mov    0x4(%eax,%edx,4),%eax
801035c4:	8b 55 f4             	mov    -0xc(%ebp),%edx
801035c7:	83 c2 10             	add    $0x10,%edx
801035ca:	89 04 95 6c 22 11 80 	mov    %eax,-0x7feedd94(,%edx,4)
  for (i = 0; i < log.lh.n; i++) {
801035d1:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801035d5:	a1 a8 22 11 80       	mov    0x801122a8,%eax
801035da:	39 45 f4             	cmp    %eax,-0xc(%ebp)
801035dd:	7c db                	jl     801035ba <read_head+0x42>
  }
  brelse(buf);
801035df:	83 ec 0c             	sub    $0xc,%esp
801035e2:	ff 75 f0             	pushl  -0x10(%ebp)
801035e5:	e8 55 cc ff ff       	call   8010023f <brelse>
801035ea:	83 c4 10             	add    $0x10,%esp
}
801035ed:	90                   	nop
801035ee:	c9                   	leave  
801035ef:	c3                   	ret    

801035f0 <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
801035f0:	f3 0f 1e fb          	endbr32 
801035f4:	55                   	push   %ebp
801035f5:	89 e5                	mov    %esp,%ebp
801035f7:	83 ec 18             	sub    $0x18,%esp
  struct buf *buf = bread(log.dev, log.start);
801035fa:	a1 94 22 11 80       	mov    0x80112294,%eax
801035ff:	89 c2                	mov    %eax,%edx
80103601:	a1 a4 22 11 80       	mov    0x801122a4,%eax
80103606:	83 ec 08             	sub    $0x8,%esp
80103609:	52                   	push   %edx
8010360a:	50                   	push   %eax
8010360b:	e8 af cb ff ff       	call   801001bf <bread>
80103610:	83 c4 10             	add    $0x10,%esp
80103613:	89 45 f0             	mov    %eax,-0x10(%ebp)
  struct logheader *hb = (struct logheader *) (buf->data);
80103616:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103619:	83 c0 18             	add    $0x18,%eax
8010361c:	89 45 ec             	mov    %eax,-0x14(%ebp)
  int i;
  hb->n = log.lh.n;
8010361f:	8b 15 a8 22 11 80    	mov    0x801122a8,%edx
80103625:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103628:	89 10                	mov    %edx,(%eax)
  for (i = 0; i < log.lh.n; i++) {
8010362a:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80103631:	eb 1b                	jmp    8010364e <write_head+0x5e>
    hb->block[i] = log.lh.block[i];
80103633:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103636:	83 c0 10             	add    $0x10,%eax
80103639:	8b 0c 85 6c 22 11 80 	mov    -0x7feedd94(,%eax,4),%ecx
80103640:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103643:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103646:	89 4c 90 04          	mov    %ecx,0x4(%eax,%edx,4)
  for (i = 0; i < log.lh.n; i++) {
8010364a:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010364e:	a1 a8 22 11 80       	mov    0x801122a8,%eax
80103653:	39 45 f4             	cmp    %eax,-0xc(%ebp)
80103656:	7c db                	jl     80103633 <write_head+0x43>
  }
  bwrite(buf);
80103658:	83 ec 0c             	sub    $0xc,%esp
8010365b:	ff 75 f0             	pushl  -0x10(%ebp)
8010365e:	e8 99 cb ff ff       	call   801001fc <bwrite>
80103663:	83 c4 10             	add    $0x10,%esp
  brelse(buf);
80103666:	83 ec 0c             	sub    $0xc,%esp
80103669:	ff 75 f0             	pushl  -0x10(%ebp)
8010366c:	e8 ce cb ff ff       	call   8010023f <brelse>
80103671:	83 c4 10             	add    $0x10,%esp
}
80103674:	90                   	nop
80103675:	c9                   	leave  
80103676:	c3                   	ret    

80103677 <recover_from_log>:

static void
recover_from_log(void)
{
80103677:	f3 0f 1e fb          	endbr32 
8010367b:	55                   	push   %ebp
8010367c:	89 e5                	mov    %esp,%ebp
8010367e:	83 ec 08             	sub    $0x8,%esp
  read_head();      
80103681:	e8 f2 fe ff ff       	call   80103578 <read_head>
  install_trans(); // if committed, copy from log to disk
80103686:	e8 30 fe ff ff       	call   801034bb <install_trans>
  log.lh.n = 0;
8010368b:	c7 05 a8 22 11 80 00 	movl   $0x0,0x801122a8
80103692:	00 00 00 
  write_head(); // clear the log
80103695:	e8 56 ff ff ff       	call   801035f0 <write_head>
}
8010369a:	90                   	nop
8010369b:	c9                   	leave  
8010369c:	c3                   	ret    

8010369d <begin_op>:

// called at the start of each FS system call.
void
begin_op(void)
{
8010369d:	f3 0f 1e fb          	endbr32 
801036a1:	55                   	push   %ebp
801036a2:	89 e5                	mov    %esp,%ebp
801036a4:	83 ec 08             	sub    $0x8,%esp
  acquire(&log.lock);
801036a7:	83 ec 0c             	sub    $0xc,%esp
801036aa:	68 60 22 11 80       	push   $0x80112260
801036af:	e8 99 1b 00 00       	call   8010524d <acquire>
801036b4:	83 c4 10             	add    $0x10,%esp
  while(1){
    if(log.committing){
801036b7:	a1 a0 22 11 80       	mov    0x801122a0,%eax
801036bc:	85 c0                	test   %eax,%eax
801036be:	74 17                	je     801036d7 <begin_op+0x3a>
      sleep(&log, &log.lock);
801036c0:	83 ec 08             	sub    $0x8,%esp
801036c3:	68 60 22 11 80       	push   $0x80112260
801036c8:	68 60 22 11 80       	push   $0x80112260
801036cd:	e8 68 18 00 00       	call   80104f3a <sleep>
801036d2:	83 c4 10             	add    $0x10,%esp
801036d5:	eb e0                	jmp    801036b7 <begin_op+0x1a>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGSIZE){
801036d7:	8b 0d a8 22 11 80    	mov    0x801122a8,%ecx
801036dd:	a1 9c 22 11 80       	mov    0x8011229c,%eax
801036e2:	8d 50 01             	lea    0x1(%eax),%edx
801036e5:	89 d0                	mov    %edx,%eax
801036e7:	c1 e0 02             	shl    $0x2,%eax
801036ea:	01 d0                	add    %edx,%eax
801036ec:	01 c0                	add    %eax,%eax
801036ee:	01 c8                	add    %ecx,%eax
801036f0:	83 f8 1e             	cmp    $0x1e,%eax
801036f3:	7e 17                	jle    8010370c <begin_op+0x6f>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
801036f5:	83 ec 08             	sub    $0x8,%esp
801036f8:	68 60 22 11 80       	push   $0x80112260
801036fd:	68 60 22 11 80       	push   $0x80112260
80103702:	e8 33 18 00 00       	call   80104f3a <sleep>
80103707:	83 c4 10             	add    $0x10,%esp
8010370a:	eb ab                	jmp    801036b7 <begin_op+0x1a>
    } else {
      log.outstanding += 1;
8010370c:	a1 9c 22 11 80       	mov    0x8011229c,%eax
80103711:	83 c0 01             	add    $0x1,%eax
80103714:	a3 9c 22 11 80       	mov    %eax,0x8011229c
      release(&log.lock);
80103719:	83 ec 0c             	sub    $0xc,%esp
8010371c:	68 60 22 11 80       	push   $0x80112260
80103721:	e8 92 1b 00 00       	call   801052b8 <release>
80103726:	83 c4 10             	add    $0x10,%esp
      break;
80103729:	90                   	nop
    }
  }
}
8010372a:	90                   	nop
8010372b:	c9                   	leave  
8010372c:	c3                   	ret    

8010372d <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
8010372d:	f3 0f 1e fb          	endbr32 
80103731:	55                   	push   %ebp
80103732:	89 e5                	mov    %esp,%ebp
80103734:	83 ec 18             	sub    $0x18,%esp
  int do_commit = 0;
80103737:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)

  acquire(&log.lock);
8010373e:	83 ec 0c             	sub    $0xc,%esp
80103741:	68 60 22 11 80       	push   $0x80112260
80103746:	e8 02 1b 00 00       	call   8010524d <acquire>
8010374b:	83 c4 10             	add    $0x10,%esp
  log.outstanding -= 1;
8010374e:	a1 9c 22 11 80       	mov    0x8011229c,%eax
80103753:	83 e8 01             	sub    $0x1,%eax
80103756:	a3 9c 22 11 80       	mov    %eax,0x8011229c
  if(log.committing)
8010375b:	a1 a0 22 11 80       	mov    0x801122a0,%eax
80103760:	85 c0                	test   %eax,%eax
80103762:	74 0d                	je     80103771 <end_op+0x44>
    panic("log.committing");
80103764:	83 ec 0c             	sub    $0xc,%esp
80103767:	68 0c 8b 10 80       	push   $0x80108b0c
8010376c:	e8 26 ce ff ff       	call   80100597 <panic>
  if(log.outstanding == 0){
80103771:	a1 9c 22 11 80       	mov    0x8011229c,%eax
80103776:	85 c0                	test   %eax,%eax
80103778:	75 13                	jne    8010378d <end_op+0x60>
    do_commit = 1;
8010377a:	c7 45 f4 01 00 00 00 	movl   $0x1,-0xc(%ebp)
    log.committing = 1;
80103781:	c7 05 a0 22 11 80 01 	movl   $0x1,0x801122a0
80103788:	00 00 00 
8010378b:	eb 10                	jmp    8010379d <end_op+0x70>
  } else {
    // begin_op() may be waiting for log space.
    wakeup(&log);
8010378d:	83 ec 0c             	sub    $0xc,%esp
80103790:	68 60 22 11 80       	push   $0x80112260
80103795:	e8 94 18 00 00       	call   8010502e <wakeup>
8010379a:	83 c4 10             	add    $0x10,%esp
  }
  release(&log.lock);
8010379d:	83 ec 0c             	sub    $0xc,%esp
801037a0:	68 60 22 11 80       	push   $0x80112260
801037a5:	e8 0e 1b 00 00       	call   801052b8 <release>
801037aa:	83 c4 10             	add    $0x10,%esp

  if(do_commit){
801037ad:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801037b1:	74 3f                	je     801037f2 <end_op+0xc5>
    // call commit w/o holding locks, since not allowed
    // to sleep with locks.
    commit();
801037b3:	e8 fa 00 00 00       	call   801038b2 <commit>
    acquire(&log.lock);
801037b8:	83 ec 0c             	sub    $0xc,%esp
801037bb:	68 60 22 11 80       	push   $0x80112260
801037c0:	e8 88 1a 00 00       	call   8010524d <acquire>
801037c5:	83 c4 10             	add    $0x10,%esp
    log.committing = 0;
801037c8:	c7 05 a0 22 11 80 00 	movl   $0x0,0x801122a0
801037cf:	00 00 00 
    wakeup(&log);
801037d2:	83 ec 0c             	sub    $0xc,%esp
801037d5:	68 60 22 11 80       	push   $0x80112260
801037da:	e8 4f 18 00 00       	call   8010502e <wakeup>
801037df:	83 c4 10             	add    $0x10,%esp
    release(&log.lock);
801037e2:	83 ec 0c             	sub    $0xc,%esp
801037e5:	68 60 22 11 80       	push   $0x80112260
801037ea:	e8 c9 1a 00 00       	call   801052b8 <release>
801037ef:	83 c4 10             	add    $0x10,%esp
  }
}
801037f2:	90                   	nop
801037f3:	c9                   	leave  
801037f4:	c3                   	ret    

801037f5 <write_log>:

// Copy modified blocks from cache to log.
static void 
write_log(void)
{
801037f5:	f3 0f 1e fb          	endbr32 
801037f9:	55                   	push   %ebp
801037fa:	89 e5                	mov    %esp,%ebp
801037fc:	83 ec 18             	sub    $0x18,%esp
  int tail;

  for (tail = 0; tail < log.lh.n; tail++) {
801037ff:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80103806:	e9 95 00 00 00       	jmp    801038a0 <write_log+0xab>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
8010380b:	8b 15 94 22 11 80    	mov    0x80112294,%edx
80103811:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103814:	01 d0                	add    %edx,%eax
80103816:	83 c0 01             	add    $0x1,%eax
80103819:	89 c2                	mov    %eax,%edx
8010381b:	a1 a4 22 11 80       	mov    0x801122a4,%eax
80103820:	83 ec 08             	sub    $0x8,%esp
80103823:	52                   	push   %edx
80103824:	50                   	push   %eax
80103825:	e8 95 c9 ff ff       	call   801001bf <bread>
8010382a:	83 c4 10             	add    $0x10,%esp
8010382d:	89 45 f0             	mov    %eax,-0x10(%ebp)
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
80103830:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103833:	83 c0 10             	add    $0x10,%eax
80103836:	8b 04 85 6c 22 11 80 	mov    -0x7feedd94(,%eax,4),%eax
8010383d:	89 c2                	mov    %eax,%edx
8010383f:	a1 a4 22 11 80       	mov    0x801122a4,%eax
80103844:	83 ec 08             	sub    $0x8,%esp
80103847:	52                   	push   %edx
80103848:	50                   	push   %eax
80103849:	e8 71 c9 ff ff       	call   801001bf <bread>
8010384e:	83 c4 10             	add    $0x10,%esp
80103851:	89 45 ec             	mov    %eax,-0x14(%ebp)
    memmove(to->data, from->data, BSIZE);
80103854:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103857:	8d 50 18             	lea    0x18(%eax),%edx
8010385a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010385d:	83 c0 18             	add    $0x18,%eax
80103860:	83 ec 04             	sub    $0x4,%esp
80103863:	68 00 02 00 00       	push   $0x200
80103868:	52                   	push   %edx
80103869:	50                   	push   %eax
8010386a:	e8 21 1d 00 00       	call   80105590 <memmove>
8010386f:	83 c4 10             	add    $0x10,%esp
    bwrite(to);  // write the log
80103872:	83 ec 0c             	sub    $0xc,%esp
80103875:	ff 75 f0             	pushl  -0x10(%ebp)
80103878:	e8 7f c9 ff ff       	call   801001fc <bwrite>
8010387d:	83 c4 10             	add    $0x10,%esp
    brelse(from); 
80103880:	83 ec 0c             	sub    $0xc,%esp
80103883:	ff 75 ec             	pushl  -0x14(%ebp)
80103886:	e8 b4 c9 ff ff       	call   8010023f <brelse>
8010388b:	83 c4 10             	add    $0x10,%esp
    brelse(to);
8010388e:	83 ec 0c             	sub    $0xc,%esp
80103891:	ff 75 f0             	pushl  -0x10(%ebp)
80103894:	e8 a6 c9 ff ff       	call   8010023f <brelse>
80103899:	83 c4 10             	add    $0x10,%esp
  for (tail = 0; tail < log.lh.n; tail++) {
8010389c:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801038a0:	a1 a8 22 11 80       	mov    0x801122a8,%eax
801038a5:	39 45 f4             	cmp    %eax,-0xc(%ebp)
801038a8:	0f 8c 5d ff ff ff    	jl     8010380b <write_log+0x16>
  }
}
801038ae:	90                   	nop
801038af:	90                   	nop
801038b0:	c9                   	leave  
801038b1:	c3                   	ret    

801038b2 <commit>:

static void
commit()
{
801038b2:	f3 0f 1e fb          	endbr32 
801038b6:	55                   	push   %ebp
801038b7:	89 e5                	mov    %esp,%ebp
801038b9:	83 ec 08             	sub    $0x8,%esp
  if (log.lh.n > 0) {
801038bc:	a1 a8 22 11 80       	mov    0x801122a8,%eax
801038c1:	85 c0                	test   %eax,%eax
801038c3:	7e 1e                	jle    801038e3 <commit+0x31>
    write_log();     // Write modified blocks from cache to log
801038c5:	e8 2b ff ff ff       	call   801037f5 <write_log>
    write_head();    // Write header to disk -- the real commit
801038ca:	e8 21 fd ff ff       	call   801035f0 <write_head>
    install_trans(); // Now install writes to home locations
801038cf:	e8 e7 fb ff ff       	call   801034bb <install_trans>
    log.lh.n = 0; 
801038d4:	c7 05 a8 22 11 80 00 	movl   $0x0,0x801122a8
801038db:	00 00 00 
    write_head();    // Erase the transaction from the log
801038de:	e8 0d fd ff ff       	call   801035f0 <write_head>
  }
}
801038e3:	90                   	nop
801038e4:	c9                   	leave  
801038e5:	c3                   	ret    

801038e6 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
801038e6:	f3 0f 1e fb          	endbr32 
801038ea:	55                   	push   %ebp
801038eb:	89 e5                	mov    %esp,%ebp
801038ed:	83 ec 18             	sub    $0x18,%esp
  int i;

  if (log.lh.n >= LOGSIZE || log.lh.n >= log.size - 1)
801038f0:	a1 a8 22 11 80       	mov    0x801122a8,%eax
801038f5:	83 f8 1d             	cmp    $0x1d,%eax
801038f8:	7f 12                	jg     8010390c <log_write+0x26>
801038fa:	a1 a8 22 11 80       	mov    0x801122a8,%eax
801038ff:	8b 15 98 22 11 80    	mov    0x80112298,%edx
80103905:	83 ea 01             	sub    $0x1,%edx
80103908:	39 d0                	cmp    %edx,%eax
8010390a:	7c 0d                	jl     80103919 <log_write+0x33>
    panic("too big a transaction");
8010390c:	83 ec 0c             	sub    $0xc,%esp
8010390f:	68 1b 8b 10 80       	push   $0x80108b1b
80103914:	e8 7e cc ff ff       	call   80100597 <panic>
  if (log.outstanding < 1)
80103919:	a1 9c 22 11 80       	mov    0x8011229c,%eax
8010391e:	85 c0                	test   %eax,%eax
80103920:	7f 0d                	jg     8010392f <log_write+0x49>
    panic("log_write outside of trans");
80103922:	83 ec 0c             	sub    $0xc,%esp
80103925:	68 31 8b 10 80       	push   $0x80108b31
8010392a:	e8 68 cc ff ff       	call   80100597 <panic>

  acquire(&log.lock);
8010392f:	83 ec 0c             	sub    $0xc,%esp
80103932:	68 60 22 11 80       	push   $0x80112260
80103937:	e8 11 19 00 00       	call   8010524d <acquire>
8010393c:	83 c4 10             	add    $0x10,%esp
  for (i = 0; i < log.lh.n; i++) {
8010393f:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80103946:	eb 1d                	jmp    80103965 <log_write+0x7f>
    if (log.lh.block[i] == b->blockno)   // log absorbtion
80103948:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010394b:	83 c0 10             	add    $0x10,%eax
8010394e:	8b 04 85 6c 22 11 80 	mov    -0x7feedd94(,%eax,4),%eax
80103955:	89 c2                	mov    %eax,%edx
80103957:	8b 45 08             	mov    0x8(%ebp),%eax
8010395a:	8b 40 08             	mov    0x8(%eax),%eax
8010395d:	39 c2                	cmp    %eax,%edx
8010395f:	74 10                	je     80103971 <log_write+0x8b>
  for (i = 0; i < log.lh.n; i++) {
80103961:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80103965:	a1 a8 22 11 80       	mov    0x801122a8,%eax
8010396a:	39 45 f4             	cmp    %eax,-0xc(%ebp)
8010396d:	7c d9                	jl     80103948 <log_write+0x62>
8010396f:	eb 01                	jmp    80103972 <log_write+0x8c>
      break;
80103971:	90                   	nop
  }
  log.lh.block[i] = b->blockno;
80103972:	8b 45 08             	mov    0x8(%ebp),%eax
80103975:	8b 40 08             	mov    0x8(%eax),%eax
80103978:	89 c2                	mov    %eax,%edx
8010397a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010397d:	83 c0 10             	add    $0x10,%eax
80103980:	89 14 85 6c 22 11 80 	mov    %edx,-0x7feedd94(,%eax,4)
  if (i == log.lh.n)
80103987:	a1 a8 22 11 80       	mov    0x801122a8,%eax
8010398c:	39 45 f4             	cmp    %eax,-0xc(%ebp)
8010398f:	75 0d                	jne    8010399e <log_write+0xb8>
    log.lh.n++;
80103991:	a1 a8 22 11 80       	mov    0x801122a8,%eax
80103996:	83 c0 01             	add    $0x1,%eax
80103999:	a3 a8 22 11 80       	mov    %eax,0x801122a8
  b->flags |= B_DIRTY; // prevent eviction
8010399e:	8b 45 08             	mov    0x8(%ebp),%eax
801039a1:	8b 00                	mov    (%eax),%eax
801039a3:	83 c8 04             	or     $0x4,%eax
801039a6:	89 c2                	mov    %eax,%edx
801039a8:	8b 45 08             	mov    0x8(%ebp),%eax
801039ab:	89 10                	mov    %edx,(%eax)
  release(&log.lock);
801039ad:	83 ec 0c             	sub    $0xc,%esp
801039b0:	68 60 22 11 80       	push   $0x80112260
801039b5:	e8 fe 18 00 00       	call   801052b8 <release>
801039ba:	83 c4 10             	add    $0x10,%esp
}
801039bd:	90                   	nop
801039be:	c9                   	leave  
801039bf:	c3                   	ret    

801039c0 <v2p>:
801039c0:	55                   	push   %ebp
801039c1:	89 e5                	mov    %esp,%ebp
801039c3:	8b 45 08             	mov    0x8(%ebp),%eax
801039c6:	05 00 00 00 80       	add    $0x80000000,%eax
801039cb:	5d                   	pop    %ebp
801039cc:	c3                   	ret    

801039cd <p2v>:
static inline void *p2v(uint a) { return (void *) ((a) + KERNBASE); }
801039cd:	55                   	push   %ebp
801039ce:	89 e5                	mov    %esp,%ebp
801039d0:	8b 45 08             	mov    0x8(%ebp),%eax
801039d3:	05 00 00 00 80       	add    $0x80000000,%eax
801039d8:	5d                   	pop    %ebp
801039d9:	c3                   	ret    

801039da <xchg>:
  asm volatile("sti");
}

static inline uint
xchg(volatile uint *addr, uint newval)
{
801039da:	55                   	push   %ebp
801039db:	89 e5                	mov    %esp,%ebp
801039dd:	83 ec 10             	sub    $0x10,%esp
  uint result;
  
  // The + in "+m" denotes a read-modify-write operand.
  asm volatile("lock; xchgl %0, %1" :
801039e0:	8b 55 08             	mov    0x8(%ebp),%edx
801039e3:	8b 45 0c             	mov    0xc(%ebp),%eax
801039e6:	8b 4d 08             	mov    0x8(%ebp),%ecx
801039e9:	f0 87 02             	lock xchg %eax,(%edx)
801039ec:	89 45 fc             	mov    %eax,-0x4(%ebp)
               "+m" (*addr), "=a" (result) :
               "1" (newval) :
               "cc");
  return result;
801039ef:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
801039f2:	c9                   	leave  
801039f3:	c3                   	ret    

801039f4 <main>:
// Bootstrap processor starts running C code here.
// Allocate a real stack and switch to it, first
// doing some setup required for memory allocator to work.
int
main(void)
{
801039f4:	f3 0f 1e fb          	endbr32 
801039f8:	8d 4c 24 04          	lea    0x4(%esp),%ecx
801039fc:	83 e4 f0             	and    $0xfffffff0,%esp
801039ff:	ff 71 fc             	pushl  -0x4(%ecx)
80103a02:	55                   	push   %ebp
80103a03:	89 e5                	mov    %esp,%ebp
80103a05:	51                   	push   %ecx
80103a06:	83 ec 04             	sub    $0x4,%esp
  kinit1(end, P2V(4*1024*1024)); // phys page allocator
80103a09:	83 ec 08             	sub    $0x8,%esp
80103a0c:	68 00 00 40 80       	push   $0x80400000
80103a11:	68 3c 51 11 80       	push   $0x8011513c
80103a16:	e8 14 f2 ff ff       	call   80102c2f <kinit1>
80103a1b:	83 c4 10             	add    $0x10,%esp
  kvmalloc();      // kernel page table
80103a1e:	e8 cb 46 00 00       	call   801080ee <kvmalloc>
  mpinit();        // collect info about this machine
80103a23:	e8 77 04 00 00       	call   80103e9f <mpinit>
  lapicinit();
80103a28:	e8 a4 f5 ff ff       	call   80102fd1 <lapicinit>
  seginit();       // set up segments
80103a2d:	e8 55 40 00 00       	call   80107a87 <seginit>
  cprintf("\ncpu%d: starting xv6\n\n", cpu->id);
80103a32:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80103a38:	0f b6 00             	movzbl (%eax),%eax
80103a3b:	0f b6 c0             	movzbl %al,%eax
80103a3e:	83 ec 08             	sub    $0x8,%esp
80103a41:	50                   	push   %eax
80103a42:	68 4c 8b 10 80       	push   $0x80108b4c
80103a47:	e8 92 c9 ff ff       	call   801003de <cprintf>
80103a4c:	83 c4 10             	add    $0x10,%esp
  picinit();       // interrupt controller
80103a4f:	e8 d3 06 00 00       	call   80104127 <picinit>
  ioapicinit();    // another interrupt controller
80103a54:	e8 c3 f0 ff ff       	call   80102b1c <ioapicinit>
  consoleinit();   // I/O devices & their interrupts
80103a59:	e8 1a d1 ff ff       	call   80100b78 <consoleinit>
  uartinit();      // serial port
80103a5e:	e8 70 33 00 00       	call   80106dd3 <uartinit>
  pinit();         // process table
80103a63:	e8 d7 0b 00 00       	call   8010463f <pinit>
  tvinit();        // trap vectors
80103a68:	e8 20 2f 00 00       	call   8010698d <tvinit>
  binit();         // buffer cache
80103a6d:	e8 c2 c5 ff ff       	call   80100034 <binit>
  fileinit();      // file table
80103a72:	e8 65 d5 ff ff       	call   80100fdc <fileinit>
  ideinit();       // disk
80103a77:	e8 90 ec ff ff       	call   8010270c <ideinit>
  if(!ismp)
80103a7c:	a1 44 23 11 80       	mov    0x80112344,%eax
80103a81:	85 c0                	test   %eax,%eax
80103a83:	75 05                	jne    80103a8a <main+0x96>
    timerinit();   // uniprocessor timer
80103a85:	e8 5c 2e 00 00       	call   801068e6 <timerinit>
  startothers();   // start other processors
80103a8a:	e8 a4 00 00 00       	call   80103b33 <startothers>
  kinit2(P2V(4*1024*1024), P2V(PHYSTOP)); // must come after startothers()
80103a8f:	83 ec 08             	sub    $0x8,%esp
80103a92:	68 00 00 00 8e       	push   $0x8e000000
80103a97:	68 00 00 40 80       	push   $0x80400000
80103a9c:	e8 cb f1 ff ff       	call   80102c6c <kinit2>
80103aa1:	83 c4 10             	add    $0x10,%esp
  userinit();      // first user process
80103aa4:	e8 c4 0c 00 00       	call   8010476d <userinit>
  // Finish setting up this processor in mpmain.
  mpmain();
80103aa9:	e8 1e 00 00 00       	call   80103acc <mpmain>

80103aae <mpenter>:
}

// Other CPUs jump here from entryother.S.
static void
mpenter(void)
{
80103aae:	f3 0f 1e fb          	endbr32 
80103ab2:	55                   	push   %ebp
80103ab3:	89 e5                	mov    %esp,%ebp
80103ab5:	83 ec 08             	sub    $0x8,%esp
  switchkvm(); 
80103ab8:	e8 4d 46 00 00       	call   8010810a <switchkvm>
  seginit();
80103abd:	e8 c5 3f 00 00       	call   80107a87 <seginit>
  lapicinit();
80103ac2:	e8 0a f5 ff ff       	call   80102fd1 <lapicinit>
  mpmain();
80103ac7:	e8 00 00 00 00       	call   80103acc <mpmain>

80103acc <mpmain>:
}

// Common CPU setup code.
static void
mpmain(void)
{
80103acc:	f3 0f 1e fb          	endbr32 
80103ad0:	55                   	push   %ebp
80103ad1:	89 e5                	mov    %esp,%ebp
80103ad3:	83 ec 08             	sub    $0x8,%esp
  cprintf("cpu%d: starting\n", cpu->id);
80103ad6:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80103adc:	0f b6 00             	movzbl (%eax),%eax
80103adf:	0f b6 c0             	movzbl %al,%eax
80103ae2:	83 ec 08             	sub    $0x8,%esp
80103ae5:	50                   	push   %eax
80103ae6:	68 63 8b 10 80       	push   $0x80108b63
80103aeb:	e8 ee c8 ff ff       	call   801003de <cprintf>
80103af0:	83 c4 10             	add    $0x10,%esp
  if (cpu->id == 1) {
80103af3:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80103af9:	0f b6 00             	movzbl (%eax),%eax
80103afc:	3c 01                	cmp    $0x1,%al
80103afe:	75 10                	jne    80103b10 <mpmain+0x44>
      cprintf("CPS3250 proj1 printing in kernel space\n");
80103b00:	83 ec 0c             	sub    $0xc,%esp
80103b03:	68 74 8b 10 80       	push   $0x80108b74
80103b08:	e8 d1 c8 ff ff       	call   801003de <cprintf>
80103b0d:	83 c4 10             	add    $0x10,%esp
  }
  idtinit();       // load idt register
80103b10:	e8 f2 2f 00 00       	call   80106b07 <idtinit>
  xchg(&cpu->started, 1); // tell startothers() we're up
80103b15:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80103b1b:	05 a8 00 00 00       	add    $0xa8,%eax
80103b20:	83 ec 08             	sub    $0x8,%esp
80103b23:	6a 01                	push   $0x1
80103b25:	50                   	push   %eax
80103b26:	e8 af fe ff ff       	call   801039da <xchg>
80103b2b:	83 c4 10             	add    $0x10,%esp
  scheduler();     // start running processes
80103b2e:	e8 f1 11 00 00       	call   80104d24 <scheduler>

80103b33 <startothers>:
pde_t entrypgdir[];  // For entry.S

// Start the non-boot (AP) processors.
static void
startothers(void)
{
80103b33:	f3 0f 1e fb          	endbr32 
80103b37:	55                   	push   %ebp
80103b38:	89 e5                	mov    %esp,%ebp
80103b3a:	83 ec 18             	sub    $0x18,%esp
  char *stack;

  // Write entry code to unused memory at 0x7000.
  // The linker has placed the image of entryother.S in
  // _binary_entryother_start.
  code = p2v(0x7000);
80103b3d:	68 00 70 00 00       	push   $0x7000
80103b42:	e8 86 fe ff ff       	call   801039cd <p2v>
80103b47:	83 c4 04             	add    $0x4,%esp
80103b4a:	89 45 f0             	mov    %eax,-0x10(%ebp)
  memmove(code, _binary_entryother_start, (uint)_binary_entryother_size);
80103b4d:	b8 8a 00 00 00       	mov    $0x8a,%eax
80103b52:	83 ec 04             	sub    $0x4,%esp
80103b55:	50                   	push   %eax
80103b56:	68 0c b5 10 80       	push   $0x8010b50c
80103b5b:	ff 75 f0             	pushl  -0x10(%ebp)
80103b5e:	e8 2d 1a 00 00       	call   80105590 <memmove>
80103b63:	83 c4 10             	add    $0x10,%esp

  for(c = cpus; c < cpus+ncpu; c++){
80103b66:	c7 45 f4 60 23 11 80 	movl   $0x80112360,-0xc(%ebp)
80103b6d:	e9 8e 00 00 00       	jmp    80103c00 <startothers+0xcd>
    if(c == cpus+cpunum())  // We've started already.
80103b72:	e8 7d f5 ff ff       	call   801030f4 <cpunum>
80103b77:	69 c0 bc 00 00 00    	imul   $0xbc,%eax,%eax
80103b7d:	05 60 23 11 80       	add    $0x80112360,%eax
80103b82:	39 45 f4             	cmp    %eax,-0xc(%ebp)
80103b85:	74 71                	je     80103bf8 <startothers+0xc5>
      continue;

    // Tell entryother.S what stack to use, where to enter, and what 
    // pgdir to use. We cannot use kpgdir yet, because the AP processor
    // is running in low  memory, so we use entrypgdir for the APs too.
    stack = kalloc();
80103b87:	e8 eb f1 ff ff       	call   80102d77 <kalloc>
80103b8c:	89 45 ec             	mov    %eax,-0x14(%ebp)
    *(void**)(code-4) = stack + KSTACKSIZE;
80103b8f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103b92:	83 e8 04             	sub    $0x4,%eax
80103b95:	8b 55 ec             	mov    -0x14(%ebp),%edx
80103b98:	81 c2 00 10 00 00    	add    $0x1000,%edx
80103b9e:	89 10                	mov    %edx,(%eax)
    *(void**)(code-8) = mpenter;
80103ba0:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103ba3:	83 e8 08             	sub    $0x8,%eax
80103ba6:	c7 00 ae 3a 10 80    	movl   $0x80103aae,(%eax)
    *(int**)(code-12) = (void *) v2p(entrypgdir);
80103bac:	83 ec 0c             	sub    $0xc,%esp
80103baf:	68 00 a0 10 80       	push   $0x8010a000
80103bb4:	e8 07 fe ff ff       	call   801039c0 <v2p>
80103bb9:	83 c4 10             	add    $0x10,%esp
80103bbc:	8b 55 f0             	mov    -0x10(%ebp),%edx
80103bbf:	83 ea 0c             	sub    $0xc,%edx
80103bc2:	89 02                	mov    %eax,(%edx)

    lapicstartap(c->id, v2p(code));
80103bc4:	83 ec 0c             	sub    $0xc,%esp
80103bc7:	ff 75 f0             	pushl  -0x10(%ebp)
80103bca:	e8 f1 fd ff ff       	call   801039c0 <v2p>
80103bcf:	83 c4 10             	add    $0x10,%esp
80103bd2:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103bd5:	0f b6 12             	movzbl (%edx),%edx
80103bd8:	0f b6 d2             	movzbl %dl,%edx
80103bdb:	83 ec 08             	sub    $0x8,%esp
80103bde:	50                   	push   %eax
80103bdf:	52                   	push   %edx
80103be0:	e8 95 f5 ff ff       	call   8010317a <lapicstartap>
80103be5:	83 c4 10             	add    $0x10,%esp

    // wait for cpu to finish mpmain()
    while(c->started == 0)
80103be8:	90                   	nop
80103be9:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103bec:	8b 80 a8 00 00 00    	mov    0xa8(%eax),%eax
80103bf2:	85 c0                	test   %eax,%eax
80103bf4:	74 f3                	je     80103be9 <startothers+0xb6>
80103bf6:	eb 01                	jmp    80103bf9 <startothers+0xc6>
      continue;
80103bf8:	90                   	nop
  for(c = cpus; c < cpus+ncpu; c++){
80103bf9:	81 45 f4 bc 00 00 00 	addl   $0xbc,-0xc(%ebp)
80103c00:	a1 40 29 11 80       	mov    0x80112940,%eax
80103c05:	69 c0 bc 00 00 00    	imul   $0xbc,%eax,%eax
80103c0b:	05 60 23 11 80       	add    $0x80112360,%eax
80103c10:	39 45 f4             	cmp    %eax,-0xc(%ebp)
80103c13:	0f 82 59 ff ff ff    	jb     80103b72 <startothers+0x3f>
      ;
  }
}
80103c19:	90                   	nop
80103c1a:	90                   	nop
80103c1b:	c9                   	leave  
80103c1c:	c3                   	ret    

80103c1d <p2v>:
80103c1d:	55                   	push   %ebp
80103c1e:	89 e5                	mov    %esp,%ebp
80103c20:	8b 45 08             	mov    0x8(%ebp),%eax
80103c23:	05 00 00 00 80       	add    $0x80000000,%eax
80103c28:	5d                   	pop    %ebp
80103c29:	c3                   	ret    

80103c2a <inb>:
{
80103c2a:	55                   	push   %ebp
80103c2b:	89 e5                	mov    %esp,%ebp
80103c2d:	83 ec 14             	sub    $0x14,%esp
80103c30:	8b 45 08             	mov    0x8(%ebp),%eax
80103c33:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80103c37:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
80103c3b:	89 c2                	mov    %eax,%edx
80103c3d:	ec                   	in     (%dx),%al
80103c3e:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80103c41:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
80103c45:	c9                   	leave  
80103c46:	c3                   	ret    

80103c47 <outb>:
{
80103c47:	55                   	push   %ebp
80103c48:	89 e5                	mov    %esp,%ebp
80103c4a:	83 ec 08             	sub    $0x8,%esp
80103c4d:	8b 45 08             	mov    0x8(%ebp),%eax
80103c50:	8b 55 0c             	mov    0xc(%ebp),%edx
80103c53:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
80103c57:	89 d0                	mov    %edx,%eax
80103c59:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80103c5c:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
80103c60:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
80103c64:	ee                   	out    %al,(%dx)
}
80103c65:	90                   	nop
80103c66:	c9                   	leave  
80103c67:	c3                   	ret    

80103c68 <mpbcpu>:
int ncpu;
uchar ioapicid;

int
mpbcpu(void)
{
80103c68:	f3 0f 1e fb          	endbr32 
80103c6c:	55                   	push   %ebp
80103c6d:	89 e5                	mov    %esp,%ebp
  return bcpu-cpus;
80103c6f:	a1 44 b6 10 80       	mov    0x8010b644,%eax
80103c74:	2d 60 23 11 80       	sub    $0x80112360,%eax
80103c79:	c1 f8 02             	sar    $0x2,%eax
80103c7c:	69 c0 cf 46 7d 67    	imul   $0x677d46cf,%eax,%eax
}
80103c82:	5d                   	pop    %ebp
80103c83:	c3                   	ret    

80103c84 <sum>:

static uchar
sum(uchar *addr, int len)
{
80103c84:	f3 0f 1e fb          	endbr32 
80103c88:	55                   	push   %ebp
80103c89:	89 e5                	mov    %esp,%ebp
80103c8b:	83 ec 10             	sub    $0x10,%esp
  int i, sum;
  
  sum = 0;
80103c8e:	c7 45 f8 00 00 00 00 	movl   $0x0,-0x8(%ebp)
  for(i=0; i<len; i++)
80103c95:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
80103c9c:	eb 15                	jmp    80103cb3 <sum+0x2f>
    sum += addr[i];
80103c9e:	8b 55 fc             	mov    -0x4(%ebp),%edx
80103ca1:	8b 45 08             	mov    0x8(%ebp),%eax
80103ca4:	01 d0                	add    %edx,%eax
80103ca6:	0f b6 00             	movzbl (%eax),%eax
80103ca9:	0f b6 c0             	movzbl %al,%eax
80103cac:	01 45 f8             	add    %eax,-0x8(%ebp)
  for(i=0; i<len; i++)
80103caf:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
80103cb3:	8b 45 fc             	mov    -0x4(%ebp),%eax
80103cb6:	3b 45 0c             	cmp    0xc(%ebp),%eax
80103cb9:	7c e3                	jl     80103c9e <sum+0x1a>
  return sum;
80103cbb:	8b 45 f8             	mov    -0x8(%ebp),%eax
}
80103cbe:	c9                   	leave  
80103cbf:	c3                   	ret    

80103cc0 <mpsearch1>:

// Look for an MP structure in the len bytes at addr.
static struct mp*
mpsearch1(uint a, int len)
{
80103cc0:	f3 0f 1e fb          	endbr32 
80103cc4:	55                   	push   %ebp
80103cc5:	89 e5                	mov    %esp,%ebp
80103cc7:	83 ec 18             	sub    $0x18,%esp
  uchar *e, *p, *addr;

  addr = p2v(a);
80103cca:	ff 75 08             	pushl  0x8(%ebp)
80103ccd:	e8 4b ff ff ff       	call   80103c1d <p2v>
80103cd2:	83 c4 04             	add    $0x4,%esp
80103cd5:	89 45 f0             	mov    %eax,-0x10(%ebp)
  e = addr+len;
80103cd8:	8b 55 0c             	mov    0xc(%ebp),%edx
80103cdb:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103cde:	01 d0                	add    %edx,%eax
80103ce0:	89 45 ec             	mov    %eax,-0x14(%ebp)
  for(p = addr; p < e; p += sizeof(struct mp))
80103ce3:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103ce6:	89 45 f4             	mov    %eax,-0xc(%ebp)
80103ce9:	eb 36                	jmp    80103d21 <mpsearch1+0x61>
    if(memcmp(p, "_MP_", 4) == 0 && sum(p, sizeof(struct mp)) == 0)
80103ceb:	83 ec 04             	sub    $0x4,%esp
80103cee:	6a 04                	push   $0x4
80103cf0:	68 9c 8b 10 80       	push   $0x80108b9c
80103cf5:	ff 75 f4             	pushl  -0xc(%ebp)
80103cf8:	e8 37 18 00 00       	call   80105534 <memcmp>
80103cfd:	83 c4 10             	add    $0x10,%esp
80103d00:	85 c0                	test   %eax,%eax
80103d02:	75 19                	jne    80103d1d <mpsearch1+0x5d>
80103d04:	83 ec 08             	sub    $0x8,%esp
80103d07:	6a 10                	push   $0x10
80103d09:	ff 75 f4             	pushl  -0xc(%ebp)
80103d0c:	e8 73 ff ff ff       	call   80103c84 <sum>
80103d11:	83 c4 10             	add    $0x10,%esp
80103d14:	84 c0                	test   %al,%al
80103d16:	75 05                	jne    80103d1d <mpsearch1+0x5d>
      return (struct mp*)p;
80103d18:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103d1b:	eb 11                	jmp    80103d2e <mpsearch1+0x6e>
  for(p = addr; p < e; p += sizeof(struct mp))
80103d1d:	83 45 f4 10          	addl   $0x10,-0xc(%ebp)
80103d21:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103d24:	3b 45 ec             	cmp    -0x14(%ebp),%eax
80103d27:	72 c2                	jb     80103ceb <mpsearch1+0x2b>
  return 0;
80103d29:	b8 00 00 00 00       	mov    $0x0,%eax
}
80103d2e:	c9                   	leave  
80103d2f:	c3                   	ret    

80103d30 <mpsearch>:
// 1) in the first KB of the EBDA;
// 2) in the last KB of system base memory;
// 3) in the BIOS ROM between 0xE0000 and 0xFFFFF.
static struct mp*
mpsearch(void)
{
80103d30:	f3 0f 1e fb          	endbr32 
80103d34:	55                   	push   %ebp
80103d35:	89 e5                	mov    %esp,%ebp
80103d37:	83 ec 18             	sub    $0x18,%esp
  uchar *bda;
  uint p;
  struct mp *mp;

  bda = (uchar *) P2V(0x400);
80103d3a:	c7 45 f4 00 04 00 80 	movl   $0x80000400,-0xc(%ebp)
  if((p = ((bda[0x0F]<<8)| bda[0x0E]) << 4)){
80103d41:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103d44:	83 c0 0f             	add    $0xf,%eax
80103d47:	0f b6 00             	movzbl (%eax),%eax
80103d4a:	0f b6 c0             	movzbl %al,%eax
80103d4d:	c1 e0 08             	shl    $0x8,%eax
80103d50:	89 c2                	mov    %eax,%edx
80103d52:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103d55:	83 c0 0e             	add    $0xe,%eax
80103d58:	0f b6 00             	movzbl (%eax),%eax
80103d5b:	0f b6 c0             	movzbl %al,%eax
80103d5e:	09 d0                	or     %edx,%eax
80103d60:	c1 e0 04             	shl    $0x4,%eax
80103d63:	89 45 f0             	mov    %eax,-0x10(%ebp)
80103d66:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80103d6a:	74 21                	je     80103d8d <mpsearch+0x5d>
    if((mp = mpsearch1(p, 1024)))
80103d6c:	83 ec 08             	sub    $0x8,%esp
80103d6f:	68 00 04 00 00       	push   $0x400
80103d74:	ff 75 f0             	pushl  -0x10(%ebp)
80103d77:	e8 44 ff ff ff       	call   80103cc0 <mpsearch1>
80103d7c:	83 c4 10             	add    $0x10,%esp
80103d7f:	89 45 ec             	mov    %eax,-0x14(%ebp)
80103d82:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80103d86:	74 51                	je     80103dd9 <mpsearch+0xa9>
      return mp;
80103d88:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103d8b:	eb 61                	jmp    80103dee <mpsearch+0xbe>
  } else {
    p = ((bda[0x14]<<8)|bda[0x13])*1024;
80103d8d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103d90:	83 c0 14             	add    $0x14,%eax
80103d93:	0f b6 00             	movzbl (%eax),%eax
80103d96:	0f b6 c0             	movzbl %al,%eax
80103d99:	c1 e0 08             	shl    $0x8,%eax
80103d9c:	89 c2                	mov    %eax,%edx
80103d9e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103da1:	83 c0 13             	add    $0x13,%eax
80103da4:	0f b6 00             	movzbl (%eax),%eax
80103da7:	0f b6 c0             	movzbl %al,%eax
80103daa:	09 d0                	or     %edx,%eax
80103dac:	c1 e0 0a             	shl    $0xa,%eax
80103daf:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if((mp = mpsearch1(p-1024, 1024)))
80103db2:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103db5:	2d 00 04 00 00       	sub    $0x400,%eax
80103dba:	83 ec 08             	sub    $0x8,%esp
80103dbd:	68 00 04 00 00       	push   $0x400
80103dc2:	50                   	push   %eax
80103dc3:	e8 f8 fe ff ff       	call   80103cc0 <mpsearch1>
80103dc8:	83 c4 10             	add    $0x10,%esp
80103dcb:	89 45 ec             	mov    %eax,-0x14(%ebp)
80103dce:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80103dd2:	74 05                	je     80103dd9 <mpsearch+0xa9>
      return mp;
80103dd4:	8b 45 ec             	mov    -0x14(%ebp),%eax
80103dd7:	eb 15                	jmp    80103dee <mpsearch+0xbe>
  }
  return mpsearch1(0xF0000, 0x10000);
80103dd9:	83 ec 08             	sub    $0x8,%esp
80103ddc:	68 00 00 01 00       	push   $0x10000
80103de1:	68 00 00 0f 00       	push   $0xf0000
80103de6:	e8 d5 fe ff ff       	call   80103cc0 <mpsearch1>
80103deb:	83 c4 10             	add    $0x10,%esp
}
80103dee:	c9                   	leave  
80103def:	c3                   	ret    

80103df0 <mpconfig>:
// Check for correct signature, calculate the checksum and,
// if correct, check the version.
// To do: check extended table checksum.
static struct mpconf*
mpconfig(struct mp **pmp)
{
80103df0:	f3 0f 1e fb          	endbr32 
80103df4:	55                   	push   %ebp
80103df5:	89 e5                	mov    %esp,%ebp
80103df7:	83 ec 18             	sub    $0x18,%esp
  struct mpconf *conf;
  struct mp *mp;

  if((mp = mpsearch()) == 0 || mp->physaddr == 0)
80103dfa:	e8 31 ff ff ff       	call   80103d30 <mpsearch>
80103dff:	89 45 f4             	mov    %eax,-0xc(%ebp)
80103e02:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80103e06:	74 0a                	je     80103e12 <mpconfig+0x22>
80103e08:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103e0b:	8b 40 04             	mov    0x4(%eax),%eax
80103e0e:	85 c0                	test   %eax,%eax
80103e10:	75 0a                	jne    80103e1c <mpconfig+0x2c>
    return 0;
80103e12:	b8 00 00 00 00       	mov    $0x0,%eax
80103e17:	e9 81 00 00 00       	jmp    80103e9d <mpconfig+0xad>
  conf = (struct mpconf*) p2v((uint) mp->physaddr);
80103e1c:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103e1f:	8b 40 04             	mov    0x4(%eax),%eax
80103e22:	83 ec 0c             	sub    $0xc,%esp
80103e25:	50                   	push   %eax
80103e26:	e8 f2 fd ff ff       	call   80103c1d <p2v>
80103e2b:	83 c4 10             	add    $0x10,%esp
80103e2e:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(memcmp(conf, "PCMP", 4) != 0)
80103e31:	83 ec 04             	sub    $0x4,%esp
80103e34:	6a 04                	push   $0x4
80103e36:	68 a1 8b 10 80       	push   $0x80108ba1
80103e3b:	ff 75 f0             	pushl  -0x10(%ebp)
80103e3e:	e8 f1 16 00 00       	call   80105534 <memcmp>
80103e43:	83 c4 10             	add    $0x10,%esp
80103e46:	85 c0                	test   %eax,%eax
80103e48:	74 07                	je     80103e51 <mpconfig+0x61>
    return 0;
80103e4a:	b8 00 00 00 00       	mov    $0x0,%eax
80103e4f:	eb 4c                	jmp    80103e9d <mpconfig+0xad>
  if(conf->version != 1 && conf->version != 4)
80103e51:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103e54:	0f b6 40 06          	movzbl 0x6(%eax),%eax
80103e58:	3c 01                	cmp    $0x1,%al
80103e5a:	74 12                	je     80103e6e <mpconfig+0x7e>
80103e5c:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103e5f:	0f b6 40 06          	movzbl 0x6(%eax),%eax
80103e63:	3c 04                	cmp    $0x4,%al
80103e65:	74 07                	je     80103e6e <mpconfig+0x7e>
    return 0;
80103e67:	b8 00 00 00 00       	mov    $0x0,%eax
80103e6c:	eb 2f                	jmp    80103e9d <mpconfig+0xad>
  if(sum((uchar*)conf, conf->length) != 0)
80103e6e:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103e71:	0f b7 40 04          	movzwl 0x4(%eax),%eax
80103e75:	0f b7 c0             	movzwl %ax,%eax
80103e78:	83 ec 08             	sub    $0x8,%esp
80103e7b:	50                   	push   %eax
80103e7c:	ff 75 f0             	pushl  -0x10(%ebp)
80103e7f:	e8 00 fe ff ff       	call   80103c84 <sum>
80103e84:	83 c4 10             	add    $0x10,%esp
80103e87:	84 c0                	test   %al,%al
80103e89:	74 07                	je     80103e92 <mpconfig+0xa2>
    return 0;
80103e8b:	b8 00 00 00 00       	mov    $0x0,%eax
80103e90:	eb 0b                	jmp    80103e9d <mpconfig+0xad>
  *pmp = mp;
80103e92:	8b 45 08             	mov    0x8(%ebp),%eax
80103e95:	8b 55 f4             	mov    -0xc(%ebp),%edx
80103e98:	89 10                	mov    %edx,(%eax)
  return conf;
80103e9a:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
80103e9d:	c9                   	leave  
80103e9e:	c3                   	ret    

80103e9f <mpinit>:

void
mpinit(void)
{
80103e9f:	f3 0f 1e fb          	endbr32 
80103ea3:	55                   	push   %ebp
80103ea4:	89 e5                	mov    %esp,%ebp
80103ea6:	83 ec 28             	sub    $0x28,%esp
  struct mp *mp;
  struct mpconf *conf;
  struct mpproc *proc;
  struct mpioapic *ioapic;

  bcpu = &cpus[0];
80103ea9:	c7 05 44 b6 10 80 60 	movl   $0x80112360,0x8010b644
80103eb0:	23 11 80 
  if((conf = mpconfig(&mp)) == 0)
80103eb3:	83 ec 0c             	sub    $0xc,%esp
80103eb6:	8d 45 e0             	lea    -0x20(%ebp),%eax
80103eb9:	50                   	push   %eax
80103eba:	e8 31 ff ff ff       	call   80103df0 <mpconfig>
80103ebf:	83 c4 10             	add    $0x10,%esp
80103ec2:	89 45 f0             	mov    %eax,-0x10(%ebp)
80103ec5:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80103ec9:	0f 84 ba 01 00 00    	je     80104089 <mpinit+0x1ea>
    return;
  ismp = 1;
80103ecf:	c7 05 44 23 11 80 01 	movl   $0x1,0x80112344
80103ed6:	00 00 00 
  lapic = (uint*)conf->lapicaddr;
80103ed9:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103edc:	8b 40 24             	mov    0x24(%eax),%eax
80103edf:	a3 5c 22 11 80       	mov    %eax,0x8011225c
  for(p=(uchar*)(conf+1), e=(uchar*)conf+conf->length; p<e; ){
80103ee4:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103ee7:	83 c0 2c             	add    $0x2c,%eax
80103eea:	89 45 f4             	mov    %eax,-0xc(%ebp)
80103eed:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103ef0:	0f b7 40 04          	movzwl 0x4(%eax),%eax
80103ef4:	0f b7 d0             	movzwl %ax,%edx
80103ef7:	8b 45 f0             	mov    -0x10(%ebp),%eax
80103efa:	01 d0                	add    %edx,%eax
80103efc:	89 45 ec             	mov    %eax,-0x14(%ebp)
80103eff:	e9 16 01 00 00       	jmp    8010401a <mpinit+0x17b>
    switch(*p){
80103f04:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103f07:	0f b6 00             	movzbl (%eax),%eax
80103f0a:	0f b6 c0             	movzbl %al,%eax
80103f0d:	83 f8 04             	cmp    $0x4,%eax
80103f10:	0f 8f e0 00 00 00    	jg     80103ff6 <mpinit+0x157>
80103f16:	83 f8 03             	cmp    $0x3,%eax
80103f19:	0f 8d d1 00 00 00    	jge    80103ff0 <mpinit+0x151>
80103f1f:	83 f8 02             	cmp    $0x2,%eax
80103f22:	0f 84 b0 00 00 00    	je     80103fd8 <mpinit+0x139>
80103f28:	83 f8 02             	cmp    $0x2,%eax
80103f2b:	0f 8f c5 00 00 00    	jg     80103ff6 <mpinit+0x157>
80103f31:	85 c0                	test   %eax,%eax
80103f33:	74 0e                	je     80103f43 <mpinit+0xa4>
80103f35:	83 f8 01             	cmp    $0x1,%eax
80103f38:	0f 84 b2 00 00 00    	je     80103ff0 <mpinit+0x151>
80103f3e:	e9 b3 00 00 00       	jmp    80103ff6 <mpinit+0x157>
    case MPPROC:
      proc = (struct mpproc*)p;
80103f43:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103f46:	89 45 e4             	mov    %eax,-0x1c(%ebp)
      if(ncpu != proc->apicid){
80103f49:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80103f4c:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80103f50:	0f b6 d0             	movzbl %al,%edx
80103f53:	a1 40 29 11 80       	mov    0x80112940,%eax
80103f58:	39 c2                	cmp    %eax,%edx
80103f5a:	74 2b                	je     80103f87 <mpinit+0xe8>
        cprintf("mpinit: ncpu=%d apicid=%d\n", ncpu, proc->apicid);
80103f5c:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80103f5f:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80103f63:	0f b6 d0             	movzbl %al,%edx
80103f66:	a1 40 29 11 80       	mov    0x80112940,%eax
80103f6b:	83 ec 04             	sub    $0x4,%esp
80103f6e:	52                   	push   %edx
80103f6f:	50                   	push   %eax
80103f70:	68 a6 8b 10 80       	push   $0x80108ba6
80103f75:	e8 64 c4 ff ff       	call   801003de <cprintf>
80103f7a:	83 c4 10             	add    $0x10,%esp
        ismp = 0;
80103f7d:	c7 05 44 23 11 80 00 	movl   $0x0,0x80112344
80103f84:	00 00 00 
      }
      if(proc->flags & MPBOOT)
80103f87:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80103f8a:	0f b6 40 03          	movzbl 0x3(%eax),%eax
80103f8e:	0f b6 c0             	movzbl %al,%eax
80103f91:	83 e0 02             	and    $0x2,%eax
80103f94:	85 c0                	test   %eax,%eax
80103f96:	74 15                	je     80103fad <mpinit+0x10e>
        bcpu = &cpus[ncpu];
80103f98:	a1 40 29 11 80       	mov    0x80112940,%eax
80103f9d:	69 c0 bc 00 00 00    	imul   $0xbc,%eax,%eax
80103fa3:	05 60 23 11 80       	add    $0x80112360,%eax
80103fa8:	a3 44 b6 10 80       	mov    %eax,0x8010b644
      cpus[ncpu].id = ncpu;
80103fad:	8b 15 40 29 11 80    	mov    0x80112940,%edx
80103fb3:	a1 40 29 11 80       	mov    0x80112940,%eax
80103fb8:	69 c0 bc 00 00 00    	imul   $0xbc,%eax,%eax
80103fbe:	05 60 23 11 80       	add    $0x80112360,%eax
80103fc3:	88 10                	mov    %dl,(%eax)
      ncpu++;
80103fc5:	a1 40 29 11 80       	mov    0x80112940,%eax
80103fca:	83 c0 01             	add    $0x1,%eax
80103fcd:	a3 40 29 11 80       	mov    %eax,0x80112940
      p += sizeof(struct mpproc);
80103fd2:	83 45 f4 14          	addl   $0x14,-0xc(%ebp)
      continue;
80103fd6:	eb 42                	jmp    8010401a <mpinit+0x17b>
    case MPIOAPIC:
      ioapic = (struct mpioapic*)p;
80103fd8:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103fdb:	89 45 e8             	mov    %eax,-0x18(%ebp)
      ioapicid = ioapic->apicno;
80103fde:	8b 45 e8             	mov    -0x18(%ebp),%eax
80103fe1:	0f b6 40 01          	movzbl 0x1(%eax),%eax
80103fe5:	a2 40 23 11 80       	mov    %al,0x80112340
      p += sizeof(struct mpioapic);
80103fea:	83 45 f4 08          	addl   $0x8,-0xc(%ebp)
      continue;
80103fee:	eb 2a                	jmp    8010401a <mpinit+0x17b>
    case MPBUS:
    case MPIOINTR:
    case MPLINTR:
      p += 8;
80103ff0:	83 45 f4 08          	addl   $0x8,-0xc(%ebp)
      continue;
80103ff4:	eb 24                	jmp    8010401a <mpinit+0x17b>
    default:
      cprintf("mpinit: unknown config type %x\n", *p);
80103ff6:	8b 45 f4             	mov    -0xc(%ebp),%eax
80103ff9:	0f b6 00             	movzbl (%eax),%eax
80103ffc:	0f b6 c0             	movzbl %al,%eax
80103fff:	83 ec 08             	sub    $0x8,%esp
80104002:	50                   	push   %eax
80104003:	68 c4 8b 10 80       	push   $0x80108bc4
80104008:	e8 d1 c3 ff ff       	call   801003de <cprintf>
8010400d:	83 c4 10             	add    $0x10,%esp
      ismp = 0;
80104010:	c7 05 44 23 11 80 00 	movl   $0x0,0x80112344
80104017:	00 00 00 
  for(p=(uchar*)(conf+1), e=(uchar*)conf+conf->length; p<e; ){
8010401a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010401d:	3b 45 ec             	cmp    -0x14(%ebp),%eax
80104020:	0f 82 de fe ff ff    	jb     80103f04 <mpinit+0x65>
    }
  }
  if(!ismp){
80104026:	a1 44 23 11 80       	mov    0x80112344,%eax
8010402b:	85 c0                	test   %eax,%eax
8010402d:	75 1d                	jne    8010404c <mpinit+0x1ad>
    // Didn't like what we found; fall back to no MP.
    ncpu = 1;
8010402f:	c7 05 40 29 11 80 01 	movl   $0x1,0x80112940
80104036:	00 00 00 
    lapic = 0;
80104039:	c7 05 5c 22 11 80 00 	movl   $0x0,0x8011225c
80104040:	00 00 00 
    ioapicid = 0;
80104043:	c6 05 40 23 11 80 00 	movb   $0x0,0x80112340
    return;
8010404a:	eb 3e                	jmp    8010408a <mpinit+0x1eb>
  }

  if(mp->imcrp){
8010404c:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010404f:	0f b6 40 0c          	movzbl 0xc(%eax),%eax
80104053:	84 c0                	test   %al,%al
80104055:	74 33                	je     8010408a <mpinit+0x1eb>
    // Bochs doesn't support IMCR, so this doesn't run on Bochs.
    // But it would on real hardware.
    outb(0x22, 0x70);   // Select IMCR
80104057:	83 ec 08             	sub    $0x8,%esp
8010405a:	6a 70                	push   $0x70
8010405c:	6a 22                	push   $0x22
8010405e:	e8 e4 fb ff ff       	call   80103c47 <outb>
80104063:	83 c4 10             	add    $0x10,%esp
    outb(0x23, inb(0x23) | 1);  // Mask external interrupts.
80104066:	83 ec 0c             	sub    $0xc,%esp
80104069:	6a 23                	push   $0x23
8010406b:	e8 ba fb ff ff       	call   80103c2a <inb>
80104070:	83 c4 10             	add    $0x10,%esp
80104073:	83 c8 01             	or     $0x1,%eax
80104076:	0f b6 c0             	movzbl %al,%eax
80104079:	83 ec 08             	sub    $0x8,%esp
8010407c:	50                   	push   %eax
8010407d:	6a 23                	push   $0x23
8010407f:	e8 c3 fb ff ff       	call   80103c47 <outb>
80104084:	83 c4 10             	add    $0x10,%esp
80104087:	eb 01                	jmp    8010408a <mpinit+0x1eb>
    return;
80104089:	90                   	nop
  }
}
8010408a:	c9                   	leave  
8010408b:	c3                   	ret    

8010408c <outb>:
{
8010408c:	55                   	push   %ebp
8010408d:	89 e5                	mov    %esp,%ebp
8010408f:	83 ec 08             	sub    $0x8,%esp
80104092:	8b 45 08             	mov    0x8(%ebp),%eax
80104095:	8b 55 0c             	mov    0xc(%ebp),%edx
80104098:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
8010409c:	89 d0                	mov    %edx,%eax
8010409e:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801040a1:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
801040a5:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
801040a9:	ee                   	out    %al,(%dx)
}
801040aa:	90                   	nop
801040ab:	c9                   	leave  
801040ac:	c3                   	ret    

801040ad <picsetmask>:
// Initial IRQ mask has interrupt 2 enabled (for slave 8259A).
static ushort irqmask = 0xFFFF & ~(1<<IRQ_SLAVE);

static void
picsetmask(ushort mask)
{
801040ad:	f3 0f 1e fb          	endbr32 
801040b1:	55                   	push   %ebp
801040b2:	89 e5                	mov    %esp,%ebp
801040b4:	83 ec 04             	sub    $0x4,%esp
801040b7:	8b 45 08             	mov    0x8(%ebp),%eax
801040ba:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  irqmask = mask;
801040be:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
801040c2:	66 a3 00 b0 10 80    	mov    %ax,0x8010b000
  outb(IO_PIC1+1, mask);
801040c8:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
801040cc:	0f b6 c0             	movzbl %al,%eax
801040cf:	50                   	push   %eax
801040d0:	6a 21                	push   $0x21
801040d2:	e8 b5 ff ff ff       	call   8010408c <outb>
801040d7:	83 c4 08             	add    $0x8,%esp
  outb(IO_PIC2+1, mask >> 8);
801040da:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
801040de:	66 c1 e8 08          	shr    $0x8,%ax
801040e2:	0f b6 c0             	movzbl %al,%eax
801040e5:	50                   	push   %eax
801040e6:	68 a1 00 00 00       	push   $0xa1
801040eb:	e8 9c ff ff ff       	call   8010408c <outb>
801040f0:	83 c4 08             	add    $0x8,%esp
}
801040f3:	90                   	nop
801040f4:	c9                   	leave  
801040f5:	c3                   	ret    

801040f6 <picenable>:

void
picenable(int irq)
{
801040f6:	f3 0f 1e fb          	endbr32 
801040fa:	55                   	push   %ebp
801040fb:	89 e5                	mov    %esp,%ebp
  picsetmask(irqmask & ~(1<<irq));
801040fd:	8b 45 08             	mov    0x8(%ebp),%eax
80104100:	ba 01 00 00 00       	mov    $0x1,%edx
80104105:	89 c1                	mov    %eax,%ecx
80104107:	d3 e2                	shl    %cl,%edx
80104109:	89 d0                	mov    %edx,%eax
8010410b:	f7 d0                	not    %eax
8010410d:	89 c2                	mov    %eax,%edx
8010410f:	0f b7 05 00 b0 10 80 	movzwl 0x8010b000,%eax
80104116:	21 d0                	and    %edx,%eax
80104118:	0f b7 c0             	movzwl %ax,%eax
8010411b:	50                   	push   %eax
8010411c:	e8 8c ff ff ff       	call   801040ad <picsetmask>
80104121:	83 c4 04             	add    $0x4,%esp
}
80104124:	90                   	nop
80104125:	c9                   	leave  
80104126:	c3                   	ret    

80104127 <picinit>:

// Initialize the 8259A interrupt controllers.
void
picinit(void)
{
80104127:	f3 0f 1e fb          	endbr32 
8010412b:	55                   	push   %ebp
8010412c:	89 e5                	mov    %esp,%ebp
  // mask all interrupts
  outb(IO_PIC1+1, 0xFF);
8010412e:	68 ff 00 00 00       	push   $0xff
80104133:	6a 21                	push   $0x21
80104135:	e8 52 ff ff ff       	call   8010408c <outb>
8010413a:	83 c4 08             	add    $0x8,%esp
  outb(IO_PIC2+1, 0xFF);
8010413d:	68 ff 00 00 00       	push   $0xff
80104142:	68 a1 00 00 00       	push   $0xa1
80104147:	e8 40 ff ff ff       	call   8010408c <outb>
8010414c:	83 c4 08             	add    $0x8,%esp

  // ICW1:  0001g0hi
  //    g:  0 = edge triggering, 1 = level triggering
  //    h:  0 = cascaded PICs, 1 = master only
  //    i:  0 = no ICW4, 1 = ICW4 required
  outb(IO_PIC1, 0x11);
8010414f:	6a 11                	push   $0x11
80104151:	6a 20                	push   $0x20
80104153:	e8 34 ff ff ff       	call   8010408c <outb>
80104158:	83 c4 08             	add    $0x8,%esp

  // ICW2:  Vector offset
  outb(IO_PIC1+1, T_IRQ0);
8010415b:	6a 20                	push   $0x20
8010415d:	6a 21                	push   $0x21
8010415f:	e8 28 ff ff ff       	call   8010408c <outb>
80104164:	83 c4 08             	add    $0x8,%esp

  // ICW3:  (master PIC) bit mask of IR lines connected to slaves
  //        (slave PIC) 3-bit # of slave's connection to master
  outb(IO_PIC1+1, 1<<IRQ_SLAVE);
80104167:	6a 04                	push   $0x4
80104169:	6a 21                	push   $0x21
8010416b:	e8 1c ff ff ff       	call   8010408c <outb>
80104170:	83 c4 08             	add    $0x8,%esp
  //    m:  0 = slave PIC, 1 = master PIC
  //      (ignored when b is 0, as the master/slave role
  //      can be hardwired).
  //    a:  1 = Automatic EOI mode
  //    p:  0 = MCS-80/85 mode, 1 = intel x86 mode
  outb(IO_PIC1+1, 0x3);
80104173:	6a 03                	push   $0x3
80104175:	6a 21                	push   $0x21
80104177:	e8 10 ff ff ff       	call   8010408c <outb>
8010417c:	83 c4 08             	add    $0x8,%esp

  // Set up slave (8259A-2)
  outb(IO_PIC2, 0x11);                  // ICW1
8010417f:	6a 11                	push   $0x11
80104181:	68 a0 00 00 00       	push   $0xa0
80104186:	e8 01 ff ff ff       	call   8010408c <outb>
8010418b:	83 c4 08             	add    $0x8,%esp
  outb(IO_PIC2+1, T_IRQ0 + 8);      // ICW2
8010418e:	6a 28                	push   $0x28
80104190:	68 a1 00 00 00       	push   $0xa1
80104195:	e8 f2 fe ff ff       	call   8010408c <outb>
8010419a:	83 c4 08             	add    $0x8,%esp
  outb(IO_PIC2+1, IRQ_SLAVE);           // ICW3
8010419d:	6a 02                	push   $0x2
8010419f:	68 a1 00 00 00       	push   $0xa1
801041a4:	e8 e3 fe ff ff       	call   8010408c <outb>
801041a9:	83 c4 08             	add    $0x8,%esp
  // NB Automatic EOI mode doesn't tend to work on the slave.
  // Linux source code says it's "to be investigated".
  outb(IO_PIC2+1, 0x3);                 // ICW4
801041ac:	6a 03                	push   $0x3
801041ae:	68 a1 00 00 00       	push   $0xa1
801041b3:	e8 d4 fe ff ff       	call   8010408c <outb>
801041b8:	83 c4 08             	add    $0x8,%esp

  // OCW3:  0ef01prs
  //   ef:  0x = NOP, 10 = clear specific mask, 11 = set specific mask
  //    p:  0 = no polling, 1 = polling mode
  //   rs:  0x = NOP, 10 = read IRR, 11 = read ISR
  outb(IO_PIC1, 0x68);             // clear specific mask
801041bb:	6a 68                	push   $0x68
801041bd:	6a 20                	push   $0x20
801041bf:	e8 c8 fe ff ff       	call   8010408c <outb>
801041c4:	83 c4 08             	add    $0x8,%esp
  outb(IO_PIC1, 0x0a);             // read IRR by default
801041c7:	6a 0a                	push   $0xa
801041c9:	6a 20                	push   $0x20
801041cb:	e8 bc fe ff ff       	call   8010408c <outb>
801041d0:	83 c4 08             	add    $0x8,%esp

  outb(IO_PIC2, 0x68);             // OCW3
801041d3:	6a 68                	push   $0x68
801041d5:	68 a0 00 00 00       	push   $0xa0
801041da:	e8 ad fe ff ff       	call   8010408c <outb>
801041df:	83 c4 08             	add    $0x8,%esp
  outb(IO_PIC2, 0x0a);             // OCW3
801041e2:	6a 0a                	push   $0xa
801041e4:	68 a0 00 00 00       	push   $0xa0
801041e9:	e8 9e fe ff ff       	call   8010408c <outb>
801041ee:	83 c4 08             	add    $0x8,%esp

  if(irqmask != 0xFFFF)
801041f1:	0f b7 05 00 b0 10 80 	movzwl 0x8010b000,%eax
801041f8:	66 83 f8 ff          	cmp    $0xffff,%ax
801041fc:	74 13                	je     80104211 <picinit+0xea>
    picsetmask(irqmask);
801041fe:	0f b7 05 00 b0 10 80 	movzwl 0x8010b000,%eax
80104205:	0f b7 c0             	movzwl %ax,%eax
80104208:	50                   	push   %eax
80104209:	e8 9f fe ff ff       	call   801040ad <picsetmask>
8010420e:	83 c4 04             	add    $0x4,%esp
}
80104211:	90                   	nop
80104212:	c9                   	leave  
80104213:	c3                   	ret    

80104214 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
80104214:	f3 0f 1e fb          	endbr32 
80104218:	55                   	push   %ebp
80104219:	89 e5                	mov    %esp,%ebp
8010421b:	83 ec 18             	sub    $0x18,%esp
  struct pipe *p;

  p = 0;
8010421e:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
  *f0 = *f1 = 0;
80104225:	8b 45 0c             	mov    0xc(%ebp),%eax
80104228:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
8010422e:	8b 45 0c             	mov    0xc(%ebp),%eax
80104231:	8b 10                	mov    (%eax),%edx
80104233:	8b 45 08             	mov    0x8(%ebp),%eax
80104236:	89 10                	mov    %edx,(%eax)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
80104238:	e8 c1 cd ff ff       	call   80100ffe <filealloc>
8010423d:	8b 55 08             	mov    0x8(%ebp),%edx
80104240:	89 02                	mov    %eax,(%edx)
80104242:	8b 45 08             	mov    0x8(%ebp),%eax
80104245:	8b 00                	mov    (%eax),%eax
80104247:	85 c0                	test   %eax,%eax
80104249:	0f 84 c8 00 00 00    	je     80104317 <pipealloc+0x103>
8010424f:	e8 aa cd ff ff       	call   80100ffe <filealloc>
80104254:	8b 55 0c             	mov    0xc(%ebp),%edx
80104257:	89 02                	mov    %eax,(%edx)
80104259:	8b 45 0c             	mov    0xc(%ebp),%eax
8010425c:	8b 00                	mov    (%eax),%eax
8010425e:	85 c0                	test   %eax,%eax
80104260:	0f 84 b1 00 00 00    	je     80104317 <pipealloc+0x103>
    goto bad;
  if((p = (struct pipe*)kalloc()) == 0)
80104266:	e8 0c eb ff ff       	call   80102d77 <kalloc>
8010426b:	89 45 f4             	mov    %eax,-0xc(%ebp)
8010426e:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80104272:	0f 84 a2 00 00 00    	je     8010431a <pipealloc+0x106>
    goto bad;
  p->readopen = 1;
80104278:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010427b:	c7 80 3c 02 00 00 01 	movl   $0x1,0x23c(%eax)
80104282:	00 00 00 
  p->writeopen = 1;
80104285:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104288:	c7 80 40 02 00 00 01 	movl   $0x1,0x240(%eax)
8010428f:	00 00 00 
  p->nwrite = 0;
80104292:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104295:	c7 80 38 02 00 00 00 	movl   $0x0,0x238(%eax)
8010429c:	00 00 00 
  p->nread = 0;
8010429f:	8b 45 f4             	mov    -0xc(%ebp),%eax
801042a2:	c7 80 34 02 00 00 00 	movl   $0x0,0x234(%eax)
801042a9:	00 00 00 
  initlock(&p->lock, "pipe");
801042ac:	8b 45 f4             	mov    -0xc(%ebp),%eax
801042af:	83 ec 08             	sub    $0x8,%esp
801042b2:	68 e4 8b 10 80       	push   $0x80108be4
801042b7:	50                   	push   %eax
801042b8:	e8 6a 0f 00 00       	call   80105227 <initlock>
801042bd:	83 c4 10             	add    $0x10,%esp
  (*f0)->type = FD_PIPE;
801042c0:	8b 45 08             	mov    0x8(%ebp),%eax
801042c3:	8b 00                	mov    (%eax),%eax
801042c5:	c7 00 01 00 00 00    	movl   $0x1,(%eax)
  (*f0)->readable = 1;
801042cb:	8b 45 08             	mov    0x8(%ebp),%eax
801042ce:	8b 00                	mov    (%eax),%eax
801042d0:	c6 40 08 01          	movb   $0x1,0x8(%eax)
  (*f0)->writable = 0;
801042d4:	8b 45 08             	mov    0x8(%ebp),%eax
801042d7:	8b 00                	mov    (%eax),%eax
801042d9:	c6 40 09 00          	movb   $0x0,0x9(%eax)
  (*f0)->pipe = p;
801042dd:	8b 45 08             	mov    0x8(%ebp),%eax
801042e0:	8b 00                	mov    (%eax),%eax
801042e2:	8b 55 f4             	mov    -0xc(%ebp),%edx
801042e5:	89 50 0c             	mov    %edx,0xc(%eax)
  (*f1)->type = FD_PIPE;
801042e8:	8b 45 0c             	mov    0xc(%ebp),%eax
801042eb:	8b 00                	mov    (%eax),%eax
801042ed:	c7 00 01 00 00 00    	movl   $0x1,(%eax)
  (*f1)->readable = 0;
801042f3:	8b 45 0c             	mov    0xc(%ebp),%eax
801042f6:	8b 00                	mov    (%eax),%eax
801042f8:	c6 40 08 00          	movb   $0x0,0x8(%eax)
  (*f1)->writable = 1;
801042fc:	8b 45 0c             	mov    0xc(%ebp),%eax
801042ff:	8b 00                	mov    (%eax),%eax
80104301:	c6 40 09 01          	movb   $0x1,0x9(%eax)
  (*f1)->pipe = p;
80104305:	8b 45 0c             	mov    0xc(%ebp),%eax
80104308:	8b 00                	mov    (%eax),%eax
8010430a:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010430d:	89 50 0c             	mov    %edx,0xc(%eax)
  return 0;
80104310:	b8 00 00 00 00       	mov    $0x0,%eax
80104315:	eb 51                	jmp    80104368 <pipealloc+0x154>
    goto bad;
80104317:	90                   	nop
80104318:	eb 01                	jmp    8010431b <pipealloc+0x107>
    goto bad;
8010431a:	90                   	nop

//PAGEBREAK: 20
 bad:
  if(p)
8010431b:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010431f:	74 0e                	je     8010432f <pipealloc+0x11b>
    kfree((char*)p);
80104321:	83 ec 0c             	sub    $0xc,%esp
80104324:	ff 75 f4             	pushl  -0xc(%ebp)
80104327:	e8 aa e9 ff ff       	call   80102cd6 <kfree>
8010432c:	83 c4 10             	add    $0x10,%esp
  if(*f0)
8010432f:	8b 45 08             	mov    0x8(%ebp),%eax
80104332:	8b 00                	mov    (%eax),%eax
80104334:	85 c0                	test   %eax,%eax
80104336:	74 11                	je     80104349 <pipealloc+0x135>
    fileclose(*f0);
80104338:	8b 45 08             	mov    0x8(%ebp),%eax
8010433b:	8b 00                	mov    (%eax),%eax
8010433d:	83 ec 0c             	sub    $0xc,%esp
80104340:	50                   	push   %eax
80104341:	e8 7e cd ff ff       	call   801010c4 <fileclose>
80104346:	83 c4 10             	add    $0x10,%esp
  if(*f1)
80104349:	8b 45 0c             	mov    0xc(%ebp),%eax
8010434c:	8b 00                	mov    (%eax),%eax
8010434e:	85 c0                	test   %eax,%eax
80104350:	74 11                	je     80104363 <pipealloc+0x14f>
    fileclose(*f1);
80104352:	8b 45 0c             	mov    0xc(%ebp),%eax
80104355:	8b 00                	mov    (%eax),%eax
80104357:	83 ec 0c             	sub    $0xc,%esp
8010435a:	50                   	push   %eax
8010435b:	e8 64 cd ff ff       	call   801010c4 <fileclose>
80104360:	83 c4 10             	add    $0x10,%esp
  return -1;
80104363:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80104368:	c9                   	leave  
80104369:	c3                   	ret    

8010436a <pipeclose>:

void
pipeclose(struct pipe *p, int writable)
{
8010436a:	f3 0f 1e fb          	endbr32 
8010436e:	55                   	push   %ebp
8010436f:	89 e5                	mov    %esp,%ebp
80104371:	83 ec 08             	sub    $0x8,%esp
  acquire(&p->lock);
80104374:	8b 45 08             	mov    0x8(%ebp),%eax
80104377:	83 ec 0c             	sub    $0xc,%esp
8010437a:	50                   	push   %eax
8010437b:	e8 cd 0e 00 00       	call   8010524d <acquire>
80104380:	83 c4 10             	add    $0x10,%esp
  if(writable){
80104383:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
80104387:	74 23                	je     801043ac <pipeclose+0x42>
    p->writeopen = 0;
80104389:	8b 45 08             	mov    0x8(%ebp),%eax
8010438c:	c7 80 40 02 00 00 00 	movl   $0x0,0x240(%eax)
80104393:	00 00 00 
    wakeup(&p->nread);
80104396:	8b 45 08             	mov    0x8(%ebp),%eax
80104399:	05 34 02 00 00       	add    $0x234,%eax
8010439e:	83 ec 0c             	sub    $0xc,%esp
801043a1:	50                   	push   %eax
801043a2:	e8 87 0c 00 00       	call   8010502e <wakeup>
801043a7:	83 c4 10             	add    $0x10,%esp
801043aa:	eb 21                	jmp    801043cd <pipeclose+0x63>
  } else {
    p->readopen = 0;
801043ac:	8b 45 08             	mov    0x8(%ebp),%eax
801043af:	c7 80 3c 02 00 00 00 	movl   $0x0,0x23c(%eax)
801043b6:	00 00 00 
    wakeup(&p->nwrite);
801043b9:	8b 45 08             	mov    0x8(%ebp),%eax
801043bc:	05 38 02 00 00       	add    $0x238,%eax
801043c1:	83 ec 0c             	sub    $0xc,%esp
801043c4:	50                   	push   %eax
801043c5:	e8 64 0c 00 00       	call   8010502e <wakeup>
801043ca:	83 c4 10             	add    $0x10,%esp
  }
  if(p->readopen == 0 && p->writeopen == 0){
801043cd:	8b 45 08             	mov    0x8(%ebp),%eax
801043d0:	8b 80 3c 02 00 00    	mov    0x23c(%eax),%eax
801043d6:	85 c0                	test   %eax,%eax
801043d8:	75 2c                	jne    80104406 <pipeclose+0x9c>
801043da:	8b 45 08             	mov    0x8(%ebp),%eax
801043dd:	8b 80 40 02 00 00    	mov    0x240(%eax),%eax
801043e3:	85 c0                	test   %eax,%eax
801043e5:	75 1f                	jne    80104406 <pipeclose+0x9c>
    release(&p->lock);
801043e7:	8b 45 08             	mov    0x8(%ebp),%eax
801043ea:	83 ec 0c             	sub    $0xc,%esp
801043ed:	50                   	push   %eax
801043ee:	e8 c5 0e 00 00       	call   801052b8 <release>
801043f3:	83 c4 10             	add    $0x10,%esp
    kfree((char*)p);
801043f6:	83 ec 0c             	sub    $0xc,%esp
801043f9:	ff 75 08             	pushl  0x8(%ebp)
801043fc:	e8 d5 e8 ff ff       	call   80102cd6 <kfree>
80104401:	83 c4 10             	add    $0x10,%esp
80104404:	eb 10                	jmp    80104416 <pipeclose+0xac>
  } else
    release(&p->lock);
80104406:	8b 45 08             	mov    0x8(%ebp),%eax
80104409:	83 ec 0c             	sub    $0xc,%esp
8010440c:	50                   	push   %eax
8010440d:	e8 a6 0e 00 00       	call   801052b8 <release>
80104412:	83 c4 10             	add    $0x10,%esp
}
80104415:	90                   	nop
80104416:	90                   	nop
80104417:	c9                   	leave  
80104418:	c3                   	ret    

80104419 <pipewrite>:

//PAGEBREAK: 40
int
pipewrite(struct pipe *p, char *addr, int n)
{
80104419:	f3 0f 1e fb          	endbr32 
8010441d:	55                   	push   %ebp
8010441e:	89 e5                	mov    %esp,%ebp
80104420:	53                   	push   %ebx
80104421:	83 ec 14             	sub    $0x14,%esp
  int i;

  acquire(&p->lock);
80104424:	8b 45 08             	mov    0x8(%ebp),%eax
80104427:	83 ec 0c             	sub    $0xc,%esp
8010442a:	50                   	push   %eax
8010442b:	e8 1d 0e 00 00       	call   8010524d <acquire>
80104430:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < n; i++){
80104433:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010443a:	e9 ae 00 00 00       	jmp    801044ed <pipewrite+0xd4>
    while(p->nwrite == p->nread + PIPESIZE){  //DOC: pipewrite-full
      if(p->readopen == 0 || proc->killed){
8010443f:	8b 45 08             	mov    0x8(%ebp),%eax
80104442:	8b 80 3c 02 00 00    	mov    0x23c(%eax),%eax
80104448:	85 c0                	test   %eax,%eax
8010444a:	74 0d                	je     80104459 <pipewrite+0x40>
8010444c:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104452:	8b 40 24             	mov    0x24(%eax),%eax
80104455:	85 c0                	test   %eax,%eax
80104457:	74 19                	je     80104472 <pipewrite+0x59>
        release(&p->lock);
80104459:	8b 45 08             	mov    0x8(%ebp),%eax
8010445c:	83 ec 0c             	sub    $0xc,%esp
8010445f:	50                   	push   %eax
80104460:	e8 53 0e 00 00       	call   801052b8 <release>
80104465:	83 c4 10             	add    $0x10,%esp
        return -1;
80104468:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010446d:	e9 a9 00 00 00       	jmp    8010451b <pipewrite+0x102>
      }
      wakeup(&p->nread);
80104472:	8b 45 08             	mov    0x8(%ebp),%eax
80104475:	05 34 02 00 00       	add    $0x234,%eax
8010447a:	83 ec 0c             	sub    $0xc,%esp
8010447d:	50                   	push   %eax
8010447e:	e8 ab 0b 00 00       	call   8010502e <wakeup>
80104483:	83 c4 10             	add    $0x10,%esp
      sleep(&p->nwrite, &p->lock);  //DOC: pipewrite-sleep
80104486:	8b 45 08             	mov    0x8(%ebp),%eax
80104489:	8b 55 08             	mov    0x8(%ebp),%edx
8010448c:	81 c2 38 02 00 00    	add    $0x238,%edx
80104492:	83 ec 08             	sub    $0x8,%esp
80104495:	50                   	push   %eax
80104496:	52                   	push   %edx
80104497:	e8 9e 0a 00 00       	call   80104f3a <sleep>
8010449c:	83 c4 10             	add    $0x10,%esp
    while(p->nwrite == p->nread + PIPESIZE){  //DOC: pipewrite-full
8010449f:	8b 45 08             	mov    0x8(%ebp),%eax
801044a2:	8b 90 38 02 00 00    	mov    0x238(%eax),%edx
801044a8:	8b 45 08             	mov    0x8(%ebp),%eax
801044ab:	8b 80 34 02 00 00    	mov    0x234(%eax),%eax
801044b1:	05 00 02 00 00       	add    $0x200,%eax
801044b6:	39 c2                	cmp    %eax,%edx
801044b8:	74 85                	je     8010443f <pipewrite+0x26>
    }
    p->data[p->nwrite++ % PIPESIZE] = addr[i];
801044ba:	8b 55 f4             	mov    -0xc(%ebp),%edx
801044bd:	8b 45 0c             	mov    0xc(%ebp),%eax
801044c0:	8d 1c 02             	lea    (%edx,%eax,1),%ebx
801044c3:	8b 45 08             	mov    0x8(%ebp),%eax
801044c6:	8b 80 38 02 00 00    	mov    0x238(%eax),%eax
801044cc:	8d 48 01             	lea    0x1(%eax),%ecx
801044cf:	8b 55 08             	mov    0x8(%ebp),%edx
801044d2:	89 8a 38 02 00 00    	mov    %ecx,0x238(%edx)
801044d8:	25 ff 01 00 00       	and    $0x1ff,%eax
801044dd:	89 c1                	mov    %eax,%ecx
801044df:	0f b6 13             	movzbl (%ebx),%edx
801044e2:	8b 45 08             	mov    0x8(%ebp),%eax
801044e5:	88 54 08 34          	mov    %dl,0x34(%eax,%ecx,1)
  for(i = 0; i < n; i++){
801044e9:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801044ed:	8b 45 f4             	mov    -0xc(%ebp),%eax
801044f0:	3b 45 10             	cmp    0x10(%ebp),%eax
801044f3:	7c aa                	jl     8010449f <pipewrite+0x86>
  }
  wakeup(&p->nread);  //DOC: pipewrite-wakeup1
801044f5:	8b 45 08             	mov    0x8(%ebp),%eax
801044f8:	05 34 02 00 00       	add    $0x234,%eax
801044fd:	83 ec 0c             	sub    $0xc,%esp
80104500:	50                   	push   %eax
80104501:	e8 28 0b 00 00       	call   8010502e <wakeup>
80104506:	83 c4 10             	add    $0x10,%esp
  release(&p->lock);
80104509:	8b 45 08             	mov    0x8(%ebp),%eax
8010450c:	83 ec 0c             	sub    $0xc,%esp
8010450f:	50                   	push   %eax
80104510:	e8 a3 0d 00 00       	call   801052b8 <release>
80104515:	83 c4 10             	add    $0x10,%esp
  return n;
80104518:	8b 45 10             	mov    0x10(%ebp),%eax
}
8010451b:	8b 5d fc             	mov    -0x4(%ebp),%ebx
8010451e:	c9                   	leave  
8010451f:	c3                   	ret    

80104520 <piperead>:

int
piperead(struct pipe *p, char *addr, int n)
{
80104520:	f3 0f 1e fb          	endbr32 
80104524:	55                   	push   %ebp
80104525:	89 e5                	mov    %esp,%ebp
80104527:	83 ec 18             	sub    $0x18,%esp
  int i;

  acquire(&p->lock);
8010452a:	8b 45 08             	mov    0x8(%ebp),%eax
8010452d:	83 ec 0c             	sub    $0xc,%esp
80104530:	50                   	push   %eax
80104531:	e8 17 0d 00 00       	call   8010524d <acquire>
80104536:	83 c4 10             	add    $0x10,%esp
  while(p->nread == p->nwrite && p->writeopen){  //DOC: pipe-empty
80104539:	eb 3f                	jmp    8010457a <piperead+0x5a>
    if(proc->killed){
8010453b:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104541:	8b 40 24             	mov    0x24(%eax),%eax
80104544:	85 c0                	test   %eax,%eax
80104546:	74 19                	je     80104561 <piperead+0x41>
      release(&p->lock);
80104548:	8b 45 08             	mov    0x8(%ebp),%eax
8010454b:	83 ec 0c             	sub    $0xc,%esp
8010454e:	50                   	push   %eax
8010454f:	e8 64 0d 00 00       	call   801052b8 <release>
80104554:	83 c4 10             	add    $0x10,%esp
      return -1;
80104557:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010455c:	e9 be 00 00 00       	jmp    8010461f <piperead+0xff>
    }
    sleep(&p->nread, &p->lock); //DOC: piperead-sleep
80104561:	8b 45 08             	mov    0x8(%ebp),%eax
80104564:	8b 55 08             	mov    0x8(%ebp),%edx
80104567:	81 c2 34 02 00 00    	add    $0x234,%edx
8010456d:	83 ec 08             	sub    $0x8,%esp
80104570:	50                   	push   %eax
80104571:	52                   	push   %edx
80104572:	e8 c3 09 00 00       	call   80104f3a <sleep>
80104577:	83 c4 10             	add    $0x10,%esp
  while(p->nread == p->nwrite && p->writeopen){  //DOC: pipe-empty
8010457a:	8b 45 08             	mov    0x8(%ebp),%eax
8010457d:	8b 90 34 02 00 00    	mov    0x234(%eax),%edx
80104583:	8b 45 08             	mov    0x8(%ebp),%eax
80104586:	8b 80 38 02 00 00    	mov    0x238(%eax),%eax
8010458c:	39 c2                	cmp    %eax,%edx
8010458e:	75 0d                	jne    8010459d <piperead+0x7d>
80104590:	8b 45 08             	mov    0x8(%ebp),%eax
80104593:	8b 80 40 02 00 00    	mov    0x240(%eax),%eax
80104599:	85 c0                	test   %eax,%eax
8010459b:	75 9e                	jne    8010453b <piperead+0x1b>
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
8010459d:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801045a4:	eb 48                	jmp    801045ee <piperead+0xce>
    if(p->nread == p->nwrite)
801045a6:	8b 45 08             	mov    0x8(%ebp),%eax
801045a9:	8b 90 34 02 00 00    	mov    0x234(%eax),%edx
801045af:	8b 45 08             	mov    0x8(%ebp),%eax
801045b2:	8b 80 38 02 00 00    	mov    0x238(%eax),%eax
801045b8:	39 c2                	cmp    %eax,%edx
801045ba:	74 3c                	je     801045f8 <piperead+0xd8>
      break;
    addr[i] = p->data[p->nread++ % PIPESIZE];
801045bc:	8b 45 08             	mov    0x8(%ebp),%eax
801045bf:	8b 80 34 02 00 00    	mov    0x234(%eax),%eax
801045c5:	8d 48 01             	lea    0x1(%eax),%ecx
801045c8:	8b 55 08             	mov    0x8(%ebp),%edx
801045cb:	89 8a 34 02 00 00    	mov    %ecx,0x234(%edx)
801045d1:	25 ff 01 00 00       	and    $0x1ff,%eax
801045d6:	89 c1                	mov    %eax,%ecx
801045d8:	8b 55 f4             	mov    -0xc(%ebp),%edx
801045db:	8b 45 0c             	mov    0xc(%ebp),%eax
801045de:	01 c2                	add    %eax,%edx
801045e0:	8b 45 08             	mov    0x8(%ebp),%eax
801045e3:	0f b6 44 08 34       	movzbl 0x34(%eax,%ecx,1),%eax
801045e8:	88 02                	mov    %al,(%edx)
  for(i = 0; i < n; i++){  //DOC: piperead-copy
801045ea:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801045ee:	8b 45 f4             	mov    -0xc(%ebp),%eax
801045f1:	3b 45 10             	cmp    0x10(%ebp),%eax
801045f4:	7c b0                	jl     801045a6 <piperead+0x86>
801045f6:	eb 01                	jmp    801045f9 <piperead+0xd9>
      break;
801045f8:	90                   	nop
  }
  wakeup(&p->nwrite);  //DOC: piperead-wakeup
801045f9:	8b 45 08             	mov    0x8(%ebp),%eax
801045fc:	05 38 02 00 00       	add    $0x238,%eax
80104601:	83 ec 0c             	sub    $0xc,%esp
80104604:	50                   	push   %eax
80104605:	e8 24 0a 00 00       	call   8010502e <wakeup>
8010460a:	83 c4 10             	add    $0x10,%esp
  release(&p->lock);
8010460d:	8b 45 08             	mov    0x8(%ebp),%eax
80104610:	83 ec 0c             	sub    $0xc,%esp
80104613:	50                   	push   %eax
80104614:	e8 9f 0c 00 00       	call   801052b8 <release>
80104619:	83 c4 10             	add    $0x10,%esp
  return i;
8010461c:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
8010461f:	c9                   	leave  
80104620:	c3                   	ret    

80104621 <readeflags>:
{
80104621:	55                   	push   %ebp
80104622:	89 e5                	mov    %esp,%ebp
80104624:	83 ec 10             	sub    $0x10,%esp
  asm volatile("pushfl; popl %0" : "=r" (eflags));
80104627:	9c                   	pushf  
80104628:	58                   	pop    %eax
80104629:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return eflags;
8010462c:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
8010462f:	c9                   	leave  
80104630:	c3                   	ret    

80104631 <sti>:
{
80104631:	55                   	push   %ebp
80104632:	89 e5                	mov    %esp,%ebp
  asm volatile("sti");
80104634:	fb                   	sti    
}
80104635:	90                   	nop
80104636:	5d                   	pop    %ebp
80104637:	c3                   	ret    

80104638 <halt>:
}

// CS550: to solve the 100%-CPU-utilization-when-idling problem - "hlt" instruction puts CPU to sleep
static inline void
halt()
{
80104638:	55                   	push   %ebp
80104639:	89 e5                	mov    %esp,%ebp
    asm volatile("hlt" : : :"memory");
8010463b:	f4                   	hlt    
}
8010463c:	90                   	nop
8010463d:	5d                   	pop    %ebp
8010463e:	c3                   	ret    

8010463f <pinit>:

static void wakeup1(void *chan);

void
pinit(void)
{
8010463f:	f3 0f 1e fb          	endbr32 
80104643:	55                   	push   %ebp
80104644:	89 e5                	mov    %esp,%ebp
80104646:	83 ec 08             	sub    $0x8,%esp
  initlock(&ptable.lock, "ptable");
80104649:	83 ec 08             	sub    $0x8,%esp
8010464c:	68 e9 8b 10 80       	push   $0x80108be9
80104651:	68 60 29 11 80       	push   $0x80112960
80104656:	e8 cc 0b 00 00       	call   80105227 <initlock>
8010465b:	83 c4 10             	add    $0x10,%esp
}
8010465e:	90                   	nop
8010465f:	c9                   	leave  
80104660:	c3                   	ret    

80104661 <allocproc>:
// If found, change state to EMBRYO and initialize
// state required to run in the kernel.
// Otherwise return 0.
static struct proc*
allocproc(void)
{
80104661:	f3 0f 1e fb          	endbr32 
80104665:	55                   	push   %ebp
80104666:	89 e5                	mov    %esp,%ebp
80104668:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  char *sp;

  acquire(&ptable.lock);
8010466b:	83 ec 0c             	sub    $0xc,%esp
8010466e:	68 60 29 11 80       	push   $0x80112960
80104673:	e8 d5 0b 00 00       	call   8010524d <acquire>
80104678:	83 c4 10             	add    $0x10,%esp
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
8010467b:	c7 45 f4 94 29 11 80 	movl   $0x80112994,-0xc(%ebp)
80104682:	eb 0e                	jmp    80104692 <allocproc+0x31>
    if(p->state == UNUSED)
80104684:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104687:	8b 40 0c             	mov    0xc(%eax),%eax
8010468a:	85 c0                	test   %eax,%eax
8010468c:	74 27                	je     801046b5 <allocproc+0x54>
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
8010468e:	83 45 f4 7c          	addl   $0x7c,-0xc(%ebp)
80104692:	81 7d f4 94 48 11 80 	cmpl   $0x80114894,-0xc(%ebp)
80104699:	72 e9                	jb     80104684 <allocproc+0x23>
      goto found;
  release(&ptable.lock);
8010469b:	83 ec 0c             	sub    $0xc,%esp
8010469e:	68 60 29 11 80       	push   $0x80112960
801046a3:	e8 10 0c 00 00       	call   801052b8 <release>
801046a8:	83 c4 10             	add    $0x10,%esp
  return 0;
801046ab:	b8 00 00 00 00       	mov    $0x0,%eax
801046b0:	e9 b6 00 00 00       	jmp    8010476b <allocproc+0x10a>
      goto found;
801046b5:	90                   	nop
801046b6:	f3 0f 1e fb          	endbr32 

found:
  p->state = EMBRYO;
801046ba:	8b 45 f4             	mov    -0xc(%ebp),%eax
801046bd:	c7 40 0c 01 00 00 00 	movl   $0x1,0xc(%eax)
  p->pid = nextpid++;
801046c4:	a1 04 b0 10 80       	mov    0x8010b004,%eax
801046c9:	8d 50 01             	lea    0x1(%eax),%edx
801046cc:	89 15 04 b0 10 80    	mov    %edx,0x8010b004
801046d2:	8b 55 f4             	mov    -0xc(%ebp),%edx
801046d5:	89 42 10             	mov    %eax,0x10(%edx)
  release(&ptable.lock);
801046d8:	83 ec 0c             	sub    $0xc,%esp
801046db:	68 60 29 11 80       	push   $0x80112960
801046e0:	e8 d3 0b 00 00       	call   801052b8 <release>
801046e5:	83 c4 10             	add    $0x10,%esp

  // Allocate kernel stack.
  if((p->kstack = kalloc()) == 0){
801046e8:	e8 8a e6 ff ff       	call   80102d77 <kalloc>
801046ed:	8b 55 f4             	mov    -0xc(%ebp),%edx
801046f0:	89 42 08             	mov    %eax,0x8(%edx)
801046f3:	8b 45 f4             	mov    -0xc(%ebp),%eax
801046f6:	8b 40 08             	mov    0x8(%eax),%eax
801046f9:	85 c0                	test   %eax,%eax
801046fb:	75 11                	jne    8010470e <allocproc+0xad>
    p->state = UNUSED;
801046fd:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104700:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
    return 0;
80104707:	b8 00 00 00 00       	mov    $0x0,%eax
8010470c:	eb 5d                	jmp    8010476b <allocproc+0x10a>
  }
  sp = p->kstack + KSTACKSIZE;
8010470e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104711:	8b 40 08             	mov    0x8(%eax),%eax
80104714:	05 00 10 00 00       	add    $0x1000,%eax
80104719:	89 45 f0             	mov    %eax,-0x10(%ebp)
  
  // Leave room for trap frame.
  sp -= sizeof *p->tf;
8010471c:	83 6d f0 4c          	subl   $0x4c,-0x10(%ebp)
  p->tf = (struct trapframe*)sp;
80104720:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104723:	8b 55 f0             	mov    -0x10(%ebp),%edx
80104726:	89 50 18             	mov    %edx,0x18(%eax)
  
  // Set up new context to start executing at forkret,
  // which returns to trapret.
  sp -= 4;
80104729:	83 6d f0 04          	subl   $0x4,-0x10(%ebp)
  *(uint*)sp = (uint)trapret;
8010472d:	ba 47 69 10 80       	mov    $0x80106947,%edx
80104732:	8b 45 f0             	mov    -0x10(%ebp),%eax
80104735:	89 10                	mov    %edx,(%eax)

  sp -= sizeof *p->context;
80104737:	83 6d f0 14          	subl   $0x14,-0x10(%ebp)
  p->context = (struct context*)sp;
8010473b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010473e:	8b 55 f0             	mov    -0x10(%ebp),%edx
80104741:	89 50 1c             	mov    %edx,0x1c(%eax)
  memset(p->context, 0, sizeof *p->context);
80104744:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104747:	8b 40 1c             	mov    0x1c(%eax),%eax
8010474a:	83 ec 04             	sub    $0x4,%esp
8010474d:	6a 14                	push   $0x14
8010474f:	6a 00                	push   $0x0
80104751:	50                   	push   %eax
80104752:	e8 72 0d 00 00       	call   801054c9 <memset>
80104757:	83 c4 10             	add    $0x10,%esp
  p->context->eip = (uint)forkret;
8010475a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010475d:	8b 40 1c             	mov    0x1c(%eax),%eax
80104760:	ba f0 4e 10 80       	mov    $0x80104ef0,%edx
80104765:	89 50 10             	mov    %edx,0x10(%eax)

  return p;
80104768:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
8010476b:	c9                   	leave  
8010476c:	c3                   	ret    

8010476d <userinit>:

//PAGEBREAK: 32
// Set up first user process.
void
userinit(void)
{
8010476d:	f3 0f 1e fb          	endbr32 
80104771:	55                   	push   %ebp
80104772:	89 e5                	mov    %esp,%ebp
80104774:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  extern char _binary_initcode_start[], _binary_initcode_size[];
  
  p = allocproc();
80104777:	e8 e5 fe ff ff       	call   80104661 <allocproc>
8010477c:	89 45 f4             	mov    %eax,-0xc(%ebp)
  initproc = p;
8010477f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104782:	a3 48 b6 10 80       	mov    %eax,0x8010b648
  if((p->pgdir = setupkvm()) == 0)
80104787:	e8 ac 38 00 00       	call   80108038 <setupkvm>
8010478c:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010478f:	89 42 04             	mov    %eax,0x4(%edx)
80104792:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104795:	8b 40 04             	mov    0x4(%eax),%eax
80104798:	85 c0                	test   %eax,%eax
8010479a:	75 0d                	jne    801047a9 <userinit+0x3c>
    panic("userinit: out of memory?");
8010479c:	83 ec 0c             	sub    $0xc,%esp
8010479f:	68 f0 8b 10 80       	push   $0x80108bf0
801047a4:	e8 ee bd ff ff       	call   80100597 <panic>
  inituvm(p->pgdir, _binary_initcode_start, (int)_binary_initcode_size);
801047a9:	ba 2c 00 00 00       	mov    $0x2c,%edx
801047ae:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047b1:	8b 40 04             	mov    0x4(%eax),%eax
801047b4:	83 ec 04             	sub    $0x4,%esp
801047b7:	52                   	push   %edx
801047b8:	68 e0 b4 10 80       	push   $0x8010b4e0
801047bd:	50                   	push   %eax
801047be:	e8 e0 3a 00 00       	call   801082a3 <inituvm>
801047c3:	83 c4 10             	add    $0x10,%esp
  p->sz = PGSIZE;
801047c6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047c9:	c7 00 00 10 00 00    	movl   $0x1000,(%eax)
  memset(p->tf, 0, sizeof(*p->tf));
801047cf:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047d2:	8b 40 18             	mov    0x18(%eax),%eax
801047d5:	83 ec 04             	sub    $0x4,%esp
801047d8:	6a 4c                	push   $0x4c
801047da:	6a 00                	push   $0x0
801047dc:	50                   	push   %eax
801047dd:	e8 e7 0c 00 00       	call   801054c9 <memset>
801047e2:	83 c4 10             	add    $0x10,%esp
  p->tf->cs = (SEG_UCODE << 3) | DPL_USER;
801047e5:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047e8:	8b 40 18             	mov    0x18(%eax),%eax
801047eb:	66 c7 40 3c 23 00    	movw   $0x23,0x3c(%eax)
  p->tf->ds = (SEG_UDATA << 3) | DPL_USER;
801047f1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801047f4:	8b 40 18             	mov    0x18(%eax),%eax
801047f7:	66 c7 40 2c 2b 00    	movw   $0x2b,0x2c(%eax)
  p->tf->es = p->tf->ds;
801047fd:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104800:	8b 50 18             	mov    0x18(%eax),%edx
80104803:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104806:	8b 40 18             	mov    0x18(%eax),%eax
80104809:	0f b7 52 2c          	movzwl 0x2c(%edx),%edx
8010480d:	66 89 50 28          	mov    %dx,0x28(%eax)
  p->tf->ss = p->tf->ds;
80104811:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104814:	8b 50 18             	mov    0x18(%eax),%edx
80104817:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010481a:	8b 40 18             	mov    0x18(%eax),%eax
8010481d:	0f b7 52 2c          	movzwl 0x2c(%edx),%edx
80104821:	66 89 50 48          	mov    %dx,0x48(%eax)
  p->tf->eflags = FL_IF;
80104825:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104828:	8b 40 18             	mov    0x18(%eax),%eax
8010482b:	c7 40 40 00 02 00 00 	movl   $0x200,0x40(%eax)
  p->tf->esp = PGSIZE;
80104832:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104835:	8b 40 18             	mov    0x18(%eax),%eax
80104838:	c7 40 44 00 10 00 00 	movl   $0x1000,0x44(%eax)
  p->tf->eip = 0;  // beginning of initcode.S
8010483f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104842:	8b 40 18             	mov    0x18(%eax),%eax
80104845:	c7 40 38 00 00 00 00 	movl   $0x0,0x38(%eax)

  safestrcpy(p->name, "initcode", sizeof(p->name));
8010484c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010484f:	83 c0 6c             	add    $0x6c,%eax
80104852:	83 ec 04             	sub    $0x4,%esp
80104855:	6a 10                	push   $0x10
80104857:	68 09 8c 10 80       	push   $0x80108c09
8010485c:	50                   	push   %eax
8010485d:	e8 82 0e 00 00       	call   801056e4 <safestrcpy>
80104862:	83 c4 10             	add    $0x10,%esp
  p->cwd = namei("/");
80104865:	83 ec 0c             	sub    $0xc,%esp
80104868:	68 12 8c 10 80       	push   $0x80108c12
8010486d:	e8 88 dd ff ff       	call   801025fa <namei>
80104872:	83 c4 10             	add    $0x10,%esp
80104875:	8b 55 f4             	mov    -0xc(%ebp),%edx
80104878:	89 42 68             	mov    %eax,0x68(%edx)

  p->state = RUNNABLE;
8010487b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010487e:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
}
80104885:	90                   	nop
80104886:	c9                   	leave  
80104887:	c3                   	ret    

80104888 <growproc>:

// Grow current process's memory by n bytes.
// Return 0 on success, -1 on failure.
int
growproc(int n)
{
80104888:	f3 0f 1e fb          	endbr32 
8010488c:	55                   	push   %ebp
8010488d:	89 e5                	mov    %esp,%ebp
8010488f:	83 ec 18             	sub    $0x18,%esp
  uint sz;
  
  sz = proc->sz;
80104892:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104898:	8b 00                	mov    (%eax),%eax
8010489a:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(n > 0){
8010489d:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
801048a1:	7e 31                	jle    801048d4 <growproc+0x4c>
    if((sz = allocuvm(proc->pgdir, sz, sz + n)) == 0)
801048a3:	8b 55 08             	mov    0x8(%ebp),%edx
801048a6:	8b 45 f4             	mov    -0xc(%ebp),%eax
801048a9:	01 c2                	add    %eax,%edx
801048ab:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801048b1:	8b 40 04             	mov    0x4(%eax),%eax
801048b4:	83 ec 04             	sub    $0x4,%esp
801048b7:	52                   	push   %edx
801048b8:	ff 75 f4             	pushl  -0xc(%ebp)
801048bb:	50                   	push   %eax
801048bc:	e8 37 3b 00 00       	call   801083f8 <allocuvm>
801048c1:	83 c4 10             	add    $0x10,%esp
801048c4:	89 45 f4             	mov    %eax,-0xc(%ebp)
801048c7:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801048cb:	75 3e                	jne    8010490b <growproc+0x83>
      return -1;
801048cd:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801048d2:	eb 59                	jmp    8010492d <growproc+0xa5>
  } else if(n < 0){
801048d4:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
801048d8:	79 31                	jns    8010490b <growproc+0x83>
    if((sz = deallocuvm(proc->pgdir, sz, sz + n)) == 0)
801048da:	8b 55 08             	mov    0x8(%ebp),%edx
801048dd:	8b 45 f4             	mov    -0xc(%ebp),%eax
801048e0:	01 c2                	add    %eax,%edx
801048e2:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801048e8:	8b 40 04             	mov    0x4(%eax),%eax
801048eb:	83 ec 04             	sub    $0x4,%esp
801048ee:	52                   	push   %edx
801048ef:	ff 75 f4             	pushl  -0xc(%ebp)
801048f2:	50                   	push   %eax
801048f3:	e8 cb 3b 00 00       	call   801084c3 <deallocuvm>
801048f8:	83 c4 10             	add    $0x10,%esp
801048fb:	89 45 f4             	mov    %eax,-0xc(%ebp)
801048fe:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80104902:	75 07                	jne    8010490b <growproc+0x83>
      return -1;
80104904:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80104909:	eb 22                	jmp    8010492d <growproc+0xa5>
  }
  proc->sz = sz;
8010490b:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104911:	8b 55 f4             	mov    -0xc(%ebp),%edx
80104914:	89 10                	mov    %edx,(%eax)
  switchuvm(proc);
80104916:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
8010491c:	83 ec 0c             	sub    $0xc,%esp
8010491f:	50                   	push   %eax
80104920:	e8 06 38 00 00       	call   8010812b <switchuvm>
80104925:	83 c4 10             	add    $0x10,%esp
  return 0;
80104928:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010492d:	c9                   	leave  
8010492e:	c3                   	ret    

8010492f <fork>:
// Create a new process copying p as the parent.
// Sets up stack to return as if from system call.
// Caller must set state of returned proc to RUNNABLE.
int
fork(void)
{
8010492f:	f3 0f 1e fb          	endbr32 
80104933:	55                   	push   %ebp
80104934:	89 e5                	mov    %esp,%ebp
80104936:	57                   	push   %edi
80104937:	56                   	push   %esi
80104938:	53                   	push   %ebx
80104939:	83 ec 1c             	sub    $0x1c,%esp
  int i, pid;
  struct proc *np;

  // Allocate process.
  if((np = allocproc()) == 0)
8010493c:	e8 20 fd ff ff       	call   80104661 <allocproc>
80104941:	89 45 e0             	mov    %eax,-0x20(%ebp)
80104944:	83 7d e0 00          	cmpl   $0x0,-0x20(%ebp)
80104948:	75 0a                	jne    80104954 <fork+0x25>
    return -1;
8010494a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010494f:	e9 64 01 00 00       	jmp    80104ab8 <fork+0x189>

  // Copy process state from p.
  if((np->pgdir = copyuvm(proc->pgdir, proc->sz)) == 0){
80104954:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
8010495a:	8b 10                	mov    (%eax),%edx
8010495c:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104962:	8b 40 04             	mov    0x4(%eax),%eax
80104965:	83 ec 08             	sub    $0x8,%esp
80104968:	52                   	push   %edx
80104969:	50                   	push   %eax
8010496a:	e8 fe 3c 00 00       	call   8010866d <copyuvm>
8010496f:	83 c4 10             	add    $0x10,%esp
80104972:	8b 55 e0             	mov    -0x20(%ebp),%edx
80104975:	89 42 04             	mov    %eax,0x4(%edx)
80104978:	8b 45 e0             	mov    -0x20(%ebp),%eax
8010497b:	8b 40 04             	mov    0x4(%eax),%eax
8010497e:	85 c0                	test   %eax,%eax
80104980:	75 30                	jne    801049b2 <fork+0x83>
    kfree(np->kstack);
80104982:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104985:	8b 40 08             	mov    0x8(%eax),%eax
80104988:	83 ec 0c             	sub    $0xc,%esp
8010498b:	50                   	push   %eax
8010498c:	e8 45 e3 ff ff       	call   80102cd6 <kfree>
80104991:	83 c4 10             	add    $0x10,%esp
    np->kstack = 0;
80104994:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104997:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
    np->state = UNUSED;
8010499e:	8b 45 e0             	mov    -0x20(%ebp),%eax
801049a1:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
    return -1;
801049a8:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801049ad:	e9 06 01 00 00       	jmp    80104ab8 <fork+0x189>
  }
  np->sz = proc->sz;
801049b2:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801049b8:	8b 10                	mov    (%eax),%edx
801049ba:	8b 45 e0             	mov    -0x20(%ebp),%eax
801049bd:	89 10                	mov    %edx,(%eax)
  np->parent = proc;
801049bf:	65 8b 15 04 00 00 00 	mov    %gs:0x4,%edx
801049c6:	8b 45 e0             	mov    -0x20(%ebp),%eax
801049c9:	89 50 14             	mov    %edx,0x14(%eax)
  *np->tf = *proc->tf;
801049cc:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801049d2:	8b 48 18             	mov    0x18(%eax),%ecx
801049d5:	8b 45 e0             	mov    -0x20(%ebp),%eax
801049d8:	8b 40 18             	mov    0x18(%eax),%eax
801049db:	89 c2                	mov    %eax,%edx
801049dd:	89 cb                	mov    %ecx,%ebx
801049df:	b8 13 00 00 00       	mov    $0x13,%eax
801049e4:	89 d7                	mov    %edx,%edi
801049e6:	89 de                	mov    %ebx,%esi
801049e8:	89 c1                	mov    %eax,%ecx
801049ea:	f3 a5                	rep movsl %ds:(%esi),%es:(%edi)

  // Clear %eax so that fork returns 0 in the child.
  np->tf->eax = 0;
801049ec:	8b 45 e0             	mov    -0x20(%ebp),%eax
801049ef:	8b 40 18             	mov    0x18(%eax),%eax
801049f2:	c7 40 1c 00 00 00 00 	movl   $0x0,0x1c(%eax)

  for(i = 0; i < NOFILE; i++)
801049f9:	c7 45 e4 00 00 00 00 	movl   $0x0,-0x1c(%ebp)
80104a00:	eb 41                	jmp    80104a43 <fork+0x114>
    if(proc->ofile[i])
80104a02:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104a08:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80104a0b:	83 c2 08             	add    $0x8,%edx
80104a0e:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80104a12:	85 c0                	test   %eax,%eax
80104a14:	74 29                	je     80104a3f <fork+0x110>
      np->ofile[i] = filedup(proc->ofile[i]);
80104a16:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104a1c:	8b 55 e4             	mov    -0x1c(%ebp),%edx
80104a1f:	83 c2 08             	add    $0x8,%edx
80104a22:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80104a26:	83 ec 0c             	sub    $0xc,%esp
80104a29:	50                   	push   %eax
80104a2a:	e8 40 c6 ff ff       	call   8010106f <filedup>
80104a2f:	83 c4 10             	add    $0x10,%esp
80104a32:	8b 55 e0             	mov    -0x20(%ebp),%edx
80104a35:	8b 4d e4             	mov    -0x1c(%ebp),%ecx
80104a38:	83 c1 08             	add    $0x8,%ecx
80104a3b:	89 44 8a 08          	mov    %eax,0x8(%edx,%ecx,4)
  for(i = 0; i < NOFILE; i++)
80104a3f:	83 45 e4 01          	addl   $0x1,-0x1c(%ebp)
80104a43:	83 7d e4 0f          	cmpl   $0xf,-0x1c(%ebp)
80104a47:	7e b9                	jle    80104a02 <fork+0xd3>
  np->cwd = idup(proc->cwd);
80104a49:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104a4f:	8b 40 68             	mov    0x68(%eax),%eax
80104a52:	83 ec 0c             	sub    $0xc,%esp
80104a55:	50                   	push   %eax
80104a56:	e8 78 cf ff ff       	call   801019d3 <idup>
80104a5b:	83 c4 10             	add    $0x10,%esp
80104a5e:	8b 55 e0             	mov    -0x20(%ebp),%edx
80104a61:	89 42 68             	mov    %eax,0x68(%edx)

  safestrcpy(np->name, proc->name, sizeof(proc->name));
80104a64:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104a6a:	8d 50 6c             	lea    0x6c(%eax),%edx
80104a6d:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104a70:	83 c0 6c             	add    $0x6c,%eax
80104a73:	83 ec 04             	sub    $0x4,%esp
80104a76:	6a 10                	push   $0x10
80104a78:	52                   	push   %edx
80104a79:	50                   	push   %eax
80104a7a:	e8 65 0c 00 00       	call   801056e4 <safestrcpy>
80104a7f:	83 c4 10             	add    $0x10,%esp
 
  pid = np->pid;
80104a82:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104a85:	8b 40 10             	mov    0x10(%eax),%eax
80104a88:	89 45 dc             	mov    %eax,-0x24(%ebp)

  // lock to force the compiler to emit the np->state write last.
  acquire(&ptable.lock);
80104a8b:	83 ec 0c             	sub    $0xc,%esp
80104a8e:	68 60 29 11 80       	push   $0x80112960
80104a93:	e8 b5 07 00 00       	call   8010524d <acquire>
80104a98:	83 c4 10             	add    $0x10,%esp
  np->state = RUNNABLE;
80104a9b:	8b 45 e0             	mov    -0x20(%ebp),%eax
80104a9e:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
  release(&ptable.lock);
80104aa5:	83 ec 0c             	sub    $0xc,%esp
80104aa8:	68 60 29 11 80       	push   $0x80112960
80104aad:	e8 06 08 00 00       	call   801052b8 <release>
80104ab2:	83 c4 10             	add    $0x10,%esp
  
  return pid;
80104ab5:	8b 45 dc             	mov    -0x24(%ebp),%eax
}
80104ab8:	8d 65 f4             	lea    -0xc(%ebp),%esp
80104abb:	5b                   	pop    %ebx
80104abc:	5e                   	pop    %esi
80104abd:	5f                   	pop    %edi
80104abe:	5d                   	pop    %ebp
80104abf:	c3                   	ret    

80104ac0 <exit>:
// Exit the current process.  Does not return.
// An exited process remains in the zombie state
// until its parent calls wait() to find out it exited.
void
exit(void)
{
80104ac0:	f3 0f 1e fb          	endbr32 
80104ac4:	55                   	push   %ebp
80104ac5:	89 e5                	mov    %esp,%ebp
80104ac7:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  int fd;

  if(proc == initproc)
80104aca:	65 8b 15 04 00 00 00 	mov    %gs:0x4,%edx
80104ad1:	a1 48 b6 10 80       	mov    0x8010b648,%eax
80104ad6:	39 c2                	cmp    %eax,%edx
80104ad8:	75 0d                	jne    80104ae7 <exit+0x27>
    panic("init exiting");
80104ada:	83 ec 0c             	sub    $0xc,%esp
80104add:	68 14 8c 10 80       	push   $0x80108c14
80104ae2:	e8 b0 ba ff ff       	call   80100597 <panic>

  // Close all open files.
  for(fd = 0; fd < NOFILE; fd++){
80104ae7:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
80104aee:	eb 48                	jmp    80104b38 <exit+0x78>
    if(proc->ofile[fd]){
80104af0:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104af6:	8b 55 f0             	mov    -0x10(%ebp),%edx
80104af9:	83 c2 08             	add    $0x8,%edx
80104afc:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80104b00:	85 c0                	test   %eax,%eax
80104b02:	74 30                	je     80104b34 <exit+0x74>
      fileclose(proc->ofile[fd]);
80104b04:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104b0a:	8b 55 f0             	mov    -0x10(%ebp),%edx
80104b0d:	83 c2 08             	add    $0x8,%edx
80104b10:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
80104b14:	83 ec 0c             	sub    $0xc,%esp
80104b17:	50                   	push   %eax
80104b18:	e8 a7 c5 ff ff       	call   801010c4 <fileclose>
80104b1d:	83 c4 10             	add    $0x10,%esp
      proc->ofile[fd] = 0;
80104b20:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104b26:	8b 55 f0             	mov    -0x10(%ebp),%edx
80104b29:	83 c2 08             	add    $0x8,%edx
80104b2c:	c7 44 90 08 00 00 00 	movl   $0x0,0x8(%eax,%edx,4)
80104b33:	00 
  for(fd = 0; fd < NOFILE; fd++){
80104b34:	83 45 f0 01          	addl   $0x1,-0x10(%ebp)
80104b38:	83 7d f0 0f          	cmpl   $0xf,-0x10(%ebp)
80104b3c:	7e b2                	jle    80104af0 <exit+0x30>
    }
  }

  begin_op();
80104b3e:	e8 5a eb ff ff       	call   8010369d <begin_op>
  iput(proc->cwd);
80104b43:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104b49:	8b 40 68             	mov    0x68(%eax),%eax
80104b4c:	83 ec 0c             	sub    $0xc,%esp
80104b4f:	50                   	push   %eax
80104b50:	e8 94 d0 ff ff       	call   80101be9 <iput>
80104b55:	83 c4 10             	add    $0x10,%esp
  end_op();
80104b58:	e8 d0 eb ff ff       	call   8010372d <end_op>
  proc->cwd = 0;
80104b5d:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104b63:	c7 40 68 00 00 00 00 	movl   $0x0,0x68(%eax)

  acquire(&ptable.lock);
80104b6a:	83 ec 0c             	sub    $0xc,%esp
80104b6d:	68 60 29 11 80       	push   $0x80112960
80104b72:	e8 d6 06 00 00       	call   8010524d <acquire>
80104b77:	83 c4 10             	add    $0x10,%esp

  // Parent might be sleeping in wait().
  wakeup1(proc->parent);
80104b7a:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104b80:	8b 40 14             	mov    0x14(%eax),%eax
80104b83:	83 ec 0c             	sub    $0xc,%esp
80104b86:	50                   	push   %eax
80104b87:	e8 5e 04 00 00       	call   80104fea <wakeup1>
80104b8c:	83 c4 10             	add    $0x10,%esp

  // Pass abandoned children to init.
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104b8f:	c7 45 f4 94 29 11 80 	movl   $0x80112994,-0xc(%ebp)
80104b96:	eb 3c                	jmp    80104bd4 <exit+0x114>
    if(p->parent == proc){
80104b98:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104b9b:	8b 50 14             	mov    0x14(%eax),%edx
80104b9e:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104ba4:	39 c2                	cmp    %eax,%edx
80104ba6:	75 28                	jne    80104bd0 <exit+0x110>
      p->parent = initproc;
80104ba8:	8b 15 48 b6 10 80    	mov    0x8010b648,%edx
80104bae:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104bb1:	89 50 14             	mov    %edx,0x14(%eax)
      if(p->state == ZOMBIE)
80104bb4:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104bb7:	8b 40 0c             	mov    0xc(%eax),%eax
80104bba:	83 f8 05             	cmp    $0x5,%eax
80104bbd:	75 11                	jne    80104bd0 <exit+0x110>
        wakeup1(initproc);
80104bbf:	a1 48 b6 10 80       	mov    0x8010b648,%eax
80104bc4:	83 ec 0c             	sub    $0xc,%esp
80104bc7:	50                   	push   %eax
80104bc8:	e8 1d 04 00 00       	call   80104fea <wakeup1>
80104bcd:	83 c4 10             	add    $0x10,%esp
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104bd0:	83 45 f4 7c          	addl   $0x7c,-0xc(%ebp)
80104bd4:	81 7d f4 94 48 11 80 	cmpl   $0x80114894,-0xc(%ebp)
80104bdb:	72 bb                	jb     80104b98 <exit+0xd8>
    }
  }

  // Jump into the scheduler, never to return.
  proc->state = ZOMBIE;
80104bdd:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104be3:	c7 40 0c 05 00 00 00 	movl   $0x5,0xc(%eax)
  sched();
80104bea:	e8 02 02 00 00       	call   80104df1 <sched>
  panic("zombie exit");
80104bef:	83 ec 0c             	sub    $0xc,%esp
80104bf2:	68 21 8c 10 80       	push   $0x80108c21
80104bf7:	e8 9b b9 ff ff       	call   80100597 <panic>

80104bfc <wait>:

// Wait for a child process to exit and return its pid.
// Return -1 if this process has no children.
int
wait(void)
{
80104bfc:	f3 0f 1e fb          	endbr32 
80104c00:	55                   	push   %ebp
80104c01:	89 e5                	mov    %esp,%ebp
80104c03:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  int havekids, pid;

  acquire(&ptable.lock);
80104c06:	83 ec 0c             	sub    $0xc,%esp
80104c09:	68 60 29 11 80       	push   $0x80112960
80104c0e:	e8 3a 06 00 00       	call   8010524d <acquire>
80104c13:	83 c4 10             	add    $0x10,%esp
  for(;;){
    // Scan through table looking for zombie children.
    havekids = 0;
80104c16:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104c1d:	c7 45 f4 94 29 11 80 	movl   $0x80112994,-0xc(%ebp)
80104c24:	e9 a6 00 00 00       	jmp    80104ccf <wait+0xd3>
      if(p->parent != proc)
80104c29:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104c2c:	8b 50 14             	mov    0x14(%eax),%edx
80104c2f:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104c35:	39 c2                	cmp    %eax,%edx
80104c37:	0f 85 8d 00 00 00    	jne    80104cca <wait+0xce>
        continue;
      havekids = 1;
80104c3d:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
      if(p->state == ZOMBIE){
80104c44:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104c47:	8b 40 0c             	mov    0xc(%eax),%eax
80104c4a:	83 f8 05             	cmp    $0x5,%eax
80104c4d:	75 7c                	jne    80104ccb <wait+0xcf>
        // Found one.
        pid = p->pid;
80104c4f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104c52:	8b 40 10             	mov    0x10(%eax),%eax
80104c55:	89 45 ec             	mov    %eax,-0x14(%ebp)
        kfree(p->kstack);
80104c58:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104c5b:	8b 40 08             	mov    0x8(%eax),%eax
80104c5e:	83 ec 0c             	sub    $0xc,%esp
80104c61:	50                   	push   %eax
80104c62:	e8 6f e0 ff ff       	call   80102cd6 <kfree>
80104c67:	83 c4 10             	add    $0x10,%esp
        p->kstack = 0;
80104c6a:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104c6d:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
        freevm(p->pgdir);
80104c74:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104c77:	8b 40 04             	mov    0x4(%eax),%eax
80104c7a:	83 ec 0c             	sub    $0xc,%esp
80104c7d:	50                   	push   %eax
80104c7e:	e8 01 39 00 00       	call   80108584 <freevm>
80104c83:	83 c4 10             	add    $0x10,%esp
        p->state = UNUSED;
80104c86:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104c89:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
        p->pid = 0;
80104c90:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104c93:	c7 40 10 00 00 00 00 	movl   $0x0,0x10(%eax)
        p->parent = 0;
80104c9a:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104c9d:	c7 40 14 00 00 00 00 	movl   $0x0,0x14(%eax)
        p->name[0] = 0;
80104ca4:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104ca7:	c6 40 6c 00          	movb   $0x0,0x6c(%eax)
        p->killed = 0;
80104cab:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104cae:	c7 40 24 00 00 00 00 	movl   $0x0,0x24(%eax)
        release(&ptable.lock);
80104cb5:	83 ec 0c             	sub    $0xc,%esp
80104cb8:	68 60 29 11 80       	push   $0x80112960
80104cbd:	e8 f6 05 00 00       	call   801052b8 <release>
80104cc2:	83 c4 10             	add    $0x10,%esp
        return pid;
80104cc5:	8b 45 ec             	mov    -0x14(%ebp),%eax
80104cc8:	eb 58                	jmp    80104d22 <wait+0x126>
        continue;
80104cca:	90                   	nop
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104ccb:	83 45 f4 7c          	addl   $0x7c,-0xc(%ebp)
80104ccf:	81 7d f4 94 48 11 80 	cmpl   $0x80114894,-0xc(%ebp)
80104cd6:	0f 82 4d ff ff ff    	jb     80104c29 <wait+0x2d>
      }
    }

    // No point waiting if we don't have any children.
    if(!havekids || proc->killed){
80104cdc:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80104ce0:	74 0d                	je     80104cef <wait+0xf3>
80104ce2:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104ce8:	8b 40 24             	mov    0x24(%eax),%eax
80104ceb:	85 c0                	test   %eax,%eax
80104ced:	74 17                	je     80104d06 <wait+0x10a>
      release(&ptable.lock);
80104cef:	83 ec 0c             	sub    $0xc,%esp
80104cf2:	68 60 29 11 80       	push   $0x80112960
80104cf7:	e8 bc 05 00 00       	call   801052b8 <release>
80104cfc:	83 c4 10             	add    $0x10,%esp
      return -1;
80104cff:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80104d04:	eb 1c                	jmp    80104d22 <wait+0x126>
    }

    // Wait for children to exit.  (See wakeup1 call in proc_exit.)
    sleep(proc, &ptable.lock);  //DOC: wait-sleep
80104d06:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104d0c:	83 ec 08             	sub    $0x8,%esp
80104d0f:	68 60 29 11 80       	push   $0x80112960
80104d14:	50                   	push   %eax
80104d15:	e8 20 02 00 00       	call   80104f3a <sleep>
80104d1a:	83 c4 10             	add    $0x10,%esp
    havekids = 0;
80104d1d:	e9 f4 fe ff ff       	jmp    80104c16 <wait+0x1a>
  }
}
80104d22:	c9                   	leave  
80104d23:	c3                   	ret    

80104d24 <scheduler>:
//  - swtch to start running that process
//  - eventually that process transfers control
//      via swtch back to the scheduler.
void
scheduler(void)
{
80104d24:	f3 0f 1e fb          	endbr32 
80104d28:	55                   	push   %ebp
80104d29:	89 e5                	mov    %esp,%ebp
80104d2b:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;
  int ran = 0; // CS350: to solve the 100%-CPU-utilization-when-idling problem
80104d2e:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)

  for(;;){
    // Enable interrupts on this processor.
    sti();
80104d35:	e8 f7 f8 ff ff       	call   80104631 <sti>

    // Loop over process table looking for process to run.
    acquire(&ptable.lock);
80104d3a:	83 ec 0c             	sub    $0xc,%esp
80104d3d:	68 60 29 11 80       	push   $0x80112960
80104d42:	e8 06 05 00 00       	call   8010524d <acquire>
80104d47:	83 c4 10             	add    $0x10,%esp
    ran = 0;
80104d4a:	c7 45 f0 00 00 00 00 	movl   $0x0,-0x10(%ebp)
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104d51:	c7 45 f4 94 29 11 80 	movl   $0x80112994,-0xc(%ebp)
80104d58:	eb 6a                	jmp    80104dc4 <scheduler+0xa0>
      if(p->state != RUNNABLE)
80104d5a:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104d5d:	8b 40 0c             	mov    0xc(%eax),%eax
80104d60:	83 f8 03             	cmp    $0x3,%eax
80104d63:	75 5a                	jne    80104dbf <scheduler+0x9b>
        continue;

      ran = 1;
80104d65:	c7 45 f0 01 00 00 00 	movl   $0x1,-0x10(%ebp)
      
      // Switch to chosen process.  It is the process's job
      // to release ptable.lock and then reacquire it
      // before jumping back to us.
      proc = p;
80104d6c:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104d6f:	65 a3 04 00 00 00    	mov    %eax,%gs:0x4
      switchuvm(p);
80104d75:	83 ec 0c             	sub    $0xc,%esp
80104d78:	ff 75 f4             	pushl  -0xc(%ebp)
80104d7b:	e8 ab 33 00 00       	call   8010812b <switchuvm>
80104d80:	83 c4 10             	add    $0x10,%esp
      p->state = RUNNING;
80104d83:	8b 45 f4             	mov    -0xc(%ebp),%eax
80104d86:	c7 40 0c 04 00 00 00 	movl   $0x4,0xc(%eax)
      swtch(&cpu->scheduler, proc->context);
80104d8d:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104d93:	8b 40 1c             	mov    0x1c(%eax),%eax
80104d96:	65 8b 15 00 00 00 00 	mov    %gs:0x0,%edx
80104d9d:	83 c2 04             	add    $0x4,%edx
80104da0:	83 ec 08             	sub    $0x8,%esp
80104da3:	50                   	push   %eax
80104da4:	52                   	push   %edx
80104da5:	e8 b3 09 00 00       	call   8010575d <swtch>
80104daa:	83 c4 10             	add    $0x10,%esp
      switchkvm();
80104dad:	e8 58 33 00 00       	call   8010810a <switchkvm>

      // Process is done running for now.
      // It should have changed its p->state before coming back.
      proc = 0;
80104db2:	65 c7 05 04 00 00 00 	movl   $0x0,%gs:0x4
80104db9:	00 00 00 00 
80104dbd:	eb 01                	jmp    80104dc0 <scheduler+0x9c>
        continue;
80104dbf:	90                   	nop
    for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80104dc0:	83 45 f4 7c          	addl   $0x7c,-0xc(%ebp)
80104dc4:	81 7d f4 94 48 11 80 	cmpl   $0x80114894,-0xc(%ebp)
80104dcb:	72 8d                	jb     80104d5a <scheduler+0x36>
    }
    release(&ptable.lock);
80104dcd:	83 ec 0c             	sub    $0xc,%esp
80104dd0:	68 60 29 11 80       	push   $0x80112960
80104dd5:	e8 de 04 00 00       	call   801052b8 <release>
80104dda:	83 c4 10             	add    $0x10,%esp

    if (ran == 0){
80104ddd:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80104de1:	0f 85 4e ff ff ff    	jne    80104d35 <scheduler+0x11>
        halt();
80104de7:	e8 4c f8 ff ff       	call   80104638 <halt>
    sti();
80104dec:	e9 44 ff ff ff       	jmp    80104d35 <scheduler+0x11>

80104df1 <sched>:

// Enter scheduler.  Must hold only ptable.lock
// and have changed proc->state.
void
sched(void)
{
80104df1:	f3 0f 1e fb          	endbr32 
80104df5:	55                   	push   %ebp
80104df6:	89 e5                	mov    %esp,%ebp
80104df8:	83 ec 18             	sub    $0x18,%esp
  int intena;

  if(!holding(&ptable.lock))
80104dfb:	83 ec 0c             	sub    $0xc,%esp
80104dfe:	68 60 29 11 80       	push   $0x80112960
80104e03:	e8 85 05 00 00       	call   8010538d <holding>
80104e08:	83 c4 10             	add    $0x10,%esp
80104e0b:	85 c0                	test   %eax,%eax
80104e0d:	75 0d                	jne    80104e1c <sched+0x2b>
    panic("sched ptable.lock");
80104e0f:	83 ec 0c             	sub    $0xc,%esp
80104e12:	68 2d 8c 10 80       	push   $0x80108c2d
80104e17:	e8 7b b7 ff ff       	call   80100597 <panic>
  if(cpu->ncli != 1)
80104e1c:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80104e22:	8b 80 ac 00 00 00    	mov    0xac(%eax),%eax
80104e28:	83 f8 01             	cmp    $0x1,%eax
80104e2b:	74 0d                	je     80104e3a <sched+0x49>
    panic("sched locks");
80104e2d:	83 ec 0c             	sub    $0xc,%esp
80104e30:	68 3f 8c 10 80       	push   $0x80108c3f
80104e35:	e8 5d b7 ff ff       	call   80100597 <panic>
  if(proc->state == RUNNING)
80104e3a:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104e40:	8b 40 0c             	mov    0xc(%eax),%eax
80104e43:	83 f8 04             	cmp    $0x4,%eax
80104e46:	75 0d                	jne    80104e55 <sched+0x64>
    panic("sched running");
80104e48:	83 ec 0c             	sub    $0xc,%esp
80104e4b:	68 4b 8c 10 80       	push   $0x80108c4b
80104e50:	e8 42 b7 ff ff       	call   80100597 <panic>
  if(readeflags()&FL_IF)
80104e55:	e8 c7 f7 ff ff       	call   80104621 <readeflags>
80104e5a:	25 00 02 00 00       	and    $0x200,%eax
80104e5f:	85 c0                	test   %eax,%eax
80104e61:	74 0d                	je     80104e70 <sched+0x7f>
    panic("sched interruptible");
80104e63:	83 ec 0c             	sub    $0xc,%esp
80104e66:	68 59 8c 10 80       	push   $0x80108c59
80104e6b:	e8 27 b7 ff ff       	call   80100597 <panic>
  intena = cpu->intena;
80104e70:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80104e76:	8b 80 b0 00 00 00    	mov    0xb0(%eax),%eax
80104e7c:	89 45 f4             	mov    %eax,-0xc(%ebp)
  swtch(&proc->context, cpu->scheduler);
80104e7f:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80104e85:	8b 40 04             	mov    0x4(%eax),%eax
80104e88:	65 8b 15 04 00 00 00 	mov    %gs:0x4,%edx
80104e8f:	83 c2 1c             	add    $0x1c,%edx
80104e92:	83 ec 08             	sub    $0x8,%esp
80104e95:	50                   	push   %eax
80104e96:	52                   	push   %edx
80104e97:	e8 c1 08 00 00       	call   8010575d <swtch>
80104e9c:	83 c4 10             	add    $0x10,%esp
  cpu->intena = intena;
80104e9f:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80104ea5:	8b 55 f4             	mov    -0xc(%ebp),%edx
80104ea8:	89 90 b0 00 00 00    	mov    %edx,0xb0(%eax)
}
80104eae:	90                   	nop
80104eaf:	c9                   	leave  
80104eb0:	c3                   	ret    

80104eb1 <yield>:

// Give up the CPU for one scheduling round.
void
yield(void)
{
80104eb1:	f3 0f 1e fb          	endbr32 
80104eb5:	55                   	push   %ebp
80104eb6:	89 e5                	mov    %esp,%ebp
80104eb8:	83 ec 08             	sub    $0x8,%esp
  acquire(&ptable.lock);  //DOC: yieldlock
80104ebb:	83 ec 0c             	sub    $0xc,%esp
80104ebe:	68 60 29 11 80       	push   $0x80112960
80104ec3:	e8 85 03 00 00       	call   8010524d <acquire>
80104ec8:	83 c4 10             	add    $0x10,%esp
  proc->state = RUNNABLE;
80104ecb:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104ed1:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
  sched();
80104ed8:	e8 14 ff ff ff       	call   80104df1 <sched>
  release(&ptable.lock);
80104edd:	83 ec 0c             	sub    $0xc,%esp
80104ee0:	68 60 29 11 80       	push   $0x80112960
80104ee5:	e8 ce 03 00 00       	call   801052b8 <release>
80104eea:	83 c4 10             	add    $0x10,%esp
}
80104eed:	90                   	nop
80104eee:	c9                   	leave  
80104eef:	c3                   	ret    

80104ef0 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch here.  "Return" to user space.
void
forkret(void)
{
80104ef0:	f3 0f 1e fb          	endbr32 
80104ef4:	55                   	push   %ebp
80104ef5:	89 e5                	mov    %esp,%ebp
80104ef7:	83 ec 08             	sub    $0x8,%esp
  static int first = 1;
  // Still holding ptable.lock from scheduler.
  release(&ptable.lock);
80104efa:	83 ec 0c             	sub    $0xc,%esp
80104efd:	68 60 29 11 80       	push   $0x80112960
80104f02:	e8 b1 03 00 00       	call   801052b8 <release>
80104f07:	83 c4 10             	add    $0x10,%esp

  if (first) {
80104f0a:	a1 08 b0 10 80       	mov    0x8010b008,%eax
80104f0f:	85 c0                	test   %eax,%eax
80104f11:	74 24                	je     80104f37 <forkret+0x47>
    // Some initialization functions must be run in the context
    // of a regular process (e.g., they call sleep), and thus cannot 
    // be run from main().
    first = 0;
80104f13:	c7 05 08 b0 10 80 00 	movl   $0x0,0x8010b008
80104f1a:	00 00 00 
    iinit(ROOTDEV);
80104f1d:	83 ec 0c             	sub    $0xc,%esp
80104f20:	6a 01                	push   $0x1
80104f22:	e8 aa c7 ff ff       	call   801016d1 <iinit>
80104f27:	83 c4 10             	add    $0x10,%esp
    initlog(ROOTDEV);
80104f2a:	83 ec 0c             	sub    $0xc,%esp
80104f2d:	6a 01                	push   $0x1
80104f2f:	e8 36 e5 ff ff       	call   8010346a <initlog>
80104f34:	83 c4 10             	add    $0x10,%esp
  }
  
  // Return to "caller", actually trapret (see allocproc).
}
80104f37:	90                   	nop
80104f38:	c9                   	leave  
80104f39:	c3                   	ret    

80104f3a <sleep>:

// Atomically release lock and sleep on chan.
// Reacquires lock when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
80104f3a:	f3 0f 1e fb          	endbr32 
80104f3e:	55                   	push   %ebp
80104f3f:	89 e5                	mov    %esp,%ebp
80104f41:	83 ec 08             	sub    $0x8,%esp
  if(proc == 0)
80104f44:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104f4a:	85 c0                	test   %eax,%eax
80104f4c:	75 0d                	jne    80104f5b <sleep+0x21>
    panic("sleep");
80104f4e:	83 ec 0c             	sub    $0xc,%esp
80104f51:	68 6d 8c 10 80       	push   $0x80108c6d
80104f56:	e8 3c b6 ff ff       	call   80100597 <panic>

  if(lk == 0)
80104f5b:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
80104f5f:	75 0d                	jne    80104f6e <sleep+0x34>
    panic("sleep without lk");
80104f61:	83 ec 0c             	sub    $0xc,%esp
80104f64:	68 73 8c 10 80       	push   $0x80108c73
80104f69:	e8 29 b6 ff ff       	call   80100597 <panic>
  // change p->state and then call sched.
  // Once we hold ptable.lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup runs with ptable.lock locked),
  // so it's okay to release lk.
  if(lk != &ptable.lock){  //DOC: sleeplock0
80104f6e:	81 7d 0c 60 29 11 80 	cmpl   $0x80112960,0xc(%ebp)
80104f75:	74 1e                	je     80104f95 <sleep+0x5b>
    acquire(&ptable.lock);  //DOC: sleeplock1
80104f77:	83 ec 0c             	sub    $0xc,%esp
80104f7a:	68 60 29 11 80       	push   $0x80112960
80104f7f:	e8 c9 02 00 00       	call   8010524d <acquire>
80104f84:	83 c4 10             	add    $0x10,%esp
    release(lk);
80104f87:	83 ec 0c             	sub    $0xc,%esp
80104f8a:	ff 75 0c             	pushl  0xc(%ebp)
80104f8d:	e8 26 03 00 00       	call   801052b8 <release>
80104f92:	83 c4 10             	add    $0x10,%esp
  }

  // Go to sleep.
  proc->chan = chan;
80104f95:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104f9b:	8b 55 08             	mov    0x8(%ebp),%edx
80104f9e:	89 50 20             	mov    %edx,0x20(%eax)
  proc->state = SLEEPING;
80104fa1:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104fa7:	c7 40 0c 02 00 00 00 	movl   $0x2,0xc(%eax)
  sched();
80104fae:	e8 3e fe ff ff       	call   80104df1 <sched>

  // Tidy up.
  proc->chan = 0;
80104fb3:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80104fb9:	c7 40 20 00 00 00 00 	movl   $0x0,0x20(%eax)

  // Reacquire original lock.
  if(lk != &ptable.lock){  //DOC: sleeplock2
80104fc0:	81 7d 0c 60 29 11 80 	cmpl   $0x80112960,0xc(%ebp)
80104fc7:	74 1e                	je     80104fe7 <sleep+0xad>
    release(&ptable.lock);
80104fc9:	83 ec 0c             	sub    $0xc,%esp
80104fcc:	68 60 29 11 80       	push   $0x80112960
80104fd1:	e8 e2 02 00 00       	call   801052b8 <release>
80104fd6:	83 c4 10             	add    $0x10,%esp
    acquire(lk);
80104fd9:	83 ec 0c             	sub    $0xc,%esp
80104fdc:	ff 75 0c             	pushl  0xc(%ebp)
80104fdf:	e8 69 02 00 00       	call   8010524d <acquire>
80104fe4:	83 c4 10             	add    $0x10,%esp
  }
}
80104fe7:	90                   	nop
80104fe8:	c9                   	leave  
80104fe9:	c3                   	ret    

80104fea <wakeup1>:
//PAGEBREAK!
// Wake up all processes sleeping on chan.
// The ptable lock must be held.
static void
wakeup1(void *chan)
{
80104fea:	f3 0f 1e fb          	endbr32 
80104fee:	55                   	push   %ebp
80104fef:	89 e5                	mov    %esp,%ebp
80104ff1:	83 ec 10             	sub    $0x10,%esp
  struct proc *p;

  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
80104ff4:	c7 45 fc 94 29 11 80 	movl   $0x80112994,-0x4(%ebp)
80104ffb:	eb 24                	jmp    80105021 <wakeup1+0x37>
    if(p->state == SLEEPING && p->chan == chan)
80104ffd:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105000:	8b 40 0c             	mov    0xc(%eax),%eax
80105003:	83 f8 02             	cmp    $0x2,%eax
80105006:	75 15                	jne    8010501d <wakeup1+0x33>
80105008:	8b 45 fc             	mov    -0x4(%ebp),%eax
8010500b:	8b 40 20             	mov    0x20(%eax),%eax
8010500e:	39 45 08             	cmp    %eax,0x8(%ebp)
80105011:	75 0a                	jne    8010501d <wakeup1+0x33>
      p->state = RUNNABLE;
80105013:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105016:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++)
8010501d:	83 45 fc 7c          	addl   $0x7c,-0x4(%ebp)
80105021:	81 7d fc 94 48 11 80 	cmpl   $0x80114894,-0x4(%ebp)
80105028:	72 d3                	jb     80104ffd <wakeup1+0x13>
}
8010502a:	90                   	nop
8010502b:	90                   	nop
8010502c:	c9                   	leave  
8010502d:	c3                   	ret    

8010502e <wakeup>:

// Wake up all processes sleeping on chan.
void
wakeup(void *chan)
{
8010502e:	f3 0f 1e fb          	endbr32 
80105032:	55                   	push   %ebp
80105033:	89 e5                	mov    %esp,%ebp
80105035:	83 ec 08             	sub    $0x8,%esp
  acquire(&ptable.lock);
80105038:	83 ec 0c             	sub    $0xc,%esp
8010503b:	68 60 29 11 80       	push   $0x80112960
80105040:	e8 08 02 00 00       	call   8010524d <acquire>
80105045:	83 c4 10             	add    $0x10,%esp
  wakeup1(chan);
80105048:	83 ec 0c             	sub    $0xc,%esp
8010504b:	ff 75 08             	pushl  0x8(%ebp)
8010504e:	e8 97 ff ff ff       	call   80104fea <wakeup1>
80105053:	83 c4 10             	add    $0x10,%esp
  release(&ptable.lock);
80105056:	83 ec 0c             	sub    $0xc,%esp
80105059:	68 60 29 11 80       	push   $0x80112960
8010505e:	e8 55 02 00 00       	call   801052b8 <release>
80105063:	83 c4 10             	add    $0x10,%esp
}
80105066:	90                   	nop
80105067:	c9                   	leave  
80105068:	c3                   	ret    

80105069 <kill>:
// Kill the process with the given pid.
// Process won't exit until it returns
// to user space (see trap in trap.c).
int
kill(int pid)
{
80105069:	f3 0f 1e fb          	endbr32 
8010506d:	55                   	push   %ebp
8010506e:	89 e5                	mov    %esp,%ebp
80105070:	83 ec 18             	sub    $0x18,%esp
  struct proc *p;

  acquire(&ptable.lock);
80105073:	83 ec 0c             	sub    $0xc,%esp
80105076:	68 60 29 11 80       	push   $0x80112960
8010507b:	e8 cd 01 00 00       	call   8010524d <acquire>
80105080:	83 c4 10             	add    $0x10,%esp
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
80105083:	c7 45 f4 94 29 11 80 	movl   $0x80112994,-0xc(%ebp)
8010508a:	eb 45                	jmp    801050d1 <kill+0x68>
    if(p->pid == pid){
8010508c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010508f:	8b 40 10             	mov    0x10(%eax),%eax
80105092:	39 45 08             	cmp    %eax,0x8(%ebp)
80105095:	75 36                	jne    801050cd <kill+0x64>
      p->killed = 1;
80105097:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010509a:	c7 40 24 01 00 00 00 	movl   $0x1,0x24(%eax)
      // Wake process from sleep if necessary.
      if(p->state == SLEEPING)
801050a1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801050a4:	8b 40 0c             	mov    0xc(%eax),%eax
801050a7:	83 f8 02             	cmp    $0x2,%eax
801050aa:	75 0a                	jne    801050b6 <kill+0x4d>
        p->state = RUNNABLE;
801050ac:	8b 45 f4             	mov    -0xc(%ebp),%eax
801050af:	c7 40 0c 03 00 00 00 	movl   $0x3,0xc(%eax)
      release(&ptable.lock);
801050b6:	83 ec 0c             	sub    $0xc,%esp
801050b9:	68 60 29 11 80       	push   $0x80112960
801050be:	e8 f5 01 00 00       	call   801052b8 <release>
801050c3:	83 c4 10             	add    $0x10,%esp
      return 0;
801050c6:	b8 00 00 00 00       	mov    $0x0,%eax
801050cb:	eb 22                	jmp    801050ef <kill+0x86>
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
801050cd:	83 45 f4 7c          	addl   $0x7c,-0xc(%ebp)
801050d1:	81 7d f4 94 48 11 80 	cmpl   $0x80114894,-0xc(%ebp)
801050d8:	72 b2                	jb     8010508c <kill+0x23>
    }
  }
  release(&ptable.lock);
801050da:	83 ec 0c             	sub    $0xc,%esp
801050dd:	68 60 29 11 80       	push   $0x80112960
801050e2:	e8 d1 01 00 00       	call   801052b8 <release>
801050e7:	83 c4 10             	add    $0x10,%esp
  return -1;
801050ea:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
801050ef:	c9                   	leave  
801050f0:	c3                   	ret    

801050f1 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
801050f1:	f3 0f 1e fb          	endbr32 
801050f5:	55                   	push   %ebp
801050f6:	89 e5                	mov    %esp,%ebp
801050f8:	83 ec 48             	sub    $0x48,%esp
  int i;
  struct proc *p;
  char *state;
  uint pc[10];
  
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
801050fb:	c7 45 f0 94 29 11 80 	movl   $0x80112994,-0x10(%ebp)
80105102:	e9 d7 00 00 00       	jmp    801051de <procdump+0xed>
    if(p->state == UNUSED)
80105107:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010510a:	8b 40 0c             	mov    0xc(%eax),%eax
8010510d:	85 c0                	test   %eax,%eax
8010510f:	0f 84 c4 00 00 00    	je     801051d9 <procdump+0xe8>
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
80105115:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105118:	8b 40 0c             	mov    0xc(%eax),%eax
8010511b:	83 f8 05             	cmp    $0x5,%eax
8010511e:	77 23                	ja     80105143 <procdump+0x52>
80105120:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105123:	8b 40 0c             	mov    0xc(%eax),%eax
80105126:	8b 04 85 0c b0 10 80 	mov    -0x7fef4ff4(,%eax,4),%eax
8010512d:	85 c0                	test   %eax,%eax
8010512f:	74 12                	je     80105143 <procdump+0x52>
      state = states[p->state];
80105131:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105134:	8b 40 0c             	mov    0xc(%eax),%eax
80105137:	8b 04 85 0c b0 10 80 	mov    -0x7fef4ff4(,%eax,4),%eax
8010513e:	89 45 ec             	mov    %eax,-0x14(%ebp)
80105141:	eb 07                	jmp    8010514a <procdump+0x59>
    else
      state = "???";
80105143:	c7 45 ec 84 8c 10 80 	movl   $0x80108c84,-0x14(%ebp)
    cprintf("%d %s %s", p->pid, state, p->name);
8010514a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010514d:	8d 50 6c             	lea    0x6c(%eax),%edx
80105150:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105153:	8b 40 10             	mov    0x10(%eax),%eax
80105156:	52                   	push   %edx
80105157:	ff 75 ec             	pushl  -0x14(%ebp)
8010515a:	50                   	push   %eax
8010515b:	68 88 8c 10 80       	push   $0x80108c88
80105160:	e8 79 b2 ff ff       	call   801003de <cprintf>
80105165:	83 c4 10             	add    $0x10,%esp
    if(p->state == SLEEPING){
80105168:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010516b:	8b 40 0c             	mov    0xc(%eax),%eax
8010516e:	83 f8 02             	cmp    $0x2,%eax
80105171:	75 54                	jne    801051c7 <procdump+0xd6>
      getcallerpcs((uint*)p->context->ebp+2, pc);
80105173:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105176:	8b 40 1c             	mov    0x1c(%eax),%eax
80105179:	8b 40 0c             	mov    0xc(%eax),%eax
8010517c:	83 c0 08             	add    $0x8,%eax
8010517f:	89 c2                	mov    %eax,%edx
80105181:	83 ec 08             	sub    $0x8,%esp
80105184:	8d 45 c4             	lea    -0x3c(%ebp),%eax
80105187:	50                   	push   %eax
80105188:	52                   	push   %edx
80105189:	e8 80 01 00 00       	call   8010530e <getcallerpcs>
8010518e:	83 c4 10             	add    $0x10,%esp
      for(i=0; i<10 && pc[i] != 0; i++)
80105191:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80105198:	eb 1c                	jmp    801051b6 <procdump+0xc5>
        cprintf(" %p", pc[i]);
8010519a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010519d:	8b 44 85 c4          	mov    -0x3c(%ebp,%eax,4),%eax
801051a1:	83 ec 08             	sub    $0x8,%esp
801051a4:	50                   	push   %eax
801051a5:	68 91 8c 10 80       	push   $0x80108c91
801051aa:	e8 2f b2 ff ff       	call   801003de <cprintf>
801051af:	83 c4 10             	add    $0x10,%esp
      for(i=0; i<10 && pc[i] != 0; i++)
801051b2:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
801051b6:	83 7d f4 09          	cmpl   $0x9,-0xc(%ebp)
801051ba:	7f 0b                	jg     801051c7 <procdump+0xd6>
801051bc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801051bf:	8b 44 85 c4          	mov    -0x3c(%ebp,%eax,4),%eax
801051c3:	85 c0                	test   %eax,%eax
801051c5:	75 d3                	jne    8010519a <procdump+0xa9>
    }
    cprintf("\n");
801051c7:	83 ec 0c             	sub    $0xc,%esp
801051ca:	68 95 8c 10 80       	push   $0x80108c95
801051cf:	e8 0a b2 ff ff       	call   801003de <cprintf>
801051d4:	83 c4 10             	add    $0x10,%esp
801051d7:	eb 01                	jmp    801051da <procdump+0xe9>
      continue;
801051d9:	90                   	nop
  for(p = ptable.proc; p < &ptable.proc[NPROC]; p++){
801051da:	83 45 f0 7c          	addl   $0x7c,-0x10(%ebp)
801051de:	81 7d f0 94 48 11 80 	cmpl   $0x80114894,-0x10(%ebp)
801051e5:	0f 82 1c ff ff ff    	jb     80105107 <procdump+0x16>
  }
}
801051eb:	90                   	nop
801051ec:	90                   	nop
801051ed:	c9                   	leave  
801051ee:	c3                   	ret    

801051ef <readeflags>:
{
801051ef:	55                   	push   %ebp
801051f0:	89 e5                	mov    %esp,%ebp
801051f2:	83 ec 10             	sub    $0x10,%esp
  asm volatile("pushfl; popl %0" : "=r" (eflags));
801051f5:	9c                   	pushf  
801051f6:	58                   	pop    %eax
801051f7:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return eflags;
801051fa:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
801051fd:	c9                   	leave  
801051fe:	c3                   	ret    

801051ff <cli>:
{
801051ff:	55                   	push   %ebp
80105200:	89 e5                	mov    %esp,%ebp
  asm volatile("cli");
80105202:	fa                   	cli    
}
80105203:	90                   	nop
80105204:	5d                   	pop    %ebp
80105205:	c3                   	ret    

80105206 <sti>:
{
80105206:	55                   	push   %ebp
80105207:	89 e5                	mov    %esp,%ebp
  asm volatile("sti");
80105209:	fb                   	sti    
}
8010520a:	90                   	nop
8010520b:	5d                   	pop    %ebp
8010520c:	c3                   	ret    

8010520d <xchg>:
{
8010520d:	55                   	push   %ebp
8010520e:	89 e5                	mov    %esp,%ebp
80105210:	83 ec 10             	sub    $0x10,%esp
  asm volatile("lock; xchgl %0, %1" :
80105213:	8b 55 08             	mov    0x8(%ebp),%edx
80105216:	8b 45 0c             	mov    0xc(%ebp),%eax
80105219:	8b 4d 08             	mov    0x8(%ebp),%ecx
8010521c:	f0 87 02             	lock xchg %eax,(%edx)
8010521f:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return result;
80105222:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80105225:	c9                   	leave  
80105226:	c3                   	ret    

80105227 <initlock>:
#include "proc.h"
#include "spinlock.h"

void
initlock(struct spinlock *lk, char *name)
{
80105227:	f3 0f 1e fb          	endbr32 
8010522b:	55                   	push   %ebp
8010522c:	89 e5                	mov    %esp,%ebp
  lk->name = name;
8010522e:	8b 45 08             	mov    0x8(%ebp),%eax
80105231:	8b 55 0c             	mov    0xc(%ebp),%edx
80105234:	89 50 04             	mov    %edx,0x4(%eax)
  lk->locked = 0;
80105237:	8b 45 08             	mov    0x8(%ebp),%eax
8010523a:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  lk->cpu = 0;
80105240:	8b 45 08             	mov    0x8(%ebp),%eax
80105243:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
}
8010524a:	90                   	nop
8010524b:	5d                   	pop    %ebp
8010524c:	c3                   	ret    

8010524d <acquire>:
// Loops (spins) until the lock is acquired.
// Holding a lock for a long time may cause
// other CPUs to waste time spinning to acquire it.
void
acquire(struct spinlock *lk)
{
8010524d:	f3 0f 1e fb          	endbr32 
80105251:	55                   	push   %ebp
80105252:	89 e5                	mov    %esp,%ebp
80105254:	83 ec 08             	sub    $0x8,%esp
  pushcli(); // disable interrupts to avoid deadlock.
80105257:	e8 5f 01 00 00       	call   801053bb <pushcli>
  if(holding(lk))
8010525c:	8b 45 08             	mov    0x8(%ebp),%eax
8010525f:	83 ec 0c             	sub    $0xc,%esp
80105262:	50                   	push   %eax
80105263:	e8 25 01 00 00       	call   8010538d <holding>
80105268:	83 c4 10             	add    $0x10,%esp
8010526b:	85 c0                	test   %eax,%eax
8010526d:	74 0d                	je     8010527c <acquire+0x2f>
    panic("acquire");
8010526f:	83 ec 0c             	sub    $0xc,%esp
80105272:	68 c1 8c 10 80       	push   $0x80108cc1
80105277:	e8 1b b3 ff ff       	call   80100597 <panic>

  // The xchg is atomic.
  // It also serializes, so that reads after acquire are not
  // reordered before it. 
  while(xchg(&lk->locked, 1) != 0)
8010527c:	90                   	nop
8010527d:	8b 45 08             	mov    0x8(%ebp),%eax
80105280:	83 ec 08             	sub    $0x8,%esp
80105283:	6a 01                	push   $0x1
80105285:	50                   	push   %eax
80105286:	e8 82 ff ff ff       	call   8010520d <xchg>
8010528b:	83 c4 10             	add    $0x10,%esp
8010528e:	85 c0                	test   %eax,%eax
80105290:	75 eb                	jne    8010527d <acquire+0x30>
    ;

  // Record info about lock acquisition for debugging.
  lk->cpu = cpu;
80105292:	8b 45 08             	mov    0x8(%ebp),%eax
80105295:	65 8b 15 00 00 00 00 	mov    %gs:0x0,%edx
8010529c:	89 50 08             	mov    %edx,0x8(%eax)
  getcallerpcs(&lk, lk->pcs);
8010529f:	8b 45 08             	mov    0x8(%ebp),%eax
801052a2:	83 c0 0c             	add    $0xc,%eax
801052a5:	83 ec 08             	sub    $0x8,%esp
801052a8:	50                   	push   %eax
801052a9:	8d 45 08             	lea    0x8(%ebp),%eax
801052ac:	50                   	push   %eax
801052ad:	e8 5c 00 00 00       	call   8010530e <getcallerpcs>
801052b2:	83 c4 10             	add    $0x10,%esp
}
801052b5:	90                   	nop
801052b6:	c9                   	leave  
801052b7:	c3                   	ret    

801052b8 <release>:

// Release the lock.
void
release(struct spinlock *lk)
{
801052b8:	f3 0f 1e fb          	endbr32 
801052bc:	55                   	push   %ebp
801052bd:	89 e5                	mov    %esp,%ebp
801052bf:	83 ec 08             	sub    $0x8,%esp
  if(!holding(lk))
801052c2:	83 ec 0c             	sub    $0xc,%esp
801052c5:	ff 75 08             	pushl  0x8(%ebp)
801052c8:	e8 c0 00 00 00       	call   8010538d <holding>
801052cd:	83 c4 10             	add    $0x10,%esp
801052d0:	85 c0                	test   %eax,%eax
801052d2:	75 0d                	jne    801052e1 <release+0x29>
    panic("release");
801052d4:	83 ec 0c             	sub    $0xc,%esp
801052d7:	68 c9 8c 10 80       	push   $0x80108cc9
801052dc:	e8 b6 b2 ff ff       	call   80100597 <panic>

  lk->pcs[0] = 0;
801052e1:	8b 45 08             	mov    0x8(%ebp),%eax
801052e4:	c7 40 0c 00 00 00 00 	movl   $0x0,0xc(%eax)
  lk->cpu = 0;
801052eb:	8b 45 08             	mov    0x8(%ebp),%eax
801052ee:	c7 40 08 00 00 00 00 	movl   $0x0,0x8(%eax)
  // But the 2007 Intel 64 Architecture Memory Ordering White
  // Paper says that Intel 64 and IA-32 will not move a load
  // after a store. So lock->locked = 0 would work here.
  // The xchg being asm volatile ensures gcc emits it after
  // the above assignments (and after the critical section).
  xchg(&lk->locked, 0);
801052f5:	8b 45 08             	mov    0x8(%ebp),%eax
801052f8:	83 ec 08             	sub    $0x8,%esp
801052fb:	6a 00                	push   $0x0
801052fd:	50                   	push   %eax
801052fe:	e8 0a ff ff ff       	call   8010520d <xchg>
80105303:	83 c4 10             	add    $0x10,%esp

  popcli();
80105306:	e8 f9 00 00 00       	call   80105404 <popcli>
}
8010530b:	90                   	nop
8010530c:	c9                   	leave  
8010530d:	c3                   	ret    

8010530e <getcallerpcs>:

// Record the current call stack in pcs[] by following the %ebp chain.
void
getcallerpcs(void *v, uint pcs[])
{
8010530e:	f3 0f 1e fb          	endbr32 
80105312:	55                   	push   %ebp
80105313:	89 e5                	mov    %esp,%ebp
80105315:	83 ec 10             	sub    $0x10,%esp
  uint *ebp;
  int i;
  
  ebp = (uint*)v - 2;
80105318:	8b 45 08             	mov    0x8(%ebp),%eax
8010531b:	83 e8 08             	sub    $0x8,%eax
8010531e:	89 45 fc             	mov    %eax,-0x4(%ebp)
  for(i = 0; i < 10; i++){
80105321:	c7 45 f8 00 00 00 00 	movl   $0x0,-0x8(%ebp)
80105328:	eb 38                	jmp    80105362 <getcallerpcs+0x54>
    if(ebp == 0 || ebp < (uint*)KERNBASE || ebp == (uint*)0xffffffff)
8010532a:	83 7d fc 00          	cmpl   $0x0,-0x4(%ebp)
8010532e:	74 53                	je     80105383 <getcallerpcs+0x75>
80105330:	81 7d fc ff ff ff 7f 	cmpl   $0x7fffffff,-0x4(%ebp)
80105337:	76 4a                	jbe    80105383 <getcallerpcs+0x75>
80105339:	83 7d fc ff          	cmpl   $0xffffffff,-0x4(%ebp)
8010533d:	74 44                	je     80105383 <getcallerpcs+0x75>
      break;
    pcs[i] = ebp[1];     // saved %eip
8010533f:	8b 45 f8             	mov    -0x8(%ebp),%eax
80105342:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80105349:	8b 45 0c             	mov    0xc(%ebp),%eax
8010534c:	01 c2                	add    %eax,%edx
8010534e:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105351:	8b 40 04             	mov    0x4(%eax),%eax
80105354:	89 02                	mov    %eax,(%edx)
    ebp = (uint*)ebp[0]; // saved %ebp
80105356:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105359:	8b 00                	mov    (%eax),%eax
8010535b:	89 45 fc             	mov    %eax,-0x4(%ebp)
  for(i = 0; i < 10; i++){
8010535e:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
80105362:	83 7d f8 09          	cmpl   $0x9,-0x8(%ebp)
80105366:	7e c2                	jle    8010532a <getcallerpcs+0x1c>
  }
  for(; i < 10; i++)
80105368:	eb 19                	jmp    80105383 <getcallerpcs+0x75>
    pcs[i] = 0;
8010536a:	8b 45 f8             	mov    -0x8(%ebp),%eax
8010536d:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80105374:	8b 45 0c             	mov    0xc(%ebp),%eax
80105377:	01 d0                	add    %edx,%eax
80105379:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  for(; i < 10; i++)
8010537f:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
80105383:	83 7d f8 09          	cmpl   $0x9,-0x8(%ebp)
80105387:	7e e1                	jle    8010536a <getcallerpcs+0x5c>
}
80105389:	90                   	nop
8010538a:	90                   	nop
8010538b:	c9                   	leave  
8010538c:	c3                   	ret    

8010538d <holding>:

// Check whether this cpu is holding the lock.
int
holding(struct spinlock *lock)
{
8010538d:	f3 0f 1e fb          	endbr32 
80105391:	55                   	push   %ebp
80105392:	89 e5                	mov    %esp,%ebp
  return lock->locked && lock->cpu == cpu;
80105394:	8b 45 08             	mov    0x8(%ebp),%eax
80105397:	8b 00                	mov    (%eax),%eax
80105399:	85 c0                	test   %eax,%eax
8010539b:	74 17                	je     801053b4 <holding+0x27>
8010539d:	8b 45 08             	mov    0x8(%ebp),%eax
801053a0:	8b 50 08             	mov    0x8(%eax),%edx
801053a3:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
801053a9:	39 c2                	cmp    %eax,%edx
801053ab:	75 07                	jne    801053b4 <holding+0x27>
801053ad:	b8 01 00 00 00       	mov    $0x1,%eax
801053b2:	eb 05                	jmp    801053b9 <holding+0x2c>
801053b4:	b8 00 00 00 00       	mov    $0x0,%eax
}
801053b9:	5d                   	pop    %ebp
801053ba:	c3                   	ret    

801053bb <pushcli>:
// it takes two popcli to undo two pushcli.  Also, if interrupts
// are off, then pushcli, popcli leaves them off.

void
pushcli(void)
{
801053bb:	f3 0f 1e fb          	endbr32 
801053bf:	55                   	push   %ebp
801053c0:	89 e5                	mov    %esp,%ebp
801053c2:	83 ec 10             	sub    $0x10,%esp
  int eflags;
  
  eflags = readeflags();
801053c5:	e8 25 fe ff ff       	call   801051ef <readeflags>
801053ca:	89 45 fc             	mov    %eax,-0x4(%ebp)
  cli();
801053cd:	e8 2d fe ff ff       	call   801051ff <cli>
  if(cpu->ncli++ == 0)
801053d2:	65 8b 15 00 00 00 00 	mov    %gs:0x0,%edx
801053d9:	8b 82 ac 00 00 00    	mov    0xac(%edx),%eax
801053df:	8d 48 01             	lea    0x1(%eax),%ecx
801053e2:	89 8a ac 00 00 00    	mov    %ecx,0xac(%edx)
801053e8:	85 c0                	test   %eax,%eax
801053ea:	75 15                	jne    80105401 <pushcli+0x46>
    cpu->intena = eflags & FL_IF;
801053ec:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
801053f2:	8b 55 fc             	mov    -0x4(%ebp),%edx
801053f5:	81 e2 00 02 00 00    	and    $0x200,%edx
801053fb:	89 90 b0 00 00 00    	mov    %edx,0xb0(%eax)
}
80105401:	90                   	nop
80105402:	c9                   	leave  
80105403:	c3                   	ret    

80105404 <popcli>:

void
popcli(void)
{
80105404:	f3 0f 1e fb          	endbr32 
80105408:	55                   	push   %ebp
80105409:	89 e5                	mov    %esp,%ebp
8010540b:	83 ec 08             	sub    $0x8,%esp
  if(readeflags()&FL_IF)
8010540e:	e8 dc fd ff ff       	call   801051ef <readeflags>
80105413:	25 00 02 00 00       	and    $0x200,%eax
80105418:	85 c0                	test   %eax,%eax
8010541a:	74 0d                	je     80105429 <popcli+0x25>
    panic("popcli - interruptible");
8010541c:	83 ec 0c             	sub    $0xc,%esp
8010541f:	68 d1 8c 10 80       	push   $0x80108cd1
80105424:	e8 6e b1 ff ff       	call   80100597 <panic>
  if(--cpu->ncli < 0)
80105429:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
8010542f:	8b 90 ac 00 00 00    	mov    0xac(%eax),%edx
80105435:	83 ea 01             	sub    $0x1,%edx
80105438:	89 90 ac 00 00 00    	mov    %edx,0xac(%eax)
8010543e:	8b 80 ac 00 00 00    	mov    0xac(%eax),%eax
80105444:	85 c0                	test   %eax,%eax
80105446:	79 0d                	jns    80105455 <popcli+0x51>
    panic("popcli");
80105448:	83 ec 0c             	sub    $0xc,%esp
8010544b:	68 e8 8c 10 80       	push   $0x80108ce8
80105450:	e8 42 b1 ff ff       	call   80100597 <panic>
  if(cpu->ncli == 0 && cpu->intena)
80105455:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
8010545b:	8b 80 ac 00 00 00    	mov    0xac(%eax),%eax
80105461:	85 c0                	test   %eax,%eax
80105463:	75 15                	jne    8010547a <popcli+0x76>
80105465:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
8010546b:	8b 80 b0 00 00 00    	mov    0xb0(%eax),%eax
80105471:	85 c0                	test   %eax,%eax
80105473:	74 05                	je     8010547a <popcli+0x76>
    sti();
80105475:	e8 8c fd ff ff       	call   80105206 <sti>
}
8010547a:	90                   	nop
8010547b:	c9                   	leave  
8010547c:	c3                   	ret    

8010547d <stosb>:
{
8010547d:	55                   	push   %ebp
8010547e:	89 e5                	mov    %esp,%ebp
80105480:	57                   	push   %edi
80105481:	53                   	push   %ebx
  asm volatile("cld; rep stosb" :
80105482:	8b 4d 08             	mov    0x8(%ebp),%ecx
80105485:	8b 55 10             	mov    0x10(%ebp),%edx
80105488:	8b 45 0c             	mov    0xc(%ebp),%eax
8010548b:	89 cb                	mov    %ecx,%ebx
8010548d:	89 df                	mov    %ebx,%edi
8010548f:	89 d1                	mov    %edx,%ecx
80105491:	fc                   	cld    
80105492:	f3 aa                	rep stos %al,%es:(%edi)
80105494:	89 ca                	mov    %ecx,%edx
80105496:	89 fb                	mov    %edi,%ebx
80105498:	89 5d 08             	mov    %ebx,0x8(%ebp)
8010549b:	89 55 10             	mov    %edx,0x10(%ebp)
}
8010549e:	90                   	nop
8010549f:	5b                   	pop    %ebx
801054a0:	5f                   	pop    %edi
801054a1:	5d                   	pop    %ebp
801054a2:	c3                   	ret    

801054a3 <stosl>:
{
801054a3:	55                   	push   %ebp
801054a4:	89 e5                	mov    %esp,%ebp
801054a6:	57                   	push   %edi
801054a7:	53                   	push   %ebx
  asm volatile("cld; rep stosl" :
801054a8:	8b 4d 08             	mov    0x8(%ebp),%ecx
801054ab:	8b 55 10             	mov    0x10(%ebp),%edx
801054ae:	8b 45 0c             	mov    0xc(%ebp),%eax
801054b1:	89 cb                	mov    %ecx,%ebx
801054b3:	89 df                	mov    %ebx,%edi
801054b5:	89 d1                	mov    %edx,%ecx
801054b7:	fc                   	cld    
801054b8:	f3 ab                	rep stos %eax,%es:(%edi)
801054ba:	89 ca                	mov    %ecx,%edx
801054bc:	89 fb                	mov    %edi,%ebx
801054be:	89 5d 08             	mov    %ebx,0x8(%ebp)
801054c1:	89 55 10             	mov    %edx,0x10(%ebp)
}
801054c4:	90                   	nop
801054c5:	5b                   	pop    %ebx
801054c6:	5f                   	pop    %edi
801054c7:	5d                   	pop    %ebp
801054c8:	c3                   	ret    

801054c9 <memset>:
#include "types.h"
#include "x86.h"

void*
memset(void *dst, int c, uint n)
{
801054c9:	f3 0f 1e fb          	endbr32 
801054cd:	55                   	push   %ebp
801054ce:	89 e5                	mov    %esp,%ebp
  if ((int)dst%4 == 0 && n%4 == 0){
801054d0:	8b 45 08             	mov    0x8(%ebp),%eax
801054d3:	83 e0 03             	and    $0x3,%eax
801054d6:	85 c0                	test   %eax,%eax
801054d8:	75 43                	jne    8010551d <memset+0x54>
801054da:	8b 45 10             	mov    0x10(%ebp),%eax
801054dd:	83 e0 03             	and    $0x3,%eax
801054e0:	85 c0                	test   %eax,%eax
801054e2:	75 39                	jne    8010551d <memset+0x54>
    c &= 0xFF;
801054e4:	81 65 0c ff 00 00 00 	andl   $0xff,0xc(%ebp)
    stosl(dst, (c<<24)|(c<<16)|(c<<8)|c, n/4);
801054eb:	8b 45 10             	mov    0x10(%ebp),%eax
801054ee:	c1 e8 02             	shr    $0x2,%eax
801054f1:	89 c1                	mov    %eax,%ecx
801054f3:	8b 45 0c             	mov    0xc(%ebp),%eax
801054f6:	c1 e0 18             	shl    $0x18,%eax
801054f9:	89 c2                	mov    %eax,%edx
801054fb:	8b 45 0c             	mov    0xc(%ebp),%eax
801054fe:	c1 e0 10             	shl    $0x10,%eax
80105501:	09 c2                	or     %eax,%edx
80105503:	8b 45 0c             	mov    0xc(%ebp),%eax
80105506:	c1 e0 08             	shl    $0x8,%eax
80105509:	09 d0                	or     %edx,%eax
8010550b:	0b 45 0c             	or     0xc(%ebp),%eax
8010550e:	51                   	push   %ecx
8010550f:	50                   	push   %eax
80105510:	ff 75 08             	pushl  0x8(%ebp)
80105513:	e8 8b ff ff ff       	call   801054a3 <stosl>
80105518:	83 c4 0c             	add    $0xc,%esp
8010551b:	eb 12                	jmp    8010552f <memset+0x66>
  } else
    stosb(dst, c, n);
8010551d:	8b 45 10             	mov    0x10(%ebp),%eax
80105520:	50                   	push   %eax
80105521:	ff 75 0c             	pushl  0xc(%ebp)
80105524:	ff 75 08             	pushl  0x8(%ebp)
80105527:	e8 51 ff ff ff       	call   8010547d <stosb>
8010552c:	83 c4 0c             	add    $0xc,%esp
  return dst;
8010552f:	8b 45 08             	mov    0x8(%ebp),%eax
}
80105532:	c9                   	leave  
80105533:	c3                   	ret    

80105534 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
80105534:	f3 0f 1e fb          	endbr32 
80105538:	55                   	push   %ebp
80105539:	89 e5                	mov    %esp,%ebp
8010553b:	83 ec 10             	sub    $0x10,%esp
  const uchar *s1, *s2;
  
  s1 = v1;
8010553e:	8b 45 08             	mov    0x8(%ebp),%eax
80105541:	89 45 fc             	mov    %eax,-0x4(%ebp)
  s2 = v2;
80105544:	8b 45 0c             	mov    0xc(%ebp),%eax
80105547:	89 45 f8             	mov    %eax,-0x8(%ebp)
  while(n-- > 0){
8010554a:	eb 30                	jmp    8010557c <memcmp+0x48>
    if(*s1 != *s2)
8010554c:	8b 45 fc             	mov    -0x4(%ebp),%eax
8010554f:	0f b6 10             	movzbl (%eax),%edx
80105552:	8b 45 f8             	mov    -0x8(%ebp),%eax
80105555:	0f b6 00             	movzbl (%eax),%eax
80105558:	38 c2                	cmp    %al,%dl
8010555a:	74 18                	je     80105574 <memcmp+0x40>
      return *s1 - *s2;
8010555c:	8b 45 fc             	mov    -0x4(%ebp),%eax
8010555f:	0f b6 00             	movzbl (%eax),%eax
80105562:	0f b6 d0             	movzbl %al,%edx
80105565:	8b 45 f8             	mov    -0x8(%ebp),%eax
80105568:	0f b6 00             	movzbl (%eax),%eax
8010556b:	0f b6 c0             	movzbl %al,%eax
8010556e:	29 c2                	sub    %eax,%edx
80105570:	89 d0                	mov    %edx,%eax
80105572:	eb 1a                	jmp    8010558e <memcmp+0x5a>
    s1++, s2++;
80105574:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
80105578:	83 45 f8 01          	addl   $0x1,-0x8(%ebp)
  while(n-- > 0){
8010557c:	8b 45 10             	mov    0x10(%ebp),%eax
8010557f:	8d 50 ff             	lea    -0x1(%eax),%edx
80105582:	89 55 10             	mov    %edx,0x10(%ebp)
80105585:	85 c0                	test   %eax,%eax
80105587:	75 c3                	jne    8010554c <memcmp+0x18>
  }

  return 0;
80105589:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010558e:	c9                   	leave  
8010558f:	c3                   	ret    

80105590 <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
80105590:	f3 0f 1e fb          	endbr32 
80105594:	55                   	push   %ebp
80105595:	89 e5                	mov    %esp,%ebp
80105597:	83 ec 10             	sub    $0x10,%esp
  const char *s;
  char *d;

  s = src;
8010559a:	8b 45 0c             	mov    0xc(%ebp),%eax
8010559d:	89 45 fc             	mov    %eax,-0x4(%ebp)
  d = dst;
801055a0:	8b 45 08             	mov    0x8(%ebp),%eax
801055a3:	89 45 f8             	mov    %eax,-0x8(%ebp)
  if(s < d && s + n > d){
801055a6:	8b 45 fc             	mov    -0x4(%ebp),%eax
801055a9:	3b 45 f8             	cmp    -0x8(%ebp),%eax
801055ac:	73 54                	jae    80105602 <memmove+0x72>
801055ae:	8b 55 fc             	mov    -0x4(%ebp),%edx
801055b1:	8b 45 10             	mov    0x10(%ebp),%eax
801055b4:	01 d0                	add    %edx,%eax
801055b6:	39 45 f8             	cmp    %eax,-0x8(%ebp)
801055b9:	73 47                	jae    80105602 <memmove+0x72>
    s += n;
801055bb:	8b 45 10             	mov    0x10(%ebp),%eax
801055be:	01 45 fc             	add    %eax,-0x4(%ebp)
    d += n;
801055c1:	8b 45 10             	mov    0x10(%ebp),%eax
801055c4:	01 45 f8             	add    %eax,-0x8(%ebp)
    while(n-- > 0)
801055c7:	eb 13                	jmp    801055dc <memmove+0x4c>
      *--d = *--s;
801055c9:	83 6d fc 01          	subl   $0x1,-0x4(%ebp)
801055cd:	83 6d f8 01          	subl   $0x1,-0x8(%ebp)
801055d1:	8b 45 fc             	mov    -0x4(%ebp),%eax
801055d4:	0f b6 10             	movzbl (%eax),%edx
801055d7:	8b 45 f8             	mov    -0x8(%ebp),%eax
801055da:	88 10                	mov    %dl,(%eax)
    while(n-- > 0)
801055dc:	8b 45 10             	mov    0x10(%ebp),%eax
801055df:	8d 50 ff             	lea    -0x1(%eax),%edx
801055e2:	89 55 10             	mov    %edx,0x10(%ebp)
801055e5:	85 c0                	test   %eax,%eax
801055e7:	75 e0                	jne    801055c9 <memmove+0x39>
  if(s < d && s + n > d){
801055e9:	eb 24                	jmp    8010560f <memmove+0x7f>
  } else
    while(n-- > 0)
      *d++ = *s++;
801055eb:	8b 55 fc             	mov    -0x4(%ebp),%edx
801055ee:	8d 42 01             	lea    0x1(%edx),%eax
801055f1:	89 45 fc             	mov    %eax,-0x4(%ebp)
801055f4:	8b 45 f8             	mov    -0x8(%ebp),%eax
801055f7:	8d 48 01             	lea    0x1(%eax),%ecx
801055fa:	89 4d f8             	mov    %ecx,-0x8(%ebp)
801055fd:	0f b6 12             	movzbl (%edx),%edx
80105600:	88 10                	mov    %dl,(%eax)
    while(n-- > 0)
80105602:	8b 45 10             	mov    0x10(%ebp),%eax
80105605:	8d 50 ff             	lea    -0x1(%eax),%edx
80105608:	89 55 10             	mov    %edx,0x10(%ebp)
8010560b:	85 c0                	test   %eax,%eax
8010560d:	75 dc                	jne    801055eb <memmove+0x5b>

  return dst;
8010560f:	8b 45 08             	mov    0x8(%ebp),%eax
}
80105612:	c9                   	leave  
80105613:	c3                   	ret    

80105614 <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
80105614:	f3 0f 1e fb          	endbr32 
80105618:	55                   	push   %ebp
80105619:	89 e5                	mov    %esp,%ebp
  return memmove(dst, src, n);
8010561b:	ff 75 10             	pushl  0x10(%ebp)
8010561e:	ff 75 0c             	pushl  0xc(%ebp)
80105621:	ff 75 08             	pushl  0x8(%ebp)
80105624:	e8 67 ff ff ff       	call   80105590 <memmove>
80105629:	83 c4 0c             	add    $0xc,%esp
}
8010562c:	c9                   	leave  
8010562d:	c3                   	ret    

8010562e <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
8010562e:	f3 0f 1e fb          	endbr32 
80105632:	55                   	push   %ebp
80105633:	89 e5                	mov    %esp,%ebp
  while(n > 0 && *p && *p == *q)
80105635:	eb 0c                	jmp    80105643 <strncmp+0x15>
    n--, p++, q++;
80105637:	83 6d 10 01          	subl   $0x1,0x10(%ebp)
8010563b:	83 45 08 01          	addl   $0x1,0x8(%ebp)
8010563f:	83 45 0c 01          	addl   $0x1,0xc(%ebp)
  while(n > 0 && *p && *p == *q)
80105643:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80105647:	74 1a                	je     80105663 <strncmp+0x35>
80105649:	8b 45 08             	mov    0x8(%ebp),%eax
8010564c:	0f b6 00             	movzbl (%eax),%eax
8010564f:	84 c0                	test   %al,%al
80105651:	74 10                	je     80105663 <strncmp+0x35>
80105653:	8b 45 08             	mov    0x8(%ebp),%eax
80105656:	0f b6 10             	movzbl (%eax),%edx
80105659:	8b 45 0c             	mov    0xc(%ebp),%eax
8010565c:	0f b6 00             	movzbl (%eax),%eax
8010565f:	38 c2                	cmp    %al,%dl
80105661:	74 d4                	je     80105637 <strncmp+0x9>
  if(n == 0)
80105663:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80105667:	75 07                	jne    80105670 <strncmp+0x42>
    return 0;
80105669:	b8 00 00 00 00       	mov    $0x0,%eax
8010566e:	eb 16                	jmp    80105686 <strncmp+0x58>
  return (uchar)*p - (uchar)*q;
80105670:	8b 45 08             	mov    0x8(%ebp),%eax
80105673:	0f b6 00             	movzbl (%eax),%eax
80105676:	0f b6 d0             	movzbl %al,%edx
80105679:	8b 45 0c             	mov    0xc(%ebp),%eax
8010567c:	0f b6 00             	movzbl (%eax),%eax
8010567f:	0f b6 c0             	movzbl %al,%eax
80105682:	29 c2                	sub    %eax,%edx
80105684:	89 d0                	mov    %edx,%eax
}
80105686:	5d                   	pop    %ebp
80105687:	c3                   	ret    

80105688 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
80105688:	f3 0f 1e fb          	endbr32 
8010568c:	55                   	push   %ebp
8010568d:	89 e5                	mov    %esp,%ebp
8010568f:	83 ec 10             	sub    $0x10,%esp
  char *os;
  
  os = s;
80105692:	8b 45 08             	mov    0x8(%ebp),%eax
80105695:	89 45 fc             	mov    %eax,-0x4(%ebp)
  while(n-- > 0 && (*s++ = *t++) != 0)
80105698:	90                   	nop
80105699:	8b 45 10             	mov    0x10(%ebp),%eax
8010569c:	8d 50 ff             	lea    -0x1(%eax),%edx
8010569f:	89 55 10             	mov    %edx,0x10(%ebp)
801056a2:	85 c0                	test   %eax,%eax
801056a4:	7e 2c                	jle    801056d2 <strncpy+0x4a>
801056a6:	8b 55 0c             	mov    0xc(%ebp),%edx
801056a9:	8d 42 01             	lea    0x1(%edx),%eax
801056ac:	89 45 0c             	mov    %eax,0xc(%ebp)
801056af:	8b 45 08             	mov    0x8(%ebp),%eax
801056b2:	8d 48 01             	lea    0x1(%eax),%ecx
801056b5:	89 4d 08             	mov    %ecx,0x8(%ebp)
801056b8:	0f b6 12             	movzbl (%edx),%edx
801056bb:	88 10                	mov    %dl,(%eax)
801056bd:	0f b6 00             	movzbl (%eax),%eax
801056c0:	84 c0                	test   %al,%al
801056c2:	75 d5                	jne    80105699 <strncpy+0x11>
    ;
  while(n-- > 0)
801056c4:	eb 0c                	jmp    801056d2 <strncpy+0x4a>
    *s++ = 0;
801056c6:	8b 45 08             	mov    0x8(%ebp),%eax
801056c9:	8d 50 01             	lea    0x1(%eax),%edx
801056cc:	89 55 08             	mov    %edx,0x8(%ebp)
801056cf:	c6 00 00             	movb   $0x0,(%eax)
  while(n-- > 0)
801056d2:	8b 45 10             	mov    0x10(%ebp),%eax
801056d5:	8d 50 ff             	lea    -0x1(%eax),%edx
801056d8:	89 55 10             	mov    %edx,0x10(%ebp)
801056db:	85 c0                	test   %eax,%eax
801056dd:	7f e7                	jg     801056c6 <strncpy+0x3e>
  return os;
801056df:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
801056e2:	c9                   	leave  
801056e3:	c3                   	ret    

801056e4 <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
801056e4:	f3 0f 1e fb          	endbr32 
801056e8:	55                   	push   %ebp
801056e9:	89 e5                	mov    %esp,%ebp
801056eb:	83 ec 10             	sub    $0x10,%esp
  char *os;
  
  os = s;
801056ee:	8b 45 08             	mov    0x8(%ebp),%eax
801056f1:	89 45 fc             	mov    %eax,-0x4(%ebp)
  if(n <= 0)
801056f4:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
801056f8:	7f 05                	jg     801056ff <safestrcpy+0x1b>
    return os;
801056fa:	8b 45 fc             	mov    -0x4(%ebp),%eax
801056fd:	eb 31                	jmp    80105730 <safestrcpy+0x4c>
  while(--n > 0 && (*s++ = *t++) != 0)
801056ff:	83 6d 10 01          	subl   $0x1,0x10(%ebp)
80105703:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80105707:	7e 1e                	jle    80105727 <safestrcpy+0x43>
80105709:	8b 55 0c             	mov    0xc(%ebp),%edx
8010570c:	8d 42 01             	lea    0x1(%edx),%eax
8010570f:	89 45 0c             	mov    %eax,0xc(%ebp)
80105712:	8b 45 08             	mov    0x8(%ebp),%eax
80105715:	8d 48 01             	lea    0x1(%eax),%ecx
80105718:	89 4d 08             	mov    %ecx,0x8(%ebp)
8010571b:	0f b6 12             	movzbl (%edx),%edx
8010571e:	88 10                	mov    %dl,(%eax)
80105720:	0f b6 00             	movzbl (%eax),%eax
80105723:	84 c0                	test   %al,%al
80105725:	75 d8                	jne    801056ff <safestrcpy+0x1b>
    ;
  *s = 0;
80105727:	8b 45 08             	mov    0x8(%ebp),%eax
8010572a:	c6 00 00             	movb   $0x0,(%eax)
  return os;
8010572d:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
80105730:	c9                   	leave  
80105731:	c3                   	ret    

80105732 <strlen>:

int
strlen(const char *s)
{
80105732:	f3 0f 1e fb          	endbr32 
80105736:	55                   	push   %ebp
80105737:	89 e5                	mov    %esp,%ebp
80105739:	83 ec 10             	sub    $0x10,%esp
  int n;

  for(n = 0; s[n]; n++)
8010573c:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
80105743:	eb 04                	jmp    80105749 <strlen+0x17>
80105745:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
80105749:	8b 55 fc             	mov    -0x4(%ebp),%edx
8010574c:	8b 45 08             	mov    0x8(%ebp),%eax
8010574f:	01 d0                	add    %edx,%eax
80105751:	0f b6 00             	movzbl (%eax),%eax
80105754:	84 c0                	test   %al,%al
80105756:	75 ed                	jne    80105745 <strlen+0x13>
    ;
  return n;
80105758:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
8010575b:	c9                   	leave  
8010575c:	c3                   	ret    

8010575d <swtch>:
# Save current register context in old
# and then load register context from new.

.globl swtch
swtch:
  movl 4(%esp), %eax
8010575d:	8b 44 24 04          	mov    0x4(%esp),%eax
  movl 8(%esp), %edx
80105761:	8b 54 24 08          	mov    0x8(%esp),%edx

  # Save old callee-save registers
  pushl %ebp
80105765:	55                   	push   %ebp
  pushl %ebx
80105766:	53                   	push   %ebx
  pushl %esi
80105767:	56                   	push   %esi
  pushl %edi
80105768:	57                   	push   %edi

  # Switch stacks
  movl %esp, (%eax)
80105769:	89 20                	mov    %esp,(%eax)
  movl %edx, %esp
8010576b:	89 d4                	mov    %edx,%esp

  # Load new callee-save registers
  popl %edi
8010576d:	5f                   	pop    %edi
  popl %esi
8010576e:	5e                   	pop    %esi
  popl %ebx
8010576f:	5b                   	pop    %ebx
  popl %ebp
80105770:	5d                   	pop    %ebp
  ret
80105771:	c3                   	ret    

80105772 <fetchint>:
// to a saved program counter, and then the first argument.

// Fetch the int at addr from the current process.
int
fetchint(uint addr, int *ip)
{
80105772:	f3 0f 1e fb          	endbr32 
80105776:	55                   	push   %ebp
80105777:	89 e5                	mov    %esp,%ebp
  if(addr >= proc->sz || addr+4 > proc->sz)
80105779:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
8010577f:	8b 00                	mov    (%eax),%eax
80105781:	39 45 08             	cmp    %eax,0x8(%ebp)
80105784:	73 12                	jae    80105798 <fetchint+0x26>
80105786:	8b 45 08             	mov    0x8(%ebp),%eax
80105789:	8d 50 04             	lea    0x4(%eax),%edx
8010578c:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80105792:	8b 00                	mov    (%eax),%eax
80105794:	39 c2                	cmp    %eax,%edx
80105796:	76 07                	jbe    8010579f <fetchint+0x2d>
    return -1;
80105798:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010579d:	eb 0f                	jmp    801057ae <fetchint+0x3c>
  *ip = *(int*)(addr);
8010579f:	8b 45 08             	mov    0x8(%ebp),%eax
801057a2:	8b 10                	mov    (%eax),%edx
801057a4:	8b 45 0c             	mov    0xc(%ebp),%eax
801057a7:	89 10                	mov    %edx,(%eax)
  return 0;
801057a9:	b8 00 00 00 00       	mov    $0x0,%eax
}
801057ae:	5d                   	pop    %ebp
801057af:	c3                   	ret    

801057b0 <fetchstr>:
// Fetch the nul-terminated string at addr from the current process.
// Doesn't actually copy the string - just sets *pp to point at it.
// Returns length of string, not including nul.
int
fetchstr(uint addr, char **pp)
{
801057b0:	f3 0f 1e fb          	endbr32 
801057b4:	55                   	push   %ebp
801057b5:	89 e5                	mov    %esp,%ebp
801057b7:	83 ec 10             	sub    $0x10,%esp
  char *s, *ep;

  if(addr >= proc->sz)
801057ba:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801057c0:	8b 00                	mov    (%eax),%eax
801057c2:	39 45 08             	cmp    %eax,0x8(%ebp)
801057c5:	72 07                	jb     801057ce <fetchstr+0x1e>
    return -1;
801057c7:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801057cc:	eb 46                	jmp    80105814 <fetchstr+0x64>
  *pp = (char*)addr;
801057ce:	8b 55 08             	mov    0x8(%ebp),%edx
801057d1:	8b 45 0c             	mov    0xc(%ebp),%eax
801057d4:	89 10                	mov    %edx,(%eax)
  ep = (char*)proc->sz;
801057d6:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801057dc:	8b 00                	mov    (%eax),%eax
801057de:	89 45 f8             	mov    %eax,-0x8(%ebp)
  for(s = *pp; s < ep; s++)
801057e1:	8b 45 0c             	mov    0xc(%ebp),%eax
801057e4:	8b 00                	mov    (%eax),%eax
801057e6:	89 45 fc             	mov    %eax,-0x4(%ebp)
801057e9:	eb 1c                	jmp    80105807 <fetchstr+0x57>
    if(*s == 0)
801057eb:	8b 45 fc             	mov    -0x4(%ebp),%eax
801057ee:	0f b6 00             	movzbl (%eax),%eax
801057f1:	84 c0                	test   %al,%al
801057f3:	75 0e                	jne    80105803 <fetchstr+0x53>
      return s - *pp;
801057f5:	8b 45 0c             	mov    0xc(%ebp),%eax
801057f8:	8b 00                	mov    (%eax),%eax
801057fa:	8b 55 fc             	mov    -0x4(%ebp),%edx
801057fd:	29 c2                	sub    %eax,%edx
801057ff:	89 d0                	mov    %edx,%eax
80105801:	eb 11                	jmp    80105814 <fetchstr+0x64>
  for(s = *pp; s < ep; s++)
80105803:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
80105807:	8b 45 fc             	mov    -0x4(%ebp),%eax
8010580a:	3b 45 f8             	cmp    -0x8(%ebp),%eax
8010580d:	72 dc                	jb     801057eb <fetchstr+0x3b>
  return -1;
8010580f:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80105814:	c9                   	leave  
80105815:	c3                   	ret    

80105816 <argint>:

// Fetch the nth 32-bit system call argument.
int
argint(int n, int *ip)
{
80105816:	f3 0f 1e fb          	endbr32 
8010581a:	55                   	push   %ebp
8010581b:	89 e5                	mov    %esp,%ebp
  return fetchint(proc->tf->esp + 4 + 4*n, ip);
8010581d:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80105823:	8b 40 18             	mov    0x18(%eax),%eax
80105826:	8b 40 44             	mov    0x44(%eax),%eax
80105829:	8b 55 08             	mov    0x8(%ebp),%edx
8010582c:	c1 e2 02             	shl    $0x2,%edx
8010582f:	01 d0                	add    %edx,%eax
80105831:	83 c0 04             	add    $0x4,%eax
80105834:	ff 75 0c             	pushl  0xc(%ebp)
80105837:	50                   	push   %eax
80105838:	e8 35 ff ff ff       	call   80105772 <fetchint>
8010583d:	83 c4 08             	add    $0x8,%esp
}
80105840:	c9                   	leave  
80105841:	c3                   	ret    

80105842 <argptr>:
// Fetch the nth word-sized system call argument as a pointer
// to a block of memory of size n bytes.  Check that the pointer
// lies within the process address space.
int
argptr(int n, char **pp, int size)
{
80105842:	f3 0f 1e fb          	endbr32 
80105846:	55                   	push   %ebp
80105847:	89 e5                	mov    %esp,%ebp
80105849:	83 ec 10             	sub    $0x10,%esp
  int i;
  
  if(argint(n, &i) < 0)
8010584c:	8d 45 fc             	lea    -0x4(%ebp),%eax
8010584f:	50                   	push   %eax
80105850:	ff 75 08             	pushl  0x8(%ebp)
80105853:	e8 be ff ff ff       	call   80105816 <argint>
80105858:	83 c4 08             	add    $0x8,%esp
8010585b:	85 c0                	test   %eax,%eax
8010585d:	79 07                	jns    80105866 <argptr+0x24>
    return -1;
8010585f:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105864:	eb 3b                	jmp    801058a1 <argptr+0x5f>
  if((uint)i >= proc->sz || (uint)i+size > proc->sz)
80105866:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
8010586c:	8b 00                	mov    (%eax),%eax
8010586e:	8b 55 fc             	mov    -0x4(%ebp),%edx
80105871:	39 d0                	cmp    %edx,%eax
80105873:	76 16                	jbe    8010588b <argptr+0x49>
80105875:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105878:	89 c2                	mov    %eax,%edx
8010587a:	8b 45 10             	mov    0x10(%ebp),%eax
8010587d:	01 c2                	add    %eax,%edx
8010587f:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80105885:	8b 00                	mov    (%eax),%eax
80105887:	39 c2                	cmp    %eax,%edx
80105889:	76 07                	jbe    80105892 <argptr+0x50>
    return -1;
8010588b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105890:	eb 0f                	jmp    801058a1 <argptr+0x5f>
  *pp = (char*)i;
80105892:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105895:	89 c2                	mov    %eax,%edx
80105897:	8b 45 0c             	mov    0xc(%ebp),%eax
8010589a:	89 10                	mov    %edx,(%eax)
  return 0;
8010589c:	b8 00 00 00 00       	mov    $0x0,%eax
}
801058a1:	c9                   	leave  
801058a2:	c3                   	ret    

801058a3 <argstr>:
// Check that the pointer is valid and the string is nul-terminated.
// (There is no shared writable memory, so the string can't change
// between this check and being used by the kernel.)
int
argstr(int n, char **pp)
{
801058a3:	f3 0f 1e fb          	endbr32 
801058a7:	55                   	push   %ebp
801058a8:	89 e5                	mov    %esp,%ebp
801058aa:	83 ec 10             	sub    $0x10,%esp
  int addr;
  if(argint(n, &addr) < 0)
801058ad:	8d 45 fc             	lea    -0x4(%ebp),%eax
801058b0:	50                   	push   %eax
801058b1:	ff 75 08             	pushl  0x8(%ebp)
801058b4:	e8 5d ff ff ff       	call   80105816 <argint>
801058b9:	83 c4 08             	add    $0x8,%esp
801058bc:	85 c0                	test   %eax,%eax
801058be:	79 07                	jns    801058c7 <argstr+0x24>
    return -1;
801058c0:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801058c5:	eb 0f                	jmp    801058d6 <argstr+0x33>
  return fetchstr(addr, pp);
801058c7:	8b 45 fc             	mov    -0x4(%ebp),%eax
801058ca:	ff 75 0c             	pushl  0xc(%ebp)
801058cd:	50                   	push   %eax
801058ce:	e8 dd fe ff ff       	call   801057b0 <fetchstr>
801058d3:	83 c4 08             	add    $0x8,%esp
}
801058d6:	c9                   	leave  
801058d7:	c3                   	ret    

801058d8 <syscall>:
[SYS_close]   sys_close,
};

void
syscall(void)
{
801058d8:	f3 0f 1e fb          	endbr32 
801058dc:	55                   	push   %ebp
801058dd:	89 e5                	mov    %esp,%ebp
801058df:	83 ec 18             	sub    $0x18,%esp
  int num;

  num = proc->tf->eax;
801058e2:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801058e8:	8b 40 18             	mov    0x18(%eax),%eax
801058eb:	8b 40 1c             	mov    0x1c(%eax),%eax
801058ee:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
801058f1:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801058f5:	7e 32                	jle    80105929 <syscall+0x51>
801058f7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801058fa:	83 f8 15             	cmp    $0x15,%eax
801058fd:	77 2a                	ja     80105929 <syscall+0x51>
801058ff:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105902:	8b 04 85 40 b0 10 80 	mov    -0x7fef4fc0(,%eax,4),%eax
80105909:	85 c0                	test   %eax,%eax
8010590b:	74 1c                	je     80105929 <syscall+0x51>
    proc->tf->eax = syscalls[num]();
8010590d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105910:	8b 04 85 40 b0 10 80 	mov    -0x7fef4fc0(,%eax,4),%eax
80105917:	ff d0                	call   *%eax
80105919:	89 c2                	mov    %eax,%edx
8010591b:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80105921:	8b 40 18             	mov    0x18(%eax),%eax
80105924:	89 50 1c             	mov    %edx,0x1c(%eax)
80105927:	eb 35                	jmp    8010595e <syscall+0x86>
  } else {
    cprintf("%d %s: unknown sys call %d\n",
            proc->pid, proc->name, num);
80105929:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
8010592f:	8d 50 6c             	lea    0x6c(%eax),%edx
80105932:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
    cprintf("%d %s: unknown sys call %d\n",
80105938:	8b 40 10             	mov    0x10(%eax),%eax
8010593b:	ff 75 f4             	pushl  -0xc(%ebp)
8010593e:	52                   	push   %edx
8010593f:	50                   	push   %eax
80105940:	68 ef 8c 10 80       	push   $0x80108cef
80105945:	e8 94 aa ff ff       	call   801003de <cprintf>
8010594a:	83 c4 10             	add    $0x10,%esp
    proc->tf->eax = -1;
8010594d:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80105953:	8b 40 18             	mov    0x18(%eax),%eax
80105956:	c7 40 1c ff ff ff ff 	movl   $0xffffffff,0x1c(%eax)
  }
}
8010595d:	90                   	nop
8010595e:	90                   	nop
8010595f:	c9                   	leave  
80105960:	c3                   	ret    

80105961 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
80105961:	f3 0f 1e fb          	endbr32 
80105965:	55                   	push   %ebp
80105966:	89 e5                	mov    %esp,%ebp
80105968:	83 ec 18             	sub    $0x18,%esp
  int fd;
  struct file *f;

  if(argint(n, &fd) < 0)
8010596b:	83 ec 08             	sub    $0x8,%esp
8010596e:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105971:	50                   	push   %eax
80105972:	ff 75 08             	pushl  0x8(%ebp)
80105975:	e8 9c fe ff ff       	call   80105816 <argint>
8010597a:	83 c4 10             	add    $0x10,%esp
8010597d:	85 c0                	test   %eax,%eax
8010597f:	79 07                	jns    80105988 <argfd+0x27>
    return -1;
80105981:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105986:	eb 50                	jmp    801059d8 <argfd+0x77>
  if(fd < 0 || fd >= NOFILE || (f=proc->ofile[fd]) == 0)
80105988:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010598b:	85 c0                	test   %eax,%eax
8010598d:	78 21                	js     801059b0 <argfd+0x4f>
8010598f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105992:	83 f8 0f             	cmp    $0xf,%eax
80105995:	7f 19                	jg     801059b0 <argfd+0x4f>
80105997:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
8010599d:	8b 55 f0             	mov    -0x10(%ebp),%edx
801059a0:	83 c2 08             	add    $0x8,%edx
801059a3:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
801059a7:	89 45 f4             	mov    %eax,-0xc(%ebp)
801059aa:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801059ae:	75 07                	jne    801059b7 <argfd+0x56>
    return -1;
801059b0:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801059b5:	eb 21                	jmp    801059d8 <argfd+0x77>
  if(pfd)
801059b7:	83 7d 0c 00          	cmpl   $0x0,0xc(%ebp)
801059bb:	74 08                	je     801059c5 <argfd+0x64>
    *pfd = fd;
801059bd:	8b 55 f0             	mov    -0x10(%ebp),%edx
801059c0:	8b 45 0c             	mov    0xc(%ebp),%eax
801059c3:	89 10                	mov    %edx,(%eax)
  if(pf)
801059c5:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
801059c9:	74 08                	je     801059d3 <argfd+0x72>
    *pf = f;
801059cb:	8b 45 10             	mov    0x10(%ebp),%eax
801059ce:	8b 55 f4             	mov    -0xc(%ebp),%edx
801059d1:	89 10                	mov    %edx,(%eax)
  return 0;
801059d3:	b8 00 00 00 00       	mov    $0x0,%eax
}
801059d8:	c9                   	leave  
801059d9:	c3                   	ret    

801059da <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
801059da:	f3 0f 1e fb          	endbr32 
801059de:	55                   	push   %ebp
801059df:	89 e5                	mov    %esp,%ebp
801059e1:	83 ec 10             	sub    $0x10,%esp
  int fd;

  for(fd = 0; fd < NOFILE; fd++){
801059e4:	c7 45 fc 00 00 00 00 	movl   $0x0,-0x4(%ebp)
801059eb:	eb 30                	jmp    80105a1d <fdalloc+0x43>
    if(proc->ofile[fd] == 0){
801059ed:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801059f3:	8b 55 fc             	mov    -0x4(%ebp),%edx
801059f6:	83 c2 08             	add    $0x8,%edx
801059f9:	8b 44 90 08          	mov    0x8(%eax,%edx,4),%eax
801059fd:	85 c0                	test   %eax,%eax
801059ff:	75 18                	jne    80105a19 <fdalloc+0x3f>
      proc->ofile[fd] = f;
80105a01:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80105a07:	8b 55 fc             	mov    -0x4(%ebp),%edx
80105a0a:	8d 4a 08             	lea    0x8(%edx),%ecx
80105a0d:	8b 55 08             	mov    0x8(%ebp),%edx
80105a10:	89 54 88 08          	mov    %edx,0x8(%eax,%ecx,4)
      return fd;
80105a14:	8b 45 fc             	mov    -0x4(%ebp),%eax
80105a17:	eb 0f                	jmp    80105a28 <fdalloc+0x4e>
  for(fd = 0; fd < NOFILE; fd++){
80105a19:	83 45 fc 01          	addl   $0x1,-0x4(%ebp)
80105a1d:	83 7d fc 0f          	cmpl   $0xf,-0x4(%ebp)
80105a21:	7e ca                	jle    801059ed <fdalloc+0x13>
    }
  }
  return -1;
80105a23:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80105a28:	c9                   	leave  
80105a29:	c3                   	ret    

80105a2a <sys_dup>:

int
sys_dup(void)
{
80105a2a:	f3 0f 1e fb          	endbr32 
80105a2e:	55                   	push   %ebp
80105a2f:	89 e5                	mov    %esp,%ebp
80105a31:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  int fd;
  
  if(argfd(0, 0, &f) < 0)
80105a34:	83 ec 04             	sub    $0x4,%esp
80105a37:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105a3a:	50                   	push   %eax
80105a3b:	6a 00                	push   $0x0
80105a3d:	6a 00                	push   $0x0
80105a3f:	e8 1d ff ff ff       	call   80105961 <argfd>
80105a44:	83 c4 10             	add    $0x10,%esp
80105a47:	85 c0                	test   %eax,%eax
80105a49:	79 07                	jns    80105a52 <sys_dup+0x28>
    return -1;
80105a4b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105a50:	eb 31                	jmp    80105a83 <sys_dup+0x59>
  if((fd=fdalloc(f)) < 0)
80105a52:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105a55:	83 ec 0c             	sub    $0xc,%esp
80105a58:	50                   	push   %eax
80105a59:	e8 7c ff ff ff       	call   801059da <fdalloc>
80105a5e:	83 c4 10             	add    $0x10,%esp
80105a61:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105a64:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105a68:	79 07                	jns    80105a71 <sys_dup+0x47>
    return -1;
80105a6a:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105a6f:	eb 12                	jmp    80105a83 <sys_dup+0x59>
  filedup(f);
80105a71:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105a74:	83 ec 0c             	sub    $0xc,%esp
80105a77:	50                   	push   %eax
80105a78:	e8 f2 b5 ff ff       	call   8010106f <filedup>
80105a7d:	83 c4 10             	add    $0x10,%esp
  return fd;
80105a80:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
80105a83:	c9                   	leave  
80105a84:	c3                   	ret    

80105a85 <sys_read>:

int
sys_read(void)
{
80105a85:	f3 0f 1e fb          	endbr32 
80105a89:	55                   	push   %ebp
80105a8a:	89 e5                	mov    %esp,%ebp
80105a8c:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  int n;
  char *p;

  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argptr(1, &p, n) < 0)
80105a8f:	83 ec 04             	sub    $0x4,%esp
80105a92:	8d 45 f4             	lea    -0xc(%ebp),%eax
80105a95:	50                   	push   %eax
80105a96:	6a 00                	push   $0x0
80105a98:	6a 00                	push   $0x0
80105a9a:	e8 c2 fe ff ff       	call   80105961 <argfd>
80105a9f:	83 c4 10             	add    $0x10,%esp
80105aa2:	85 c0                	test   %eax,%eax
80105aa4:	78 2e                	js     80105ad4 <sys_read+0x4f>
80105aa6:	83 ec 08             	sub    $0x8,%esp
80105aa9:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105aac:	50                   	push   %eax
80105aad:	6a 02                	push   $0x2
80105aaf:	e8 62 fd ff ff       	call   80105816 <argint>
80105ab4:	83 c4 10             	add    $0x10,%esp
80105ab7:	85 c0                	test   %eax,%eax
80105ab9:	78 19                	js     80105ad4 <sys_read+0x4f>
80105abb:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105abe:	83 ec 04             	sub    $0x4,%esp
80105ac1:	50                   	push   %eax
80105ac2:	8d 45 ec             	lea    -0x14(%ebp),%eax
80105ac5:	50                   	push   %eax
80105ac6:	6a 01                	push   $0x1
80105ac8:	e8 75 fd ff ff       	call   80105842 <argptr>
80105acd:	83 c4 10             	add    $0x10,%esp
80105ad0:	85 c0                	test   %eax,%eax
80105ad2:	79 07                	jns    80105adb <sys_read+0x56>
    return -1;
80105ad4:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105ad9:	eb 17                	jmp    80105af2 <sys_read+0x6d>
  return fileread(f, p, n);
80105adb:	8b 4d f0             	mov    -0x10(%ebp),%ecx
80105ade:	8b 55 ec             	mov    -0x14(%ebp),%edx
80105ae1:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105ae4:	83 ec 04             	sub    $0x4,%esp
80105ae7:	51                   	push   %ecx
80105ae8:	52                   	push   %edx
80105ae9:	50                   	push   %eax
80105aea:	e8 1c b7 ff ff       	call   8010120b <fileread>
80105aef:	83 c4 10             	add    $0x10,%esp
}
80105af2:	c9                   	leave  
80105af3:	c3                   	ret    

80105af4 <sys_write>:

int
sys_write(void)
{
80105af4:	f3 0f 1e fb          	endbr32 
80105af8:	55                   	push   %ebp
80105af9:	89 e5                	mov    %esp,%ebp
80105afb:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  int n;
  char *p;

  if(argfd(0, 0, &f) < 0 || argint(2, &n) < 0 || argptr(1, &p, n) < 0)
80105afe:	83 ec 04             	sub    $0x4,%esp
80105b01:	8d 45 f4             	lea    -0xc(%ebp),%eax
80105b04:	50                   	push   %eax
80105b05:	6a 00                	push   $0x0
80105b07:	6a 00                	push   $0x0
80105b09:	e8 53 fe ff ff       	call   80105961 <argfd>
80105b0e:	83 c4 10             	add    $0x10,%esp
80105b11:	85 c0                	test   %eax,%eax
80105b13:	78 2e                	js     80105b43 <sys_write+0x4f>
80105b15:	83 ec 08             	sub    $0x8,%esp
80105b18:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105b1b:	50                   	push   %eax
80105b1c:	6a 02                	push   $0x2
80105b1e:	e8 f3 fc ff ff       	call   80105816 <argint>
80105b23:	83 c4 10             	add    $0x10,%esp
80105b26:	85 c0                	test   %eax,%eax
80105b28:	78 19                	js     80105b43 <sys_write+0x4f>
80105b2a:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105b2d:	83 ec 04             	sub    $0x4,%esp
80105b30:	50                   	push   %eax
80105b31:	8d 45 ec             	lea    -0x14(%ebp),%eax
80105b34:	50                   	push   %eax
80105b35:	6a 01                	push   $0x1
80105b37:	e8 06 fd ff ff       	call   80105842 <argptr>
80105b3c:	83 c4 10             	add    $0x10,%esp
80105b3f:	85 c0                	test   %eax,%eax
80105b41:	79 07                	jns    80105b4a <sys_write+0x56>
    return -1;
80105b43:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105b48:	eb 17                	jmp    80105b61 <sys_write+0x6d>
  return filewrite(f, p, n);
80105b4a:	8b 4d f0             	mov    -0x10(%ebp),%ecx
80105b4d:	8b 55 ec             	mov    -0x14(%ebp),%edx
80105b50:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105b53:	83 ec 04             	sub    $0x4,%esp
80105b56:	51                   	push   %ecx
80105b57:	52                   	push   %edx
80105b58:	50                   	push   %eax
80105b59:	e8 69 b7 ff ff       	call   801012c7 <filewrite>
80105b5e:	83 c4 10             	add    $0x10,%esp
}
80105b61:	c9                   	leave  
80105b62:	c3                   	ret    

80105b63 <sys_close>:

int
sys_close(void)
{
80105b63:	f3 0f 1e fb          	endbr32 
80105b67:	55                   	push   %ebp
80105b68:	89 e5                	mov    %esp,%ebp
80105b6a:	83 ec 18             	sub    $0x18,%esp
  int fd;
  struct file *f;
  
  if(argfd(0, &fd, &f) < 0)
80105b6d:	83 ec 04             	sub    $0x4,%esp
80105b70:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105b73:	50                   	push   %eax
80105b74:	8d 45 f4             	lea    -0xc(%ebp),%eax
80105b77:	50                   	push   %eax
80105b78:	6a 00                	push   $0x0
80105b7a:	e8 e2 fd ff ff       	call   80105961 <argfd>
80105b7f:	83 c4 10             	add    $0x10,%esp
80105b82:	85 c0                	test   %eax,%eax
80105b84:	79 07                	jns    80105b8d <sys_close+0x2a>
    return -1;
80105b86:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105b8b:	eb 28                	jmp    80105bb5 <sys_close+0x52>
  proc->ofile[fd] = 0;
80105b8d:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80105b93:	8b 55 f4             	mov    -0xc(%ebp),%edx
80105b96:	83 c2 08             	add    $0x8,%edx
80105b99:	c7 44 90 08 00 00 00 	movl   $0x0,0x8(%eax,%edx,4)
80105ba0:	00 
  fileclose(f);
80105ba1:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105ba4:	83 ec 0c             	sub    $0xc,%esp
80105ba7:	50                   	push   %eax
80105ba8:	e8 17 b5 ff ff       	call   801010c4 <fileclose>
80105bad:	83 c4 10             	add    $0x10,%esp
  return 0;
80105bb0:	b8 00 00 00 00       	mov    $0x0,%eax
}
80105bb5:	c9                   	leave  
80105bb6:	c3                   	ret    

80105bb7 <sys_fstat>:

int
sys_fstat(void)
{
80105bb7:	f3 0f 1e fb          	endbr32 
80105bbb:	55                   	push   %ebp
80105bbc:	89 e5                	mov    %esp,%ebp
80105bbe:	83 ec 18             	sub    $0x18,%esp
  struct file *f;
  struct stat *st;
  
  if(argfd(0, 0, &f) < 0 || argptr(1, (void*)&st, sizeof(*st)) < 0)
80105bc1:	83 ec 04             	sub    $0x4,%esp
80105bc4:	8d 45 f4             	lea    -0xc(%ebp),%eax
80105bc7:	50                   	push   %eax
80105bc8:	6a 00                	push   $0x0
80105bca:	6a 00                	push   $0x0
80105bcc:	e8 90 fd ff ff       	call   80105961 <argfd>
80105bd1:	83 c4 10             	add    $0x10,%esp
80105bd4:	85 c0                	test   %eax,%eax
80105bd6:	78 17                	js     80105bef <sys_fstat+0x38>
80105bd8:	83 ec 04             	sub    $0x4,%esp
80105bdb:	6a 14                	push   $0x14
80105bdd:	8d 45 f0             	lea    -0x10(%ebp),%eax
80105be0:	50                   	push   %eax
80105be1:	6a 01                	push   $0x1
80105be3:	e8 5a fc ff ff       	call   80105842 <argptr>
80105be8:	83 c4 10             	add    $0x10,%esp
80105beb:	85 c0                	test   %eax,%eax
80105bed:	79 07                	jns    80105bf6 <sys_fstat+0x3f>
    return -1;
80105bef:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105bf4:	eb 13                	jmp    80105c09 <sys_fstat+0x52>
  return filestat(f, st);
80105bf6:	8b 55 f0             	mov    -0x10(%ebp),%edx
80105bf9:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105bfc:	83 ec 08             	sub    $0x8,%esp
80105bff:	52                   	push   %edx
80105c00:	50                   	push   %eax
80105c01:	e8 aa b5 ff ff       	call   801011b0 <filestat>
80105c06:	83 c4 10             	add    $0x10,%esp
}
80105c09:	c9                   	leave  
80105c0a:	c3                   	ret    

80105c0b <sys_link>:

// Create the path new as a link to the same inode as old.
int
sys_link(void)
{
80105c0b:	f3 0f 1e fb          	endbr32 
80105c0f:	55                   	push   %ebp
80105c10:	89 e5                	mov    %esp,%ebp
80105c12:	83 ec 28             	sub    $0x28,%esp
  char name[DIRSIZ], *new, *old;
  struct inode *dp, *ip;

  if(argstr(0, &old) < 0 || argstr(1, &new) < 0)
80105c15:	83 ec 08             	sub    $0x8,%esp
80105c18:	8d 45 d8             	lea    -0x28(%ebp),%eax
80105c1b:	50                   	push   %eax
80105c1c:	6a 00                	push   $0x0
80105c1e:	e8 80 fc ff ff       	call   801058a3 <argstr>
80105c23:	83 c4 10             	add    $0x10,%esp
80105c26:	85 c0                	test   %eax,%eax
80105c28:	78 15                	js     80105c3f <sys_link+0x34>
80105c2a:	83 ec 08             	sub    $0x8,%esp
80105c2d:	8d 45 dc             	lea    -0x24(%ebp),%eax
80105c30:	50                   	push   %eax
80105c31:	6a 01                	push   $0x1
80105c33:	e8 6b fc ff ff       	call   801058a3 <argstr>
80105c38:	83 c4 10             	add    $0x10,%esp
80105c3b:	85 c0                	test   %eax,%eax
80105c3d:	79 0a                	jns    80105c49 <sys_link+0x3e>
    return -1;
80105c3f:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105c44:	e9 68 01 00 00       	jmp    80105db1 <sys_link+0x1a6>

  begin_op();
80105c49:	e8 4f da ff ff       	call   8010369d <begin_op>
  if((ip = namei(old)) == 0){
80105c4e:	8b 45 d8             	mov    -0x28(%ebp),%eax
80105c51:	83 ec 0c             	sub    $0xc,%esp
80105c54:	50                   	push   %eax
80105c55:	e8 a0 c9 ff ff       	call   801025fa <namei>
80105c5a:	83 c4 10             	add    $0x10,%esp
80105c5d:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105c60:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105c64:	75 0f                	jne    80105c75 <sys_link+0x6a>
    end_op();
80105c66:	e8 c2 da ff ff       	call   8010372d <end_op>
    return -1;
80105c6b:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105c70:	e9 3c 01 00 00       	jmp    80105db1 <sys_link+0x1a6>
  }

  ilock(ip);
80105c75:	83 ec 0c             	sub    $0xc,%esp
80105c78:	ff 75 f4             	pushl  -0xc(%ebp)
80105c7b:	e8 91 bd ff ff       	call   80101a11 <ilock>
80105c80:	83 c4 10             	add    $0x10,%esp
  if(ip->type == T_DIR){
80105c83:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105c86:	0f b7 40 10          	movzwl 0x10(%eax),%eax
80105c8a:	66 83 f8 01          	cmp    $0x1,%ax
80105c8e:	75 1d                	jne    80105cad <sys_link+0xa2>
    iunlockput(ip);
80105c90:	83 ec 0c             	sub    $0xc,%esp
80105c93:	ff 75 f4             	pushl  -0xc(%ebp)
80105c96:	e8 42 c0 ff ff       	call   80101cdd <iunlockput>
80105c9b:	83 c4 10             	add    $0x10,%esp
    end_op();
80105c9e:	e8 8a da ff ff       	call   8010372d <end_op>
    return -1;
80105ca3:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105ca8:	e9 04 01 00 00       	jmp    80105db1 <sys_link+0x1a6>
  }

  ip->nlink++;
80105cad:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105cb0:	0f b7 40 16          	movzwl 0x16(%eax),%eax
80105cb4:	83 c0 01             	add    $0x1,%eax
80105cb7:	89 c2                	mov    %eax,%edx
80105cb9:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105cbc:	66 89 50 16          	mov    %dx,0x16(%eax)
  iupdate(ip);
80105cc0:	83 ec 0c             	sub    $0xc,%esp
80105cc3:	ff 75 f4             	pushl  -0xc(%ebp)
80105cc6:	e8 60 bb ff ff       	call   8010182b <iupdate>
80105ccb:	83 c4 10             	add    $0x10,%esp
  iunlock(ip);
80105cce:	83 ec 0c             	sub    $0xc,%esp
80105cd1:	ff 75 f4             	pushl  -0xc(%ebp)
80105cd4:	e8 9a be ff ff       	call   80101b73 <iunlock>
80105cd9:	83 c4 10             	add    $0x10,%esp

  if((dp = nameiparent(new, name)) == 0)
80105cdc:	8b 45 dc             	mov    -0x24(%ebp),%eax
80105cdf:	83 ec 08             	sub    $0x8,%esp
80105ce2:	8d 55 e2             	lea    -0x1e(%ebp),%edx
80105ce5:	52                   	push   %edx
80105ce6:	50                   	push   %eax
80105ce7:	e8 2e c9 ff ff       	call   8010261a <nameiparent>
80105cec:	83 c4 10             	add    $0x10,%esp
80105cef:	89 45 f0             	mov    %eax,-0x10(%ebp)
80105cf2:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105cf6:	74 71                	je     80105d69 <sys_link+0x15e>
    goto bad;
  ilock(dp);
80105cf8:	83 ec 0c             	sub    $0xc,%esp
80105cfb:	ff 75 f0             	pushl  -0x10(%ebp)
80105cfe:	e8 0e bd ff ff       	call   80101a11 <ilock>
80105d03:	83 c4 10             	add    $0x10,%esp
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
80105d06:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105d09:	8b 10                	mov    (%eax),%edx
80105d0b:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105d0e:	8b 00                	mov    (%eax),%eax
80105d10:	39 c2                	cmp    %eax,%edx
80105d12:	75 1d                	jne    80105d31 <sys_link+0x126>
80105d14:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105d17:	8b 40 04             	mov    0x4(%eax),%eax
80105d1a:	83 ec 04             	sub    $0x4,%esp
80105d1d:	50                   	push   %eax
80105d1e:	8d 45 e2             	lea    -0x1e(%ebp),%eax
80105d21:	50                   	push   %eax
80105d22:	ff 75 f0             	pushl  -0x10(%ebp)
80105d25:	e8 2c c6 ff ff       	call   80102356 <dirlink>
80105d2a:	83 c4 10             	add    $0x10,%esp
80105d2d:	85 c0                	test   %eax,%eax
80105d2f:	79 10                	jns    80105d41 <sys_link+0x136>
    iunlockput(dp);
80105d31:	83 ec 0c             	sub    $0xc,%esp
80105d34:	ff 75 f0             	pushl  -0x10(%ebp)
80105d37:	e8 a1 bf ff ff       	call   80101cdd <iunlockput>
80105d3c:	83 c4 10             	add    $0x10,%esp
    goto bad;
80105d3f:	eb 29                	jmp    80105d6a <sys_link+0x15f>
  }
  iunlockput(dp);
80105d41:	83 ec 0c             	sub    $0xc,%esp
80105d44:	ff 75 f0             	pushl  -0x10(%ebp)
80105d47:	e8 91 bf ff ff       	call   80101cdd <iunlockput>
80105d4c:	83 c4 10             	add    $0x10,%esp
  iput(ip);
80105d4f:	83 ec 0c             	sub    $0xc,%esp
80105d52:	ff 75 f4             	pushl  -0xc(%ebp)
80105d55:	e8 8f be ff ff       	call   80101be9 <iput>
80105d5a:	83 c4 10             	add    $0x10,%esp

  end_op();
80105d5d:	e8 cb d9 ff ff       	call   8010372d <end_op>

  return 0;
80105d62:	b8 00 00 00 00       	mov    $0x0,%eax
80105d67:	eb 48                	jmp    80105db1 <sys_link+0x1a6>
    goto bad;
80105d69:	90                   	nop

bad:
  ilock(ip);
80105d6a:	83 ec 0c             	sub    $0xc,%esp
80105d6d:	ff 75 f4             	pushl  -0xc(%ebp)
80105d70:	e8 9c bc ff ff       	call   80101a11 <ilock>
80105d75:	83 c4 10             	add    $0x10,%esp
  ip->nlink--;
80105d78:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105d7b:	0f b7 40 16          	movzwl 0x16(%eax),%eax
80105d7f:	83 e8 01             	sub    $0x1,%eax
80105d82:	89 c2                	mov    %eax,%edx
80105d84:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105d87:	66 89 50 16          	mov    %dx,0x16(%eax)
  iupdate(ip);
80105d8b:	83 ec 0c             	sub    $0xc,%esp
80105d8e:	ff 75 f4             	pushl  -0xc(%ebp)
80105d91:	e8 95 ba ff ff       	call   8010182b <iupdate>
80105d96:	83 c4 10             	add    $0x10,%esp
  iunlockput(ip);
80105d99:	83 ec 0c             	sub    $0xc,%esp
80105d9c:	ff 75 f4             	pushl  -0xc(%ebp)
80105d9f:	e8 39 bf ff ff       	call   80101cdd <iunlockput>
80105da4:	83 c4 10             	add    $0x10,%esp
  end_op();
80105da7:	e8 81 d9 ff ff       	call   8010372d <end_op>
  return -1;
80105dac:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80105db1:	c9                   	leave  
80105db2:	c3                   	ret    

80105db3 <isdirempty>:

// Is the directory dp empty except for "." and ".." ?
static int
isdirempty(struct inode *dp)
{
80105db3:	f3 0f 1e fb          	endbr32 
80105db7:	55                   	push   %ebp
80105db8:	89 e5                	mov    %esp,%ebp
80105dba:	83 ec 28             	sub    $0x28,%esp
  int off;
  struct dirent de;

  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
80105dbd:	c7 45 f4 20 00 00 00 	movl   $0x20,-0xc(%ebp)
80105dc4:	eb 40                	jmp    80105e06 <isdirempty+0x53>
    if(readi(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
80105dc6:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105dc9:	6a 10                	push   $0x10
80105dcb:	50                   	push   %eax
80105dcc:	8d 45 e4             	lea    -0x1c(%ebp),%eax
80105dcf:	50                   	push   %eax
80105dd0:	ff 75 08             	pushl  0x8(%ebp)
80105dd3:	e8 be c1 ff ff       	call   80101f96 <readi>
80105dd8:	83 c4 10             	add    $0x10,%esp
80105ddb:	83 f8 10             	cmp    $0x10,%eax
80105dde:	74 0d                	je     80105ded <isdirempty+0x3a>
      panic("isdirempty: readi");
80105de0:	83 ec 0c             	sub    $0xc,%esp
80105de3:	68 0b 8d 10 80       	push   $0x80108d0b
80105de8:	e8 aa a7 ff ff       	call   80100597 <panic>
    if(de.inum != 0)
80105ded:	0f b7 45 e4          	movzwl -0x1c(%ebp),%eax
80105df1:	66 85 c0             	test   %ax,%ax
80105df4:	74 07                	je     80105dfd <isdirempty+0x4a>
      return 0;
80105df6:	b8 00 00 00 00       	mov    $0x0,%eax
80105dfb:	eb 1b                	jmp    80105e18 <isdirempty+0x65>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
80105dfd:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105e00:	83 c0 10             	add    $0x10,%eax
80105e03:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105e06:	8b 45 08             	mov    0x8(%ebp),%eax
80105e09:	8b 50 18             	mov    0x18(%eax),%edx
80105e0c:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105e0f:	39 c2                	cmp    %eax,%edx
80105e11:	77 b3                	ja     80105dc6 <isdirempty+0x13>
  }
  return 1;
80105e13:	b8 01 00 00 00       	mov    $0x1,%eax
}
80105e18:	c9                   	leave  
80105e19:	c3                   	ret    

80105e1a <sys_unlink>:

//PAGEBREAK!
int
sys_unlink(void)
{
80105e1a:	f3 0f 1e fb          	endbr32 
80105e1e:	55                   	push   %ebp
80105e1f:	89 e5                	mov    %esp,%ebp
80105e21:	83 ec 38             	sub    $0x38,%esp
  struct inode *ip, *dp;
  struct dirent de;
  char name[DIRSIZ], *path;
  uint off;

  if(argstr(0, &path) < 0)
80105e24:	83 ec 08             	sub    $0x8,%esp
80105e27:	8d 45 cc             	lea    -0x34(%ebp),%eax
80105e2a:	50                   	push   %eax
80105e2b:	6a 00                	push   $0x0
80105e2d:	e8 71 fa ff ff       	call   801058a3 <argstr>
80105e32:	83 c4 10             	add    $0x10,%esp
80105e35:	85 c0                	test   %eax,%eax
80105e37:	79 0a                	jns    80105e43 <sys_unlink+0x29>
    return -1;
80105e39:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105e3e:	e9 bf 01 00 00       	jmp    80106002 <sys_unlink+0x1e8>

  begin_op();
80105e43:	e8 55 d8 ff ff       	call   8010369d <begin_op>
  if((dp = nameiparent(path, name)) == 0){
80105e48:	8b 45 cc             	mov    -0x34(%ebp),%eax
80105e4b:	83 ec 08             	sub    $0x8,%esp
80105e4e:	8d 55 d2             	lea    -0x2e(%ebp),%edx
80105e51:	52                   	push   %edx
80105e52:	50                   	push   %eax
80105e53:	e8 c2 c7 ff ff       	call   8010261a <nameiparent>
80105e58:	83 c4 10             	add    $0x10,%esp
80105e5b:	89 45 f4             	mov    %eax,-0xc(%ebp)
80105e5e:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80105e62:	75 0f                	jne    80105e73 <sys_unlink+0x59>
    end_op();
80105e64:	e8 c4 d8 ff ff       	call   8010372d <end_op>
    return -1;
80105e69:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80105e6e:	e9 8f 01 00 00       	jmp    80106002 <sys_unlink+0x1e8>
  }

  ilock(dp);
80105e73:	83 ec 0c             	sub    $0xc,%esp
80105e76:	ff 75 f4             	pushl  -0xc(%ebp)
80105e79:	e8 93 bb ff ff       	call   80101a11 <ilock>
80105e7e:	83 c4 10             	add    $0x10,%esp

  // Cannot unlink "." or "..".
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
80105e81:	83 ec 08             	sub    $0x8,%esp
80105e84:	68 1d 8d 10 80       	push   $0x80108d1d
80105e89:	8d 45 d2             	lea    -0x2e(%ebp),%eax
80105e8c:	50                   	push   %eax
80105e8d:	e8 e7 c3 ff ff       	call   80102279 <namecmp>
80105e92:	83 c4 10             	add    $0x10,%esp
80105e95:	85 c0                	test   %eax,%eax
80105e97:	0f 84 49 01 00 00    	je     80105fe6 <sys_unlink+0x1cc>
80105e9d:	83 ec 08             	sub    $0x8,%esp
80105ea0:	68 1f 8d 10 80       	push   $0x80108d1f
80105ea5:	8d 45 d2             	lea    -0x2e(%ebp),%eax
80105ea8:	50                   	push   %eax
80105ea9:	e8 cb c3 ff ff       	call   80102279 <namecmp>
80105eae:	83 c4 10             	add    $0x10,%esp
80105eb1:	85 c0                	test   %eax,%eax
80105eb3:	0f 84 2d 01 00 00    	je     80105fe6 <sys_unlink+0x1cc>
    goto bad;

  if((ip = dirlookup(dp, name, &off)) == 0)
80105eb9:	83 ec 04             	sub    $0x4,%esp
80105ebc:	8d 45 c8             	lea    -0x38(%ebp),%eax
80105ebf:	50                   	push   %eax
80105ec0:	8d 45 d2             	lea    -0x2e(%ebp),%eax
80105ec3:	50                   	push   %eax
80105ec4:	ff 75 f4             	pushl  -0xc(%ebp)
80105ec7:	e8 cc c3 ff ff       	call   80102298 <dirlookup>
80105ecc:	83 c4 10             	add    $0x10,%esp
80105ecf:	89 45 f0             	mov    %eax,-0x10(%ebp)
80105ed2:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80105ed6:	0f 84 0d 01 00 00    	je     80105fe9 <sys_unlink+0x1cf>
    goto bad;
  ilock(ip);
80105edc:	83 ec 0c             	sub    $0xc,%esp
80105edf:	ff 75 f0             	pushl  -0x10(%ebp)
80105ee2:	e8 2a bb ff ff       	call   80101a11 <ilock>
80105ee7:	83 c4 10             	add    $0x10,%esp

  if(ip->nlink < 1)
80105eea:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105eed:	0f b7 40 16          	movzwl 0x16(%eax),%eax
80105ef1:	66 85 c0             	test   %ax,%ax
80105ef4:	7f 0d                	jg     80105f03 <sys_unlink+0xe9>
    panic("unlink: nlink < 1");
80105ef6:	83 ec 0c             	sub    $0xc,%esp
80105ef9:	68 22 8d 10 80       	push   $0x80108d22
80105efe:	e8 94 a6 ff ff       	call   80100597 <panic>
  if(ip->type == T_DIR && !isdirempty(ip)){
80105f03:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105f06:	0f b7 40 10          	movzwl 0x10(%eax),%eax
80105f0a:	66 83 f8 01          	cmp    $0x1,%ax
80105f0e:	75 25                	jne    80105f35 <sys_unlink+0x11b>
80105f10:	83 ec 0c             	sub    $0xc,%esp
80105f13:	ff 75 f0             	pushl  -0x10(%ebp)
80105f16:	e8 98 fe ff ff       	call   80105db3 <isdirempty>
80105f1b:	83 c4 10             	add    $0x10,%esp
80105f1e:	85 c0                	test   %eax,%eax
80105f20:	75 13                	jne    80105f35 <sys_unlink+0x11b>
    iunlockput(ip);
80105f22:	83 ec 0c             	sub    $0xc,%esp
80105f25:	ff 75 f0             	pushl  -0x10(%ebp)
80105f28:	e8 b0 bd ff ff       	call   80101cdd <iunlockput>
80105f2d:	83 c4 10             	add    $0x10,%esp
    goto bad;
80105f30:	e9 b5 00 00 00       	jmp    80105fea <sys_unlink+0x1d0>
  }

  memset(&de, 0, sizeof(de));
80105f35:	83 ec 04             	sub    $0x4,%esp
80105f38:	6a 10                	push   $0x10
80105f3a:	6a 00                	push   $0x0
80105f3c:	8d 45 e0             	lea    -0x20(%ebp),%eax
80105f3f:	50                   	push   %eax
80105f40:	e8 84 f5 ff ff       	call   801054c9 <memset>
80105f45:	83 c4 10             	add    $0x10,%esp
  if(writei(dp, (char*)&de, off, sizeof(de)) != sizeof(de))
80105f48:	8b 45 c8             	mov    -0x38(%ebp),%eax
80105f4b:	6a 10                	push   $0x10
80105f4d:	50                   	push   %eax
80105f4e:	8d 45 e0             	lea    -0x20(%ebp),%eax
80105f51:	50                   	push   %eax
80105f52:	ff 75 f4             	pushl  -0xc(%ebp)
80105f55:	e8 95 c1 ff ff       	call   801020ef <writei>
80105f5a:	83 c4 10             	add    $0x10,%esp
80105f5d:	83 f8 10             	cmp    $0x10,%eax
80105f60:	74 0d                	je     80105f6f <sys_unlink+0x155>
    panic("unlink: writei");
80105f62:	83 ec 0c             	sub    $0xc,%esp
80105f65:	68 34 8d 10 80       	push   $0x80108d34
80105f6a:	e8 28 a6 ff ff       	call   80100597 <panic>
  if(ip->type == T_DIR){
80105f6f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105f72:	0f b7 40 10          	movzwl 0x10(%eax),%eax
80105f76:	66 83 f8 01          	cmp    $0x1,%ax
80105f7a:	75 21                	jne    80105f9d <sys_unlink+0x183>
    dp->nlink--;
80105f7c:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105f7f:	0f b7 40 16          	movzwl 0x16(%eax),%eax
80105f83:	83 e8 01             	sub    $0x1,%eax
80105f86:	89 c2                	mov    %eax,%edx
80105f88:	8b 45 f4             	mov    -0xc(%ebp),%eax
80105f8b:	66 89 50 16          	mov    %dx,0x16(%eax)
    iupdate(dp);
80105f8f:	83 ec 0c             	sub    $0xc,%esp
80105f92:	ff 75 f4             	pushl  -0xc(%ebp)
80105f95:	e8 91 b8 ff ff       	call   8010182b <iupdate>
80105f9a:	83 c4 10             	add    $0x10,%esp
  }
  iunlockput(dp);
80105f9d:	83 ec 0c             	sub    $0xc,%esp
80105fa0:	ff 75 f4             	pushl  -0xc(%ebp)
80105fa3:	e8 35 bd ff ff       	call   80101cdd <iunlockput>
80105fa8:	83 c4 10             	add    $0x10,%esp

  ip->nlink--;
80105fab:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105fae:	0f b7 40 16          	movzwl 0x16(%eax),%eax
80105fb2:	83 e8 01             	sub    $0x1,%eax
80105fb5:	89 c2                	mov    %eax,%edx
80105fb7:	8b 45 f0             	mov    -0x10(%ebp),%eax
80105fba:	66 89 50 16          	mov    %dx,0x16(%eax)
  iupdate(ip);
80105fbe:	83 ec 0c             	sub    $0xc,%esp
80105fc1:	ff 75 f0             	pushl  -0x10(%ebp)
80105fc4:	e8 62 b8 ff ff       	call   8010182b <iupdate>
80105fc9:	83 c4 10             	add    $0x10,%esp
  iunlockput(ip);
80105fcc:	83 ec 0c             	sub    $0xc,%esp
80105fcf:	ff 75 f0             	pushl  -0x10(%ebp)
80105fd2:	e8 06 bd ff ff       	call   80101cdd <iunlockput>
80105fd7:	83 c4 10             	add    $0x10,%esp

  end_op();
80105fda:	e8 4e d7 ff ff       	call   8010372d <end_op>

  return 0;
80105fdf:	b8 00 00 00 00       	mov    $0x0,%eax
80105fe4:	eb 1c                	jmp    80106002 <sys_unlink+0x1e8>
    goto bad;
80105fe6:	90                   	nop
80105fe7:	eb 01                	jmp    80105fea <sys_unlink+0x1d0>
    goto bad;
80105fe9:	90                   	nop

bad:
  iunlockput(dp);
80105fea:	83 ec 0c             	sub    $0xc,%esp
80105fed:	ff 75 f4             	pushl  -0xc(%ebp)
80105ff0:	e8 e8 bc ff ff       	call   80101cdd <iunlockput>
80105ff5:	83 c4 10             	add    $0x10,%esp
  end_op();
80105ff8:	e8 30 d7 ff ff       	call   8010372d <end_op>
  return -1;
80105ffd:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
}
80106002:	c9                   	leave  
80106003:	c3                   	ret    

80106004 <create>:

static struct inode*
create(char *path, short type, short major, short minor)
{
80106004:	f3 0f 1e fb          	endbr32 
80106008:	55                   	push   %ebp
80106009:	89 e5                	mov    %esp,%ebp
8010600b:	83 ec 38             	sub    $0x38,%esp
8010600e:	8b 4d 0c             	mov    0xc(%ebp),%ecx
80106011:	8b 55 10             	mov    0x10(%ebp),%edx
80106014:	8b 45 14             	mov    0x14(%ebp),%eax
80106017:	66 89 4d d4          	mov    %cx,-0x2c(%ebp)
8010601b:	66 89 55 d0          	mov    %dx,-0x30(%ebp)
8010601f:	66 89 45 cc          	mov    %ax,-0x34(%ebp)
  uint off;
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
80106023:	83 ec 08             	sub    $0x8,%esp
80106026:	8d 45 de             	lea    -0x22(%ebp),%eax
80106029:	50                   	push   %eax
8010602a:	ff 75 08             	pushl  0x8(%ebp)
8010602d:	e8 e8 c5 ff ff       	call   8010261a <nameiparent>
80106032:	83 c4 10             	add    $0x10,%esp
80106035:	89 45 f4             	mov    %eax,-0xc(%ebp)
80106038:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010603c:	75 0a                	jne    80106048 <create+0x44>
    return 0;
8010603e:	b8 00 00 00 00       	mov    $0x0,%eax
80106043:	e9 90 01 00 00       	jmp    801061d8 <create+0x1d4>
  ilock(dp);
80106048:	83 ec 0c             	sub    $0xc,%esp
8010604b:	ff 75 f4             	pushl  -0xc(%ebp)
8010604e:	e8 be b9 ff ff       	call   80101a11 <ilock>
80106053:	83 c4 10             	add    $0x10,%esp

  if((ip = dirlookup(dp, name, &off)) != 0){
80106056:	83 ec 04             	sub    $0x4,%esp
80106059:	8d 45 ec             	lea    -0x14(%ebp),%eax
8010605c:	50                   	push   %eax
8010605d:	8d 45 de             	lea    -0x22(%ebp),%eax
80106060:	50                   	push   %eax
80106061:	ff 75 f4             	pushl  -0xc(%ebp)
80106064:	e8 2f c2 ff ff       	call   80102298 <dirlookup>
80106069:	83 c4 10             	add    $0x10,%esp
8010606c:	89 45 f0             	mov    %eax,-0x10(%ebp)
8010606f:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80106073:	74 50                	je     801060c5 <create+0xc1>
    iunlockput(dp);
80106075:	83 ec 0c             	sub    $0xc,%esp
80106078:	ff 75 f4             	pushl  -0xc(%ebp)
8010607b:	e8 5d bc ff ff       	call   80101cdd <iunlockput>
80106080:	83 c4 10             	add    $0x10,%esp
    ilock(ip);
80106083:	83 ec 0c             	sub    $0xc,%esp
80106086:	ff 75 f0             	pushl  -0x10(%ebp)
80106089:	e8 83 b9 ff ff       	call   80101a11 <ilock>
8010608e:	83 c4 10             	add    $0x10,%esp
    if(type == T_FILE && ip->type == T_FILE)
80106091:	66 83 7d d4 02       	cmpw   $0x2,-0x2c(%ebp)
80106096:	75 15                	jne    801060ad <create+0xa9>
80106098:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010609b:	0f b7 40 10          	movzwl 0x10(%eax),%eax
8010609f:	66 83 f8 02          	cmp    $0x2,%ax
801060a3:	75 08                	jne    801060ad <create+0xa9>
      return ip;
801060a5:	8b 45 f0             	mov    -0x10(%ebp),%eax
801060a8:	e9 2b 01 00 00       	jmp    801061d8 <create+0x1d4>
    iunlockput(ip);
801060ad:	83 ec 0c             	sub    $0xc,%esp
801060b0:	ff 75 f0             	pushl  -0x10(%ebp)
801060b3:	e8 25 bc ff ff       	call   80101cdd <iunlockput>
801060b8:	83 c4 10             	add    $0x10,%esp
    return 0;
801060bb:	b8 00 00 00 00       	mov    $0x0,%eax
801060c0:	e9 13 01 00 00       	jmp    801061d8 <create+0x1d4>
  }

  if((ip = ialloc(dp->dev, type)) == 0)
801060c5:	0f bf 55 d4          	movswl -0x2c(%ebp),%edx
801060c9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801060cc:	8b 00                	mov    (%eax),%eax
801060ce:	83 ec 08             	sub    $0x8,%esp
801060d1:	52                   	push   %edx
801060d2:	50                   	push   %eax
801060d3:	e8 78 b6 ff ff       	call   80101750 <ialloc>
801060d8:	83 c4 10             	add    $0x10,%esp
801060db:	89 45 f0             	mov    %eax,-0x10(%ebp)
801060de:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801060e2:	75 0d                	jne    801060f1 <create+0xed>
    panic("create: ialloc");
801060e4:	83 ec 0c             	sub    $0xc,%esp
801060e7:	68 43 8d 10 80       	push   $0x80108d43
801060ec:	e8 a6 a4 ff ff       	call   80100597 <panic>

  ilock(ip);
801060f1:	83 ec 0c             	sub    $0xc,%esp
801060f4:	ff 75 f0             	pushl  -0x10(%ebp)
801060f7:	e8 15 b9 ff ff       	call   80101a11 <ilock>
801060fc:	83 c4 10             	add    $0x10,%esp
  ip->major = major;
801060ff:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106102:	0f b7 55 d0          	movzwl -0x30(%ebp),%edx
80106106:	66 89 50 12          	mov    %dx,0x12(%eax)
  ip->minor = minor;
8010610a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010610d:	0f b7 55 cc          	movzwl -0x34(%ebp),%edx
80106111:	66 89 50 14          	mov    %dx,0x14(%eax)
  ip->nlink = 1;
80106115:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106118:	66 c7 40 16 01 00    	movw   $0x1,0x16(%eax)
  iupdate(ip);
8010611e:	83 ec 0c             	sub    $0xc,%esp
80106121:	ff 75 f0             	pushl  -0x10(%ebp)
80106124:	e8 02 b7 ff ff       	call   8010182b <iupdate>
80106129:	83 c4 10             	add    $0x10,%esp

  if(type == T_DIR){  // Create . and .. entries.
8010612c:	66 83 7d d4 01       	cmpw   $0x1,-0x2c(%ebp)
80106131:	75 6a                	jne    8010619d <create+0x199>
    dp->nlink++;  // for ".."
80106133:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106136:	0f b7 40 16          	movzwl 0x16(%eax),%eax
8010613a:	83 c0 01             	add    $0x1,%eax
8010613d:	89 c2                	mov    %eax,%edx
8010613f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106142:	66 89 50 16          	mov    %dx,0x16(%eax)
    iupdate(dp);
80106146:	83 ec 0c             	sub    $0xc,%esp
80106149:	ff 75 f4             	pushl  -0xc(%ebp)
8010614c:	e8 da b6 ff ff       	call   8010182b <iupdate>
80106151:	83 c4 10             	add    $0x10,%esp
    // No ip->nlink++ for ".": avoid cyclic ref count.
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
80106154:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106157:	8b 40 04             	mov    0x4(%eax),%eax
8010615a:	83 ec 04             	sub    $0x4,%esp
8010615d:	50                   	push   %eax
8010615e:	68 1d 8d 10 80       	push   $0x80108d1d
80106163:	ff 75 f0             	pushl  -0x10(%ebp)
80106166:	e8 eb c1 ff ff       	call   80102356 <dirlink>
8010616b:	83 c4 10             	add    $0x10,%esp
8010616e:	85 c0                	test   %eax,%eax
80106170:	78 1e                	js     80106190 <create+0x18c>
80106172:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106175:	8b 40 04             	mov    0x4(%eax),%eax
80106178:	83 ec 04             	sub    $0x4,%esp
8010617b:	50                   	push   %eax
8010617c:	68 1f 8d 10 80       	push   $0x80108d1f
80106181:	ff 75 f0             	pushl  -0x10(%ebp)
80106184:	e8 cd c1 ff ff       	call   80102356 <dirlink>
80106189:	83 c4 10             	add    $0x10,%esp
8010618c:	85 c0                	test   %eax,%eax
8010618e:	79 0d                	jns    8010619d <create+0x199>
      panic("create dots");
80106190:	83 ec 0c             	sub    $0xc,%esp
80106193:	68 52 8d 10 80       	push   $0x80108d52
80106198:	e8 fa a3 ff ff       	call   80100597 <panic>
  }

  if(dirlink(dp, name, ip->inum) < 0)
8010619d:	8b 45 f0             	mov    -0x10(%ebp),%eax
801061a0:	8b 40 04             	mov    0x4(%eax),%eax
801061a3:	83 ec 04             	sub    $0x4,%esp
801061a6:	50                   	push   %eax
801061a7:	8d 45 de             	lea    -0x22(%ebp),%eax
801061aa:	50                   	push   %eax
801061ab:	ff 75 f4             	pushl  -0xc(%ebp)
801061ae:	e8 a3 c1 ff ff       	call   80102356 <dirlink>
801061b3:	83 c4 10             	add    $0x10,%esp
801061b6:	85 c0                	test   %eax,%eax
801061b8:	79 0d                	jns    801061c7 <create+0x1c3>
    panic("create: dirlink");
801061ba:	83 ec 0c             	sub    $0xc,%esp
801061bd:	68 5e 8d 10 80       	push   $0x80108d5e
801061c2:	e8 d0 a3 ff ff       	call   80100597 <panic>

  iunlockput(dp);
801061c7:	83 ec 0c             	sub    $0xc,%esp
801061ca:	ff 75 f4             	pushl  -0xc(%ebp)
801061cd:	e8 0b bb ff ff       	call   80101cdd <iunlockput>
801061d2:	83 c4 10             	add    $0x10,%esp

  return ip;
801061d5:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
801061d8:	c9                   	leave  
801061d9:	c3                   	ret    

801061da <sys_open>:

int
sys_open(void)
{
801061da:	f3 0f 1e fb          	endbr32 
801061de:	55                   	push   %ebp
801061df:	89 e5                	mov    %esp,%ebp
801061e1:	83 ec 28             	sub    $0x28,%esp
  char *path;
  int fd, omode;
  struct file *f;
  struct inode *ip;

  if(argstr(0, &path) < 0 || argint(1, &omode) < 0)
801061e4:	83 ec 08             	sub    $0x8,%esp
801061e7:	8d 45 e8             	lea    -0x18(%ebp),%eax
801061ea:	50                   	push   %eax
801061eb:	6a 00                	push   $0x0
801061ed:	e8 b1 f6 ff ff       	call   801058a3 <argstr>
801061f2:	83 c4 10             	add    $0x10,%esp
801061f5:	85 c0                	test   %eax,%eax
801061f7:	78 15                	js     8010620e <sys_open+0x34>
801061f9:	83 ec 08             	sub    $0x8,%esp
801061fc:	8d 45 e4             	lea    -0x1c(%ebp),%eax
801061ff:	50                   	push   %eax
80106200:	6a 01                	push   $0x1
80106202:	e8 0f f6 ff ff       	call   80105816 <argint>
80106207:	83 c4 10             	add    $0x10,%esp
8010620a:	85 c0                	test   %eax,%eax
8010620c:	79 0a                	jns    80106218 <sys_open+0x3e>
    return -1;
8010620e:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106213:	e9 61 01 00 00       	jmp    80106379 <sys_open+0x19f>

  begin_op();
80106218:	e8 80 d4 ff ff       	call   8010369d <begin_op>

  if(omode & O_CREATE){
8010621d:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80106220:	25 00 02 00 00       	and    $0x200,%eax
80106225:	85 c0                	test   %eax,%eax
80106227:	74 2a                	je     80106253 <sys_open+0x79>
    ip = create(path, T_FILE, 0, 0);
80106229:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010622c:	6a 00                	push   $0x0
8010622e:	6a 00                	push   $0x0
80106230:	6a 02                	push   $0x2
80106232:	50                   	push   %eax
80106233:	e8 cc fd ff ff       	call   80106004 <create>
80106238:	83 c4 10             	add    $0x10,%esp
8010623b:	89 45 f4             	mov    %eax,-0xc(%ebp)
    if(ip == 0){
8010623e:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80106242:	75 75                	jne    801062b9 <sys_open+0xdf>
      end_op();
80106244:	e8 e4 d4 ff ff       	call   8010372d <end_op>
      return -1;
80106249:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010624e:	e9 26 01 00 00       	jmp    80106379 <sys_open+0x19f>
    }
  } else {
    if((ip = namei(path)) == 0){
80106253:	8b 45 e8             	mov    -0x18(%ebp),%eax
80106256:	83 ec 0c             	sub    $0xc,%esp
80106259:	50                   	push   %eax
8010625a:	e8 9b c3 ff ff       	call   801025fa <namei>
8010625f:	83 c4 10             	add    $0x10,%esp
80106262:	89 45 f4             	mov    %eax,-0xc(%ebp)
80106265:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80106269:	75 0f                	jne    8010627a <sys_open+0xa0>
      end_op();
8010626b:	e8 bd d4 ff ff       	call   8010372d <end_op>
      return -1;
80106270:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106275:	e9 ff 00 00 00       	jmp    80106379 <sys_open+0x19f>
    }
    ilock(ip);
8010627a:	83 ec 0c             	sub    $0xc,%esp
8010627d:	ff 75 f4             	pushl  -0xc(%ebp)
80106280:	e8 8c b7 ff ff       	call   80101a11 <ilock>
80106285:	83 c4 10             	add    $0x10,%esp
    if(ip->type == T_DIR && omode != O_RDONLY){
80106288:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010628b:	0f b7 40 10          	movzwl 0x10(%eax),%eax
8010628f:	66 83 f8 01          	cmp    $0x1,%ax
80106293:	75 24                	jne    801062b9 <sys_open+0xdf>
80106295:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80106298:	85 c0                	test   %eax,%eax
8010629a:	74 1d                	je     801062b9 <sys_open+0xdf>
      iunlockput(ip);
8010629c:	83 ec 0c             	sub    $0xc,%esp
8010629f:	ff 75 f4             	pushl  -0xc(%ebp)
801062a2:	e8 36 ba ff ff       	call   80101cdd <iunlockput>
801062a7:	83 c4 10             	add    $0x10,%esp
      end_op();
801062aa:	e8 7e d4 ff ff       	call   8010372d <end_op>
      return -1;
801062af:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801062b4:	e9 c0 00 00 00       	jmp    80106379 <sys_open+0x19f>
    }
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
801062b9:	e8 40 ad ff ff       	call   80100ffe <filealloc>
801062be:	89 45 f0             	mov    %eax,-0x10(%ebp)
801062c1:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801062c5:	74 17                	je     801062de <sys_open+0x104>
801062c7:	83 ec 0c             	sub    $0xc,%esp
801062ca:	ff 75 f0             	pushl  -0x10(%ebp)
801062cd:	e8 08 f7 ff ff       	call   801059da <fdalloc>
801062d2:	83 c4 10             	add    $0x10,%esp
801062d5:	89 45 ec             	mov    %eax,-0x14(%ebp)
801062d8:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
801062dc:	79 2e                	jns    8010630c <sys_open+0x132>
    if(f)
801062de:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801062e2:	74 0e                	je     801062f2 <sys_open+0x118>
      fileclose(f);
801062e4:	83 ec 0c             	sub    $0xc,%esp
801062e7:	ff 75 f0             	pushl  -0x10(%ebp)
801062ea:	e8 d5 ad ff ff       	call   801010c4 <fileclose>
801062ef:	83 c4 10             	add    $0x10,%esp
    iunlockput(ip);
801062f2:	83 ec 0c             	sub    $0xc,%esp
801062f5:	ff 75 f4             	pushl  -0xc(%ebp)
801062f8:	e8 e0 b9 ff ff       	call   80101cdd <iunlockput>
801062fd:	83 c4 10             	add    $0x10,%esp
    end_op();
80106300:	e8 28 d4 ff ff       	call   8010372d <end_op>
    return -1;
80106305:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010630a:	eb 6d                	jmp    80106379 <sys_open+0x19f>
  }
  iunlock(ip);
8010630c:	83 ec 0c             	sub    $0xc,%esp
8010630f:	ff 75 f4             	pushl  -0xc(%ebp)
80106312:	e8 5c b8 ff ff       	call   80101b73 <iunlock>
80106317:	83 c4 10             	add    $0x10,%esp
  end_op();
8010631a:	e8 0e d4 ff ff       	call   8010372d <end_op>

  f->type = FD_INODE;
8010631f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106322:	c7 00 02 00 00 00    	movl   $0x2,(%eax)
  f->ip = ip;
80106328:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010632b:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010632e:	89 50 10             	mov    %edx,0x10(%eax)
  f->off = 0;
80106331:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106334:	c7 40 14 00 00 00 00 	movl   $0x0,0x14(%eax)
  f->readable = !(omode & O_WRONLY);
8010633b:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010633e:	83 e0 01             	and    $0x1,%eax
80106341:	85 c0                	test   %eax,%eax
80106343:	0f 94 c0             	sete   %al
80106346:	89 c2                	mov    %eax,%edx
80106348:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010634b:	88 50 08             	mov    %dl,0x8(%eax)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
8010634e:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80106351:	83 e0 01             	and    $0x1,%eax
80106354:	85 c0                	test   %eax,%eax
80106356:	75 0a                	jne    80106362 <sys_open+0x188>
80106358:	8b 45 e4             	mov    -0x1c(%ebp),%eax
8010635b:	83 e0 02             	and    $0x2,%eax
8010635e:	85 c0                	test   %eax,%eax
80106360:	74 07                	je     80106369 <sys_open+0x18f>
80106362:	b8 01 00 00 00       	mov    $0x1,%eax
80106367:	eb 05                	jmp    8010636e <sys_open+0x194>
80106369:	b8 00 00 00 00       	mov    $0x0,%eax
8010636e:	89 c2                	mov    %eax,%edx
80106370:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106373:	88 50 09             	mov    %dl,0x9(%eax)
  return fd;
80106376:	8b 45 ec             	mov    -0x14(%ebp),%eax
}
80106379:	c9                   	leave  
8010637a:	c3                   	ret    

8010637b <sys_mkdir>:

int
sys_mkdir(void)
{
8010637b:	f3 0f 1e fb          	endbr32 
8010637f:	55                   	push   %ebp
80106380:	89 e5                	mov    %esp,%ebp
80106382:	83 ec 18             	sub    $0x18,%esp
  char *path;
  struct inode *ip;

  begin_op();
80106385:	e8 13 d3 ff ff       	call   8010369d <begin_op>
  if(argstr(0, &path) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
8010638a:	83 ec 08             	sub    $0x8,%esp
8010638d:	8d 45 f0             	lea    -0x10(%ebp),%eax
80106390:	50                   	push   %eax
80106391:	6a 00                	push   $0x0
80106393:	e8 0b f5 ff ff       	call   801058a3 <argstr>
80106398:	83 c4 10             	add    $0x10,%esp
8010639b:	85 c0                	test   %eax,%eax
8010639d:	78 1b                	js     801063ba <sys_mkdir+0x3f>
8010639f:	8b 45 f0             	mov    -0x10(%ebp),%eax
801063a2:	6a 00                	push   $0x0
801063a4:	6a 00                	push   $0x0
801063a6:	6a 01                	push   $0x1
801063a8:	50                   	push   %eax
801063a9:	e8 56 fc ff ff       	call   80106004 <create>
801063ae:	83 c4 10             	add    $0x10,%esp
801063b1:	89 45 f4             	mov    %eax,-0xc(%ebp)
801063b4:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801063b8:	75 0c                	jne    801063c6 <sys_mkdir+0x4b>
    end_op();
801063ba:	e8 6e d3 ff ff       	call   8010372d <end_op>
    return -1;
801063bf:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801063c4:	eb 18                	jmp    801063de <sys_mkdir+0x63>
  }
  iunlockput(ip);
801063c6:	83 ec 0c             	sub    $0xc,%esp
801063c9:	ff 75 f4             	pushl  -0xc(%ebp)
801063cc:	e8 0c b9 ff ff       	call   80101cdd <iunlockput>
801063d1:	83 c4 10             	add    $0x10,%esp
  end_op();
801063d4:	e8 54 d3 ff ff       	call   8010372d <end_op>
  return 0;
801063d9:	b8 00 00 00 00       	mov    $0x0,%eax
}
801063de:	c9                   	leave  
801063df:	c3                   	ret    

801063e0 <sys_mknod>:

int
sys_mknod(void)
{
801063e0:	f3 0f 1e fb          	endbr32 
801063e4:	55                   	push   %ebp
801063e5:	89 e5                	mov    %esp,%ebp
801063e7:	83 ec 28             	sub    $0x28,%esp
  struct inode *ip;
  char *path;
  int len;
  int major, minor;
  
  begin_op();
801063ea:	e8 ae d2 ff ff       	call   8010369d <begin_op>
  if((len=argstr(0, &path)) < 0 ||
801063ef:	83 ec 08             	sub    $0x8,%esp
801063f2:	8d 45 ec             	lea    -0x14(%ebp),%eax
801063f5:	50                   	push   %eax
801063f6:	6a 00                	push   $0x0
801063f8:	e8 a6 f4 ff ff       	call   801058a3 <argstr>
801063fd:	83 c4 10             	add    $0x10,%esp
80106400:	89 45 f4             	mov    %eax,-0xc(%ebp)
80106403:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80106407:	78 4f                	js     80106458 <sys_mknod+0x78>
     argint(1, &major) < 0 ||
80106409:	83 ec 08             	sub    $0x8,%esp
8010640c:	8d 45 e8             	lea    -0x18(%ebp),%eax
8010640f:	50                   	push   %eax
80106410:	6a 01                	push   $0x1
80106412:	e8 ff f3 ff ff       	call   80105816 <argint>
80106417:	83 c4 10             	add    $0x10,%esp
  if((len=argstr(0, &path)) < 0 ||
8010641a:	85 c0                	test   %eax,%eax
8010641c:	78 3a                	js     80106458 <sys_mknod+0x78>
     argint(2, &minor) < 0 ||
8010641e:	83 ec 08             	sub    $0x8,%esp
80106421:	8d 45 e4             	lea    -0x1c(%ebp),%eax
80106424:	50                   	push   %eax
80106425:	6a 02                	push   $0x2
80106427:	e8 ea f3 ff ff       	call   80105816 <argint>
8010642c:	83 c4 10             	add    $0x10,%esp
     argint(1, &major) < 0 ||
8010642f:	85 c0                	test   %eax,%eax
80106431:	78 25                	js     80106458 <sys_mknod+0x78>
     (ip = create(path, T_DEV, major, minor)) == 0){
80106433:	8b 45 e4             	mov    -0x1c(%ebp),%eax
80106436:	0f bf c8             	movswl %ax,%ecx
80106439:	8b 45 e8             	mov    -0x18(%ebp),%eax
8010643c:	0f bf d0             	movswl %ax,%edx
8010643f:	8b 45 ec             	mov    -0x14(%ebp),%eax
80106442:	51                   	push   %ecx
80106443:	52                   	push   %edx
80106444:	6a 03                	push   $0x3
80106446:	50                   	push   %eax
80106447:	e8 b8 fb ff ff       	call   80106004 <create>
8010644c:	83 c4 10             	add    $0x10,%esp
8010644f:	89 45 f0             	mov    %eax,-0x10(%ebp)
     argint(2, &minor) < 0 ||
80106452:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80106456:	75 0c                	jne    80106464 <sys_mknod+0x84>
    end_op();
80106458:	e8 d0 d2 ff ff       	call   8010372d <end_op>
    return -1;
8010645d:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106462:	eb 18                	jmp    8010647c <sys_mknod+0x9c>
  }
  iunlockput(ip);
80106464:	83 ec 0c             	sub    $0xc,%esp
80106467:	ff 75 f0             	pushl  -0x10(%ebp)
8010646a:	e8 6e b8 ff ff       	call   80101cdd <iunlockput>
8010646f:	83 c4 10             	add    $0x10,%esp
  end_op();
80106472:	e8 b6 d2 ff ff       	call   8010372d <end_op>
  return 0;
80106477:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010647c:	c9                   	leave  
8010647d:	c3                   	ret    

8010647e <sys_chdir>:

int
sys_chdir(void)
{
8010647e:	f3 0f 1e fb          	endbr32 
80106482:	55                   	push   %ebp
80106483:	89 e5                	mov    %esp,%ebp
80106485:	83 ec 18             	sub    $0x18,%esp
  char *path;
  struct inode *ip;

  begin_op();
80106488:	e8 10 d2 ff ff       	call   8010369d <begin_op>
  if(argstr(0, &path) < 0 || (ip = namei(path)) == 0){
8010648d:	83 ec 08             	sub    $0x8,%esp
80106490:	8d 45 f0             	lea    -0x10(%ebp),%eax
80106493:	50                   	push   %eax
80106494:	6a 00                	push   $0x0
80106496:	e8 08 f4 ff ff       	call   801058a3 <argstr>
8010649b:	83 c4 10             	add    $0x10,%esp
8010649e:	85 c0                	test   %eax,%eax
801064a0:	78 18                	js     801064ba <sys_chdir+0x3c>
801064a2:	8b 45 f0             	mov    -0x10(%ebp),%eax
801064a5:	83 ec 0c             	sub    $0xc,%esp
801064a8:	50                   	push   %eax
801064a9:	e8 4c c1 ff ff       	call   801025fa <namei>
801064ae:	83 c4 10             	add    $0x10,%esp
801064b1:	89 45 f4             	mov    %eax,-0xc(%ebp)
801064b4:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801064b8:	75 0c                	jne    801064c6 <sys_chdir+0x48>
    end_op();
801064ba:	e8 6e d2 ff ff       	call   8010372d <end_op>
    return -1;
801064bf:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801064c4:	eb 6e                	jmp    80106534 <sys_chdir+0xb6>
  }
  ilock(ip);
801064c6:	83 ec 0c             	sub    $0xc,%esp
801064c9:	ff 75 f4             	pushl  -0xc(%ebp)
801064cc:	e8 40 b5 ff ff       	call   80101a11 <ilock>
801064d1:	83 c4 10             	add    $0x10,%esp
  if(ip->type != T_DIR){
801064d4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801064d7:	0f b7 40 10          	movzwl 0x10(%eax),%eax
801064db:	66 83 f8 01          	cmp    $0x1,%ax
801064df:	74 1a                	je     801064fb <sys_chdir+0x7d>
    iunlockput(ip);
801064e1:	83 ec 0c             	sub    $0xc,%esp
801064e4:	ff 75 f4             	pushl  -0xc(%ebp)
801064e7:	e8 f1 b7 ff ff       	call   80101cdd <iunlockput>
801064ec:	83 c4 10             	add    $0x10,%esp
    end_op();
801064ef:	e8 39 d2 ff ff       	call   8010372d <end_op>
    return -1;
801064f4:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801064f9:	eb 39                	jmp    80106534 <sys_chdir+0xb6>
  }
  iunlock(ip);
801064fb:	83 ec 0c             	sub    $0xc,%esp
801064fe:	ff 75 f4             	pushl  -0xc(%ebp)
80106501:	e8 6d b6 ff ff       	call   80101b73 <iunlock>
80106506:	83 c4 10             	add    $0x10,%esp
  iput(proc->cwd);
80106509:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
8010650f:	8b 40 68             	mov    0x68(%eax),%eax
80106512:	83 ec 0c             	sub    $0xc,%esp
80106515:	50                   	push   %eax
80106516:	e8 ce b6 ff ff       	call   80101be9 <iput>
8010651b:	83 c4 10             	add    $0x10,%esp
  end_op();
8010651e:	e8 0a d2 ff ff       	call   8010372d <end_op>
  proc->cwd = ip;
80106523:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106529:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010652c:	89 50 68             	mov    %edx,0x68(%eax)
  return 0;
8010652f:	b8 00 00 00 00       	mov    $0x0,%eax
}
80106534:	c9                   	leave  
80106535:	c3                   	ret    

80106536 <sys_exec>:

int
sys_exec(void)
{
80106536:	f3 0f 1e fb          	endbr32 
8010653a:	55                   	push   %ebp
8010653b:	89 e5                	mov    %esp,%ebp
8010653d:	81 ec 98 00 00 00    	sub    $0x98,%esp
  char *path, *argv[MAXARG];
  int i;
  uint uargv, uarg;

  if(argstr(0, &path) < 0 || argint(1, (int*)&uargv) < 0){
80106543:	83 ec 08             	sub    $0x8,%esp
80106546:	8d 45 f0             	lea    -0x10(%ebp),%eax
80106549:	50                   	push   %eax
8010654a:	6a 00                	push   $0x0
8010654c:	e8 52 f3 ff ff       	call   801058a3 <argstr>
80106551:	83 c4 10             	add    $0x10,%esp
80106554:	85 c0                	test   %eax,%eax
80106556:	78 18                	js     80106570 <sys_exec+0x3a>
80106558:	83 ec 08             	sub    $0x8,%esp
8010655b:	8d 85 6c ff ff ff    	lea    -0x94(%ebp),%eax
80106561:	50                   	push   %eax
80106562:	6a 01                	push   $0x1
80106564:	e8 ad f2 ff ff       	call   80105816 <argint>
80106569:	83 c4 10             	add    $0x10,%esp
8010656c:	85 c0                	test   %eax,%eax
8010656e:	79 0a                	jns    8010657a <sys_exec+0x44>
    return -1;
80106570:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106575:	e9 c6 00 00 00       	jmp    80106640 <sys_exec+0x10a>
  }
  memset(argv, 0, sizeof(argv));
8010657a:	83 ec 04             	sub    $0x4,%esp
8010657d:	68 80 00 00 00       	push   $0x80
80106582:	6a 00                	push   $0x0
80106584:	8d 85 70 ff ff ff    	lea    -0x90(%ebp),%eax
8010658a:	50                   	push   %eax
8010658b:	e8 39 ef ff ff       	call   801054c9 <memset>
80106590:	83 c4 10             	add    $0x10,%esp
  for(i=0;; i++){
80106593:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
    if(i >= NELEM(argv))
8010659a:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010659d:	83 f8 1f             	cmp    $0x1f,%eax
801065a0:	76 0a                	jbe    801065ac <sys_exec+0x76>
      return -1;
801065a2:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801065a7:	e9 94 00 00 00       	jmp    80106640 <sys_exec+0x10a>
    if(fetchint(uargv+4*i, (int*)&uarg) < 0)
801065ac:	8b 45 f4             	mov    -0xc(%ebp),%eax
801065af:	c1 e0 02             	shl    $0x2,%eax
801065b2:	89 c2                	mov    %eax,%edx
801065b4:	8b 85 6c ff ff ff    	mov    -0x94(%ebp),%eax
801065ba:	01 c2                	add    %eax,%edx
801065bc:	83 ec 08             	sub    $0x8,%esp
801065bf:	8d 85 68 ff ff ff    	lea    -0x98(%ebp),%eax
801065c5:	50                   	push   %eax
801065c6:	52                   	push   %edx
801065c7:	e8 a6 f1 ff ff       	call   80105772 <fetchint>
801065cc:	83 c4 10             	add    $0x10,%esp
801065cf:	85 c0                	test   %eax,%eax
801065d1:	79 07                	jns    801065da <sys_exec+0xa4>
      return -1;
801065d3:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801065d8:	eb 66                	jmp    80106640 <sys_exec+0x10a>
    if(uarg == 0){
801065da:	8b 85 68 ff ff ff    	mov    -0x98(%ebp),%eax
801065e0:	85 c0                	test   %eax,%eax
801065e2:	75 27                	jne    8010660b <sys_exec+0xd5>
      argv[i] = 0;
801065e4:	8b 45 f4             	mov    -0xc(%ebp),%eax
801065e7:	c7 84 85 70 ff ff ff 	movl   $0x0,-0x90(%ebp,%eax,4)
801065ee:	00 00 00 00 
      break;
801065f2:	90                   	nop
    }
    if(fetchstr(uarg, &argv[i]) < 0)
      return -1;
  }
  return exec(path, argv);
801065f3:	8b 45 f0             	mov    -0x10(%ebp),%eax
801065f6:	83 ec 08             	sub    $0x8,%esp
801065f9:	8d 95 70 ff ff ff    	lea    -0x90(%ebp),%edx
801065ff:	52                   	push   %edx
80106600:	50                   	push   %eax
80106601:	e8 ce a5 ff ff       	call   80100bd4 <exec>
80106606:	83 c4 10             	add    $0x10,%esp
80106609:	eb 35                	jmp    80106640 <sys_exec+0x10a>
    if(fetchstr(uarg, &argv[i]) < 0)
8010660b:	8d 85 70 ff ff ff    	lea    -0x90(%ebp),%eax
80106611:	8b 55 f4             	mov    -0xc(%ebp),%edx
80106614:	c1 e2 02             	shl    $0x2,%edx
80106617:	01 c2                	add    %eax,%edx
80106619:	8b 85 68 ff ff ff    	mov    -0x98(%ebp),%eax
8010661f:	83 ec 08             	sub    $0x8,%esp
80106622:	52                   	push   %edx
80106623:	50                   	push   %eax
80106624:	e8 87 f1 ff ff       	call   801057b0 <fetchstr>
80106629:	83 c4 10             	add    $0x10,%esp
8010662c:	85 c0                	test   %eax,%eax
8010662e:	79 07                	jns    80106637 <sys_exec+0x101>
      return -1;
80106630:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106635:	eb 09                	jmp    80106640 <sys_exec+0x10a>
  for(i=0;; i++){
80106637:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
    if(i >= NELEM(argv))
8010663b:	e9 5a ff ff ff       	jmp    8010659a <sys_exec+0x64>
}
80106640:	c9                   	leave  
80106641:	c3                   	ret    

80106642 <sys_pipe>:

int
sys_pipe(void)
{
80106642:	f3 0f 1e fb          	endbr32 
80106646:	55                   	push   %ebp
80106647:	89 e5                	mov    %esp,%ebp
80106649:	83 ec 28             	sub    $0x28,%esp
  int *fd;
  struct file *rf, *wf;
  int fd0, fd1;

  if(argptr(0, (void*)&fd, 2*sizeof(fd[0])) < 0)
8010664c:	83 ec 04             	sub    $0x4,%esp
8010664f:	6a 08                	push   $0x8
80106651:	8d 45 ec             	lea    -0x14(%ebp),%eax
80106654:	50                   	push   %eax
80106655:	6a 00                	push   $0x0
80106657:	e8 e6 f1 ff ff       	call   80105842 <argptr>
8010665c:	83 c4 10             	add    $0x10,%esp
8010665f:	85 c0                	test   %eax,%eax
80106661:	79 0a                	jns    8010666d <sys_pipe+0x2b>
    return -1;
80106663:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106668:	e9 af 00 00 00       	jmp    8010671c <sys_pipe+0xda>
  if(pipealloc(&rf, &wf) < 0)
8010666d:	83 ec 08             	sub    $0x8,%esp
80106670:	8d 45 e4             	lea    -0x1c(%ebp),%eax
80106673:	50                   	push   %eax
80106674:	8d 45 e8             	lea    -0x18(%ebp),%eax
80106677:	50                   	push   %eax
80106678:	e8 97 db ff ff       	call   80104214 <pipealloc>
8010667d:	83 c4 10             	add    $0x10,%esp
80106680:	85 c0                	test   %eax,%eax
80106682:	79 0a                	jns    8010668e <sys_pipe+0x4c>
    return -1;
80106684:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106689:	e9 8e 00 00 00       	jmp    8010671c <sys_pipe+0xda>
  fd0 = -1;
8010668e:	c7 45 f4 ff ff ff ff 	movl   $0xffffffff,-0xc(%ebp)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
80106695:	8b 45 e8             	mov    -0x18(%ebp),%eax
80106698:	83 ec 0c             	sub    $0xc,%esp
8010669b:	50                   	push   %eax
8010669c:	e8 39 f3 ff ff       	call   801059da <fdalloc>
801066a1:	83 c4 10             	add    $0x10,%esp
801066a4:	89 45 f4             	mov    %eax,-0xc(%ebp)
801066a7:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801066ab:	78 18                	js     801066c5 <sys_pipe+0x83>
801066ad:	8b 45 e4             	mov    -0x1c(%ebp),%eax
801066b0:	83 ec 0c             	sub    $0xc,%esp
801066b3:	50                   	push   %eax
801066b4:	e8 21 f3 ff ff       	call   801059da <fdalloc>
801066b9:	83 c4 10             	add    $0x10,%esp
801066bc:	89 45 f0             	mov    %eax,-0x10(%ebp)
801066bf:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
801066c3:	79 3f                	jns    80106704 <sys_pipe+0xc2>
    if(fd0 >= 0)
801066c5:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
801066c9:	78 14                	js     801066df <sys_pipe+0x9d>
      proc->ofile[fd0] = 0;
801066cb:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801066d1:	8b 55 f4             	mov    -0xc(%ebp),%edx
801066d4:	83 c2 08             	add    $0x8,%edx
801066d7:	c7 44 90 08 00 00 00 	movl   $0x0,0x8(%eax,%edx,4)
801066de:	00 
    fileclose(rf);
801066df:	8b 45 e8             	mov    -0x18(%ebp),%eax
801066e2:	83 ec 0c             	sub    $0xc,%esp
801066e5:	50                   	push   %eax
801066e6:	e8 d9 a9 ff ff       	call   801010c4 <fileclose>
801066eb:	83 c4 10             	add    $0x10,%esp
    fileclose(wf);
801066ee:	8b 45 e4             	mov    -0x1c(%ebp),%eax
801066f1:	83 ec 0c             	sub    $0xc,%esp
801066f4:	50                   	push   %eax
801066f5:	e8 ca a9 ff ff       	call   801010c4 <fileclose>
801066fa:	83 c4 10             	add    $0x10,%esp
    return -1;
801066fd:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106702:	eb 18                	jmp    8010671c <sys_pipe+0xda>
  }
  fd[0] = fd0;
80106704:	8b 45 ec             	mov    -0x14(%ebp),%eax
80106707:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010670a:	89 10                	mov    %edx,(%eax)
  fd[1] = fd1;
8010670c:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010670f:	8d 50 04             	lea    0x4(%eax),%edx
80106712:	8b 45 f0             	mov    -0x10(%ebp),%eax
80106715:	89 02                	mov    %eax,(%edx)
  return 0;
80106717:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010671c:	c9                   	leave  
8010671d:	c3                   	ret    

8010671e <sys_fork>:
#include "mmu.h"
#include "proc.h"

int
sys_fork(void)
{
8010671e:	f3 0f 1e fb          	endbr32 
80106722:	55                   	push   %ebp
80106723:	89 e5                	mov    %esp,%ebp
80106725:	83 ec 08             	sub    $0x8,%esp
  return fork();
80106728:	e8 02 e2 ff ff       	call   8010492f <fork>
}
8010672d:	c9                   	leave  
8010672e:	c3                   	ret    

8010672f <sys_exit>:

int
sys_exit(void)
{
8010672f:	f3 0f 1e fb          	endbr32 
80106733:	55                   	push   %ebp
80106734:	89 e5                	mov    %esp,%ebp
80106736:	83 ec 08             	sub    $0x8,%esp
  exit();
80106739:	e8 82 e3 ff ff       	call   80104ac0 <exit>
  return 0;  // not reached
8010673e:	b8 00 00 00 00       	mov    $0x0,%eax
}
80106743:	c9                   	leave  
80106744:	c3                   	ret    

80106745 <sys_wait>:

int
sys_wait(void)
{
80106745:	f3 0f 1e fb          	endbr32 
80106749:	55                   	push   %ebp
8010674a:	89 e5                	mov    %esp,%ebp
8010674c:	83 ec 08             	sub    $0x8,%esp
  return wait();
8010674f:	e8 a8 e4 ff ff       	call   80104bfc <wait>
}
80106754:	c9                   	leave  
80106755:	c3                   	ret    

80106756 <sys_kill>:

int
sys_kill(void)
{
80106756:	f3 0f 1e fb          	endbr32 
8010675a:	55                   	push   %ebp
8010675b:	89 e5                	mov    %esp,%ebp
8010675d:	83 ec 18             	sub    $0x18,%esp
  int pid;

  if(argint(0, &pid) < 0)
80106760:	83 ec 08             	sub    $0x8,%esp
80106763:	8d 45 f4             	lea    -0xc(%ebp),%eax
80106766:	50                   	push   %eax
80106767:	6a 00                	push   $0x0
80106769:	e8 a8 f0 ff ff       	call   80105816 <argint>
8010676e:	83 c4 10             	add    $0x10,%esp
80106771:	85 c0                	test   %eax,%eax
80106773:	79 07                	jns    8010677c <sys_kill+0x26>
    return -1;
80106775:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
8010677a:	eb 0f                	jmp    8010678b <sys_kill+0x35>
  return kill(pid);
8010677c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010677f:	83 ec 0c             	sub    $0xc,%esp
80106782:	50                   	push   %eax
80106783:	e8 e1 e8 ff ff       	call   80105069 <kill>
80106788:	83 c4 10             	add    $0x10,%esp
}
8010678b:	c9                   	leave  
8010678c:	c3                   	ret    

8010678d <sys_getpid>:

int
sys_getpid(void)
{
8010678d:	f3 0f 1e fb          	endbr32 
80106791:	55                   	push   %ebp
80106792:	89 e5                	mov    %esp,%ebp
  return proc->pid;
80106794:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
8010679a:	8b 40 10             	mov    0x10(%eax),%eax
}
8010679d:	5d                   	pop    %ebp
8010679e:	c3                   	ret    

8010679f <sys_sbrk>:

int
sys_sbrk(void)
{
8010679f:	f3 0f 1e fb          	endbr32 
801067a3:	55                   	push   %ebp
801067a4:	89 e5                	mov    %esp,%ebp
801067a6:	83 ec 18             	sub    $0x18,%esp
  int addr;
  int n;

  if(argint(0, &n) < 0)
801067a9:	83 ec 08             	sub    $0x8,%esp
801067ac:	8d 45 f0             	lea    -0x10(%ebp),%eax
801067af:	50                   	push   %eax
801067b0:	6a 00                	push   $0x0
801067b2:	e8 5f f0 ff ff       	call   80105816 <argint>
801067b7:	83 c4 10             	add    $0x10,%esp
801067ba:	85 c0                	test   %eax,%eax
801067bc:	79 07                	jns    801067c5 <sys_sbrk+0x26>
    return -1;
801067be:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801067c3:	eb 28                	jmp    801067ed <sys_sbrk+0x4e>
  addr = proc->sz;
801067c5:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
801067cb:	8b 00                	mov    (%eax),%eax
801067cd:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(growproc(n) < 0)
801067d0:	8b 45 f0             	mov    -0x10(%ebp),%eax
801067d3:	83 ec 0c             	sub    $0xc,%esp
801067d6:	50                   	push   %eax
801067d7:	e8 ac e0 ff ff       	call   80104888 <growproc>
801067dc:	83 c4 10             	add    $0x10,%esp
801067df:	85 c0                	test   %eax,%eax
801067e1:	79 07                	jns    801067ea <sys_sbrk+0x4b>
    return -1;
801067e3:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801067e8:	eb 03                	jmp    801067ed <sys_sbrk+0x4e>
  return addr;
801067ea:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
801067ed:	c9                   	leave  
801067ee:	c3                   	ret    

801067ef <sys_sleep>:

int
sys_sleep(void)
{
801067ef:	f3 0f 1e fb          	endbr32 
801067f3:	55                   	push   %ebp
801067f4:	89 e5                	mov    %esp,%ebp
801067f6:	83 ec 18             	sub    $0x18,%esp
  int n;
  uint ticks0;
  
  if(argint(0, &n) < 0)
801067f9:	83 ec 08             	sub    $0x8,%esp
801067fc:	8d 45 f0             	lea    -0x10(%ebp),%eax
801067ff:	50                   	push   %eax
80106800:	6a 00                	push   $0x0
80106802:	e8 0f f0 ff ff       	call   80105816 <argint>
80106807:	83 c4 10             	add    $0x10,%esp
8010680a:	85 c0                	test   %eax,%eax
8010680c:	79 07                	jns    80106815 <sys_sleep+0x26>
    return -1;
8010680e:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106813:	eb 77                	jmp    8010688c <sys_sleep+0x9d>
  acquire(&tickslock);
80106815:	83 ec 0c             	sub    $0xc,%esp
80106818:	68 a0 48 11 80       	push   $0x801148a0
8010681d:	e8 2b ea ff ff       	call   8010524d <acquire>
80106822:	83 c4 10             	add    $0x10,%esp
  ticks0 = ticks;
80106825:	a1 e0 50 11 80       	mov    0x801150e0,%eax
8010682a:	89 45 f4             	mov    %eax,-0xc(%ebp)
  while(ticks - ticks0 < n){
8010682d:	eb 39                	jmp    80106868 <sys_sleep+0x79>
    if(proc->killed){
8010682f:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106835:	8b 40 24             	mov    0x24(%eax),%eax
80106838:	85 c0                	test   %eax,%eax
8010683a:	74 17                	je     80106853 <sys_sleep+0x64>
      release(&tickslock);
8010683c:	83 ec 0c             	sub    $0xc,%esp
8010683f:	68 a0 48 11 80       	push   $0x801148a0
80106844:	e8 6f ea ff ff       	call   801052b8 <release>
80106849:	83 c4 10             	add    $0x10,%esp
      return -1;
8010684c:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106851:	eb 39                	jmp    8010688c <sys_sleep+0x9d>
    }
    sleep(&ticks, &tickslock);
80106853:	83 ec 08             	sub    $0x8,%esp
80106856:	68 a0 48 11 80       	push   $0x801148a0
8010685b:	68 e0 50 11 80       	push   $0x801150e0
80106860:	e8 d5 e6 ff ff       	call   80104f3a <sleep>
80106865:	83 c4 10             	add    $0x10,%esp
  while(ticks - ticks0 < n){
80106868:	a1 e0 50 11 80       	mov    0x801150e0,%eax
8010686d:	2b 45 f4             	sub    -0xc(%ebp),%eax
80106870:	8b 55 f0             	mov    -0x10(%ebp),%edx
80106873:	39 d0                	cmp    %edx,%eax
80106875:	72 b8                	jb     8010682f <sys_sleep+0x40>
  }
  release(&tickslock);
80106877:	83 ec 0c             	sub    $0xc,%esp
8010687a:	68 a0 48 11 80       	push   $0x801148a0
8010687f:	e8 34 ea ff ff       	call   801052b8 <release>
80106884:	83 c4 10             	add    $0x10,%esp
  return 0;
80106887:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010688c:	c9                   	leave  
8010688d:	c3                   	ret    

8010688e <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
int
sys_uptime(void)
{
8010688e:	f3 0f 1e fb          	endbr32 
80106892:	55                   	push   %ebp
80106893:	89 e5                	mov    %esp,%ebp
80106895:	83 ec 18             	sub    $0x18,%esp
  uint xticks;
  
  acquire(&tickslock);
80106898:	83 ec 0c             	sub    $0xc,%esp
8010689b:	68 a0 48 11 80       	push   $0x801148a0
801068a0:	e8 a8 e9 ff ff       	call   8010524d <acquire>
801068a5:	83 c4 10             	add    $0x10,%esp
  xticks = ticks;
801068a8:	a1 e0 50 11 80       	mov    0x801150e0,%eax
801068ad:	89 45 f4             	mov    %eax,-0xc(%ebp)
  release(&tickslock);
801068b0:	83 ec 0c             	sub    $0xc,%esp
801068b3:	68 a0 48 11 80       	push   $0x801148a0
801068b8:	e8 fb e9 ff ff       	call   801052b8 <release>
801068bd:	83 c4 10             	add    $0x10,%esp
  return xticks;
801068c0:	8b 45 f4             	mov    -0xc(%ebp),%eax
}
801068c3:	c9                   	leave  
801068c4:	c3                   	ret    

801068c5 <outb>:
{
801068c5:	55                   	push   %ebp
801068c6:	89 e5                	mov    %esp,%ebp
801068c8:	83 ec 08             	sub    $0x8,%esp
801068cb:	8b 45 08             	mov    0x8(%ebp),%eax
801068ce:	8b 55 0c             	mov    0xc(%ebp),%edx
801068d1:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
801068d5:	89 d0                	mov    %edx,%eax
801068d7:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
801068da:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
801068de:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
801068e2:	ee                   	out    %al,(%dx)
}
801068e3:	90                   	nop
801068e4:	c9                   	leave  
801068e5:	c3                   	ret    

801068e6 <timerinit>:
#define TIMER_RATEGEN   0x04    // mode 2, rate generator
#define TIMER_16BIT     0x30    // r/w counter 16 bits, LSB first

void
timerinit(void)
{
801068e6:	f3 0f 1e fb          	endbr32 
801068ea:	55                   	push   %ebp
801068eb:	89 e5                	mov    %esp,%ebp
801068ed:	83 ec 08             	sub    $0x8,%esp
  // Interrupt 100 times/sec.
  outb(TIMER_MODE, TIMER_SEL0 | TIMER_RATEGEN | TIMER_16BIT);
801068f0:	6a 34                	push   $0x34
801068f2:	6a 43                	push   $0x43
801068f4:	e8 cc ff ff ff       	call   801068c5 <outb>
801068f9:	83 c4 08             	add    $0x8,%esp
  outb(IO_TIMER1, TIMER_DIV(100) % 256);
801068fc:	68 9c 00 00 00       	push   $0x9c
80106901:	6a 40                	push   $0x40
80106903:	e8 bd ff ff ff       	call   801068c5 <outb>
80106908:	83 c4 08             	add    $0x8,%esp
  outb(IO_TIMER1, TIMER_DIV(100) / 256);
8010690b:	6a 2e                	push   $0x2e
8010690d:	6a 40                	push   $0x40
8010690f:	e8 b1 ff ff ff       	call   801068c5 <outb>
80106914:	83 c4 08             	add    $0x8,%esp
  picenable(IRQ_TIMER);
80106917:	83 ec 0c             	sub    $0xc,%esp
8010691a:	6a 00                	push   $0x0
8010691c:	e8 d5 d7 ff ff       	call   801040f6 <picenable>
80106921:	83 c4 10             	add    $0x10,%esp
}
80106924:	90                   	nop
80106925:	c9                   	leave  
80106926:	c3                   	ret    

80106927 <alltraps>:

  # vectors.S sends all traps here.
.globl alltraps
alltraps:
  # Build trap frame.
  pushl %ds
80106927:	1e                   	push   %ds
  pushl %es
80106928:	06                   	push   %es
  pushl %fs
80106929:	0f a0                	push   %fs
  pushl %gs
8010692b:	0f a8                	push   %gs
  pushal
8010692d:	60                   	pusha  
  
  # Set up data and per-cpu segments.
  movw $(SEG_KDATA<<3), %ax
8010692e:	66 b8 10 00          	mov    $0x10,%ax
  movw %ax, %ds
80106932:	8e d8                	mov    %eax,%ds
  movw %ax, %es
80106934:	8e c0                	mov    %eax,%es
  movw $(SEG_KCPU<<3), %ax
80106936:	66 b8 18 00          	mov    $0x18,%ax
  movw %ax, %fs
8010693a:	8e e0                	mov    %eax,%fs
  movw %ax, %gs
8010693c:	8e e8                	mov    %eax,%gs

  # Call trap(tf), where tf=%esp
  pushl %esp
8010693e:	54                   	push   %esp
  call trap
8010693f:	e8 df 01 00 00       	call   80106b23 <trap>
  addl $4, %esp
80106944:	83 c4 04             	add    $0x4,%esp

80106947 <trapret>:

  # Return falls through to trapret...
.globl trapret
trapret:
  popal
80106947:	61                   	popa   
  popl %gs
80106948:	0f a9                	pop    %gs
  popl %fs
8010694a:	0f a1                	pop    %fs
  popl %es
8010694c:	07                   	pop    %es
  popl %ds
8010694d:	1f                   	pop    %ds
  addl $0x8, %esp  # trapno and errcode
8010694e:	83 c4 08             	add    $0x8,%esp
  iret
80106951:	cf                   	iret   

80106952 <lidt>:
{
80106952:	55                   	push   %ebp
80106953:	89 e5                	mov    %esp,%ebp
80106955:	83 ec 10             	sub    $0x10,%esp
  pd[0] = size-1;
80106958:	8b 45 0c             	mov    0xc(%ebp),%eax
8010695b:	83 e8 01             	sub    $0x1,%eax
8010695e:	66 89 45 fa          	mov    %ax,-0x6(%ebp)
  pd[1] = (uint)p;
80106962:	8b 45 08             	mov    0x8(%ebp),%eax
80106965:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  pd[2] = (uint)p >> 16;
80106969:	8b 45 08             	mov    0x8(%ebp),%eax
8010696c:	c1 e8 10             	shr    $0x10,%eax
8010696f:	66 89 45 fe          	mov    %ax,-0x2(%ebp)
  asm volatile("lidt (%0)" : : "r" (pd));
80106973:	8d 45 fa             	lea    -0x6(%ebp),%eax
80106976:	0f 01 18             	lidtl  (%eax)
}
80106979:	90                   	nop
8010697a:	c9                   	leave  
8010697b:	c3                   	ret    

8010697c <rcr2>:
{
8010697c:	55                   	push   %ebp
8010697d:	89 e5                	mov    %esp,%ebp
8010697f:	83 ec 10             	sub    $0x10,%esp
  asm volatile("movl %%cr2,%0" : "=r" (val));
80106982:	0f 20 d0             	mov    %cr2,%eax
80106985:	89 45 fc             	mov    %eax,-0x4(%ebp)
  return val;
80106988:	8b 45 fc             	mov    -0x4(%ebp),%eax
}
8010698b:	c9                   	leave  
8010698c:	c3                   	ret    

8010698d <tvinit>:
struct spinlock tickslock;
uint ticks;

void
tvinit(void)
{
8010698d:	f3 0f 1e fb          	endbr32 
80106991:	55                   	push   %ebp
80106992:	89 e5                	mov    %esp,%ebp
80106994:	83 ec 18             	sub    $0x18,%esp
  int i;

  for(i = 0; i < 256; i++)
80106997:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
8010699e:	e9 c3 00 00 00       	jmp    80106a66 <tvinit+0xd9>
    SETGATE(idt[i], 0, SEG_KCODE<<3, vectors[i], 0);
801069a3:	8b 45 f4             	mov    -0xc(%ebp),%eax
801069a6:	8b 04 85 98 b0 10 80 	mov    -0x7fef4f68(,%eax,4),%eax
801069ad:	89 c2                	mov    %eax,%edx
801069af:	8b 45 f4             	mov    -0xc(%ebp),%eax
801069b2:	66 89 14 c5 e0 48 11 	mov    %dx,-0x7feeb720(,%eax,8)
801069b9:	80 
801069ba:	8b 45 f4             	mov    -0xc(%ebp),%eax
801069bd:	66 c7 04 c5 e2 48 11 	movw   $0x8,-0x7feeb71e(,%eax,8)
801069c4:	80 08 00 
801069c7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801069ca:	0f b6 14 c5 e4 48 11 	movzbl -0x7feeb71c(,%eax,8),%edx
801069d1:	80 
801069d2:	83 e2 e0             	and    $0xffffffe0,%edx
801069d5:	88 14 c5 e4 48 11 80 	mov    %dl,-0x7feeb71c(,%eax,8)
801069dc:	8b 45 f4             	mov    -0xc(%ebp),%eax
801069df:	0f b6 14 c5 e4 48 11 	movzbl -0x7feeb71c(,%eax,8),%edx
801069e6:	80 
801069e7:	83 e2 1f             	and    $0x1f,%edx
801069ea:	88 14 c5 e4 48 11 80 	mov    %dl,-0x7feeb71c(,%eax,8)
801069f1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801069f4:	0f b6 14 c5 e5 48 11 	movzbl -0x7feeb71b(,%eax,8),%edx
801069fb:	80 
801069fc:	83 e2 f0             	and    $0xfffffff0,%edx
801069ff:	83 ca 0e             	or     $0xe,%edx
80106a02:	88 14 c5 e5 48 11 80 	mov    %dl,-0x7feeb71b(,%eax,8)
80106a09:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106a0c:	0f b6 14 c5 e5 48 11 	movzbl -0x7feeb71b(,%eax,8),%edx
80106a13:	80 
80106a14:	83 e2 ef             	and    $0xffffffef,%edx
80106a17:	88 14 c5 e5 48 11 80 	mov    %dl,-0x7feeb71b(,%eax,8)
80106a1e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106a21:	0f b6 14 c5 e5 48 11 	movzbl -0x7feeb71b(,%eax,8),%edx
80106a28:	80 
80106a29:	83 e2 9f             	and    $0xffffff9f,%edx
80106a2c:	88 14 c5 e5 48 11 80 	mov    %dl,-0x7feeb71b(,%eax,8)
80106a33:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106a36:	0f b6 14 c5 e5 48 11 	movzbl -0x7feeb71b(,%eax,8),%edx
80106a3d:	80 
80106a3e:	83 ca 80             	or     $0xffffff80,%edx
80106a41:	88 14 c5 e5 48 11 80 	mov    %dl,-0x7feeb71b(,%eax,8)
80106a48:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106a4b:	8b 04 85 98 b0 10 80 	mov    -0x7fef4f68(,%eax,4),%eax
80106a52:	c1 e8 10             	shr    $0x10,%eax
80106a55:	89 c2                	mov    %eax,%edx
80106a57:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106a5a:	66 89 14 c5 e6 48 11 	mov    %dx,-0x7feeb71a(,%eax,8)
80106a61:	80 
  for(i = 0; i < 256; i++)
80106a62:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80106a66:	81 7d f4 ff 00 00 00 	cmpl   $0xff,-0xc(%ebp)
80106a6d:	0f 8e 30 ff ff ff    	jle    801069a3 <tvinit+0x16>
  SETGATE(idt[T_SYSCALL], 1, SEG_KCODE<<3, vectors[T_SYSCALL], DPL_USER);
80106a73:	a1 98 b1 10 80       	mov    0x8010b198,%eax
80106a78:	66 a3 e0 4a 11 80    	mov    %ax,0x80114ae0
80106a7e:	66 c7 05 e2 4a 11 80 	movw   $0x8,0x80114ae2
80106a85:	08 00 
80106a87:	0f b6 05 e4 4a 11 80 	movzbl 0x80114ae4,%eax
80106a8e:	83 e0 e0             	and    $0xffffffe0,%eax
80106a91:	a2 e4 4a 11 80       	mov    %al,0x80114ae4
80106a96:	0f b6 05 e4 4a 11 80 	movzbl 0x80114ae4,%eax
80106a9d:	83 e0 1f             	and    $0x1f,%eax
80106aa0:	a2 e4 4a 11 80       	mov    %al,0x80114ae4
80106aa5:	0f b6 05 e5 4a 11 80 	movzbl 0x80114ae5,%eax
80106aac:	83 c8 0f             	or     $0xf,%eax
80106aaf:	a2 e5 4a 11 80       	mov    %al,0x80114ae5
80106ab4:	0f b6 05 e5 4a 11 80 	movzbl 0x80114ae5,%eax
80106abb:	83 e0 ef             	and    $0xffffffef,%eax
80106abe:	a2 e5 4a 11 80       	mov    %al,0x80114ae5
80106ac3:	0f b6 05 e5 4a 11 80 	movzbl 0x80114ae5,%eax
80106aca:	83 c8 60             	or     $0x60,%eax
80106acd:	a2 e5 4a 11 80       	mov    %al,0x80114ae5
80106ad2:	0f b6 05 e5 4a 11 80 	movzbl 0x80114ae5,%eax
80106ad9:	83 c8 80             	or     $0xffffff80,%eax
80106adc:	a2 e5 4a 11 80       	mov    %al,0x80114ae5
80106ae1:	a1 98 b1 10 80       	mov    0x8010b198,%eax
80106ae6:	c1 e8 10             	shr    $0x10,%eax
80106ae9:	66 a3 e6 4a 11 80    	mov    %ax,0x80114ae6
  
  initlock(&tickslock, "time");
80106aef:	83 ec 08             	sub    $0x8,%esp
80106af2:	68 70 8d 10 80       	push   $0x80108d70
80106af7:	68 a0 48 11 80       	push   $0x801148a0
80106afc:	e8 26 e7 ff ff       	call   80105227 <initlock>
80106b01:	83 c4 10             	add    $0x10,%esp
}
80106b04:	90                   	nop
80106b05:	c9                   	leave  
80106b06:	c3                   	ret    

80106b07 <idtinit>:

void
idtinit(void)
{
80106b07:	f3 0f 1e fb          	endbr32 
80106b0b:	55                   	push   %ebp
80106b0c:	89 e5                	mov    %esp,%ebp
  lidt(idt, sizeof(idt));
80106b0e:	68 00 08 00 00       	push   $0x800
80106b13:	68 e0 48 11 80       	push   $0x801148e0
80106b18:	e8 35 fe ff ff       	call   80106952 <lidt>
80106b1d:	83 c4 08             	add    $0x8,%esp
}
80106b20:	90                   	nop
80106b21:	c9                   	leave  
80106b22:	c3                   	ret    

80106b23 <trap>:

//PAGEBREAK: 41
void
trap(struct trapframe *tf)
{
80106b23:	f3 0f 1e fb          	endbr32 
80106b27:	55                   	push   %ebp
80106b28:	89 e5                	mov    %esp,%ebp
80106b2a:	57                   	push   %edi
80106b2b:	56                   	push   %esi
80106b2c:	53                   	push   %ebx
80106b2d:	83 ec 1c             	sub    $0x1c,%esp
  if(tf->trapno == T_SYSCALL){
80106b30:	8b 45 08             	mov    0x8(%ebp),%eax
80106b33:	8b 40 30             	mov    0x30(%eax),%eax
80106b36:	83 f8 40             	cmp    $0x40,%eax
80106b39:	75 3e                	jne    80106b79 <trap+0x56>
    if(proc->killed)
80106b3b:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106b41:	8b 40 24             	mov    0x24(%eax),%eax
80106b44:	85 c0                	test   %eax,%eax
80106b46:	74 05                	je     80106b4d <trap+0x2a>
      exit();
80106b48:	e8 73 df ff ff       	call   80104ac0 <exit>
    proc->tf = tf;
80106b4d:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106b53:	8b 55 08             	mov    0x8(%ebp),%edx
80106b56:	89 50 18             	mov    %edx,0x18(%eax)
    syscall();
80106b59:	e8 7a ed ff ff       	call   801058d8 <syscall>
    if(proc->killed)
80106b5e:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106b64:	8b 40 24             	mov    0x24(%eax),%eax
80106b67:	85 c0                	test   %eax,%eax
80106b69:	0f 84 1d 02 00 00    	je     80106d8c <trap+0x269>
      exit();
80106b6f:	e8 4c df ff ff       	call   80104ac0 <exit>
    return;
80106b74:	e9 13 02 00 00       	jmp    80106d8c <trap+0x269>
  }

  switch(tf->trapno){
80106b79:	8b 45 08             	mov    0x8(%ebp),%eax
80106b7c:	8b 40 30             	mov    0x30(%eax),%eax
80106b7f:	83 e8 20             	sub    $0x20,%eax
80106b82:	83 f8 1f             	cmp    $0x1f,%eax
80106b85:	0f 87 c1 00 00 00    	ja     80106c4c <trap+0x129>
80106b8b:	8b 04 85 18 8e 10 80 	mov    -0x7fef71e8(,%eax,4),%eax
80106b92:	3e ff e0             	notrack jmp *%eax
  case T_IRQ0 + IRQ_TIMER:
    if(cpu->id == 0){
80106b95:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80106b9b:	0f b6 00             	movzbl (%eax),%eax
80106b9e:	84 c0                	test   %al,%al
80106ba0:	75 3d                	jne    80106bdf <trap+0xbc>
      acquire(&tickslock);
80106ba2:	83 ec 0c             	sub    $0xc,%esp
80106ba5:	68 a0 48 11 80       	push   $0x801148a0
80106baa:	e8 9e e6 ff ff       	call   8010524d <acquire>
80106baf:	83 c4 10             	add    $0x10,%esp
      ticks++;
80106bb2:	a1 e0 50 11 80       	mov    0x801150e0,%eax
80106bb7:	83 c0 01             	add    $0x1,%eax
80106bba:	a3 e0 50 11 80       	mov    %eax,0x801150e0
      wakeup(&ticks);
80106bbf:	83 ec 0c             	sub    $0xc,%esp
80106bc2:	68 e0 50 11 80       	push   $0x801150e0
80106bc7:	e8 62 e4 ff ff       	call   8010502e <wakeup>
80106bcc:	83 c4 10             	add    $0x10,%esp
      release(&tickslock);
80106bcf:	83 ec 0c             	sub    $0xc,%esp
80106bd2:	68 a0 48 11 80       	push   $0x801148a0
80106bd7:	e8 dc e6 ff ff       	call   801052b8 <release>
80106bdc:	83 c4 10             	add    $0x10,%esp
    }
    lapiceoi();
80106bdf:	e8 6d c5 ff ff       	call   80103151 <lapiceoi>
    break;
80106be4:	e9 1d 01 00 00       	jmp    80106d06 <trap+0x1e3>
  case T_IRQ0 + IRQ_IDE:
    ideintr();
80106be9:	e8 32 bd ff ff       	call   80102920 <ideintr>
    lapiceoi();
80106bee:	e8 5e c5 ff ff       	call   80103151 <lapiceoi>
    break;
80106bf3:	e9 0e 01 00 00       	jmp    80106d06 <trap+0x1e3>
  case T_IRQ0 + IRQ_IDE+1:
    // Bochs generates spurious IDE1 interrupts.
    break;
  case T_IRQ0 + IRQ_KBD:
    kbdintr();
80106bf8:	e8 43 c3 ff ff       	call   80102f40 <kbdintr>
    lapiceoi();
80106bfd:	e8 4f c5 ff ff       	call   80103151 <lapiceoi>
    break;
80106c02:	e9 ff 00 00 00       	jmp    80106d06 <trap+0x1e3>
  case T_IRQ0 + IRQ_COM1:
    uartintr();
80106c07:	e8 6f 03 00 00       	call   80106f7b <uartintr>
    lapiceoi();
80106c0c:	e8 40 c5 ff ff       	call   80103151 <lapiceoi>
    break;
80106c11:	e9 f0 00 00 00       	jmp    80106d06 <trap+0x1e3>
  case T_IRQ0 + 7:
  case T_IRQ0 + IRQ_SPURIOUS:
    cprintf("cpu%d: spurious interrupt at %x:%x\n",
80106c16:	8b 45 08             	mov    0x8(%ebp),%eax
80106c19:	8b 48 38             	mov    0x38(%eax),%ecx
            cpu->id, tf->cs, tf->eip);
80106c1c:	8b 45 08             	mov    0x8(%ebp),%eax
80106c1f:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
    cprintf("cpu%d: spurious interrupt at %x:%x\n",
80106c23:	0f b7 d0             	movzwl %ax,%edx
            cpu->id, tf->cs, tf->eip);
80106c26:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80106c2c:	0f b6 00             	movzbl (%eax),%eax
    cprintf("cpu%d: spurious interrupt at %x:%x\n",
80106c2f:	0f b6 c0             	movzbl %al,%eax
80106c32:	51                   	push   %ecx
80106c33:	52                   	push   %edx
80106c34:	50                   	push   %eax
80106c35:	68 78 8d 10 80       	push   $0x80108d78
80106c3a:	e8 9f 97 ff ff       	call   801003de <cprintf>
80106c3f:	83 c4 10             	add    $0x10,%esp
    lapiceoi();
80106c42:	e8 0a c5 ff ff       	call   80103151 <lapiceoi>
    break;
80106c47:	e9 ba 00 00 00       	jmp    80106d06 <trap+0x1e3>
   
  //PAGEBREAK: 13
  default:
    if(proc == 0 || (tf->cs&3) == 0){
80106c4c:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106c52:	85 c0                	test   %eax,%eax
80106c54:	74 11                	je     80106c67 <trap+0x144>
80106c56:	8b 45 08             	mov    0x8(%ebp),%eax
80106c59:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
80106c5d:	0f b7 c0             	movzwl %ax,%eax
80106c60:	83 e0 03             	and    $0x3,%eax
80106c63:	85 c0                	test   %eax,%eax
80106c65:	75 3f                	jne    80106ca6 <trap+0x183>
      // In kernel, it must be our mistake.
      cprintf("unexpected trap %d from cpu %d eip %x (cr2=0x%x)\n",
80106c67:	e8 10 fd ff ff       	call   8010697c <rcr2>
80106c6c:	8b 55 08             	mov    0x8(%ebp),%edx
80106c6f:	8b 5a 38             	mov    0x38(%edx),%ebx
              tf->trapno, cpu->id, tf->eip, rcr2());
80106c72:	65 8b 15 00 00 00 00 	mov    %gs:0x0,%edx
80106c79:	0f b6 12             	movzbl (%edx),%edx
      cprintf("unexpected trap %d from cpu %d eip %x (cr2=0x%x)\n",
80106c7c:	0f b6 ca             	movzbl %dl,%ecx
80106c7f:	8b 55 08             	mov    0x8(%ebp),%edx
80106c82:	8b 52 30             	mov    0x30(%edx),%edx
80106c85:	83 ec 0c             	sub    $0xc,%esp
80106c88:	50                   	push   %eax
80106c89:	53                   	push   %ebx
80106c8a:	51                   	push   %ecx
80106c8b:	52                   	push   %edx
80106c8c:	68 9c 8d 10 80       	push   $0x80108d9c
80106c91:	e8 48 97 ff ff       	call   801003de <cprintf>
80106c96:	83 c4 20             	add    $0x20,%esp
      panic("trap");
80106c99:	83 ec 0c             	sub    $0xc,%esp
80106c9c:	68 ce 8d 10 80       	push   $0x80108dce
80106ca1:	e8 f1 98 ff ff       	call   80100597 <panic>
    }
    // In user space, assume process misbehaved.
    cprintf("pid %d %s: trap %d err %d on cpu %d "
80106ca6:	e8 d1 fc ff ff       	call   8010697c <rcr2>
80106cab:	89 c2                	mov    %eax,%edx
80106cad:	8b 45 08             	mov    0x8(%ebp),%eax
80106cb0:	8b 78 38             	mov    0x38(%eax),%edi
            "eip 0x%x addr 0x%x--kill proc\n",
            proc->pid, proc->name, tf->trapno, tf->err, cpu->id, tf->eip, 
80106cb3:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80106cb9:	0f b6 00             	movzbl (%eax),%eax
    cprintf("pid %d %s: trap %d err %d on cpu %d "
80106cbc:	0f b6 f0             	movzbl %al,%esi
80106cbf:	8b 45 08             	mov    0x8(%ebp),%eax
80106cc2:	8b 58 34             	mov    0x34(%eax),%ebx
80106cc5:	8b 45 08             	mov    0x8(%ebp),%eax
80106cc8:	8b 48 30             	mov    0x30(%eax),%ecx
            proc->pid, proc->name, tf->trapno, tf->err, cpu->id, tf->eip, 
80106ccb:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106cd1:	83 c0 6c             	add    $0x6c,%eax
80106cd4:	89 45 e4             	mov    %eax,-0x1c(%ebp)
80106cd7:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
    cprintf("pid %d %s: trap %d err %d on cpu %d "
80106cdd:	8b 40 10             	mov    0x10(%eax),%eax
80106ce0:	52                   	push   %edx
80106ce1:	57                   	push   %edi
80106ce2:	56                   	push   %esi
80106ce3:	53                   	push   %ebx
80106ce4:	51                   	push   %ecx
80106ce5:	ff 75 e4             	pushl  -0x1c(%ebp)
80106ce8:	50                   	push   %eax
80106ce9:	68 d4 8d 10 80       	push   $0x80108dd4
80106cee:	e8 eb 96 ff ff       	call   801003de <cprintf>
80106cf3:	83 c4 20             	add    $0x20,%esp
            rcr2());
    proc->killed = 1;
80106cf6:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106cfc:	c7 40 24 01 00 00 00 	movl   $0x1,0x24(%eax)
80106d03:	eb 01                	jmp    80106d06 <trap+0x1e3>
    break;
80106d05:	90                   	nop
  }

  // Force process exit if it has been killed and is in user space.
  // (If it is still executing in the kernel, let it keep running 
  // until it gets to the regular system call return.)
  if(proc && proc->killed && (tf->cs&3) == DPL_USER)
80106d06:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106d0c:	85 c0                	test   %eax,%eax
80106d0e:	74 24                	je     80106d34 <trap+0x211>
80106d10:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106d16:	8b 40 24             	mov    0x24(%eax),%eax
80106d19:	85 c0                	test   %eax,%eax
80106d1b:	74 17                	je     80106d34 <trap+0x211>
80106d1d:	8b 45 08             	mov    0x8(%ebp),%eax
80106d20:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
80106d24:	0f b7 c0             	movzwl %ax,%eax
80106d27:	83 e0 03             	and    $0x3,%eax
80106d2a:	83 f8 03             	cmp    $0x3,%eax
80106d2d:	75 05                	jne    80106d34 <trap+0x211>
    exit();
80106d2f:	e8 8c dd ff ff       	call   80104ac0 <exit>

  // Force process to give up CPU on clock tick.
  // If interrupts were on while locks held, would need to check nlock.
  if(proc && proc->state == RUNNING && tf->trapno == T_IRQ0+IRQ_TIMER)
80106d34:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106d3a:	85 c0                	test   %eax,%eax
80106d3c:	74 1e                	je     80106d5c <trap+0x239>
80106d3e:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106d44:	8b 40 0c             	mov    0xc(%eax),%eax
80106d47:	83 f8 04             	cmp    $0x4,%eax
80106d4a:	75 10                	jne    80106d5c <trap+0x239>
80106d4c:	8b 45 08             	mov    0x8(%ebp),%eax
80106d4f:	8b 40 30             	mov    0x30(%eax),%eax
80106d52:	83 f8 20             	cmp    $0x20,%eax
80106d55:	75 05                	jne    80106d5c <trap+0x239>
    yield();
80106d57:	e8 55 e1 ff ff       	call   80104eb1 <yield>

  // Check if the process has been killed since we yielded
  if(proc && proc->killed && (tf->cs&3) == DPL_USER)
80106d5c:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106d62:	85 c0                	test   %eax,%eax
80106d64:	74 27                	je     80106d8d <trap+0x26a>
80106d66:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80106d6c:	8b 40 24             	mov    0x24(%eax),%eax
80106d6f:	85 c0                	test   %eax,%eax
80106d71:	74 1a                	je     80106d8d <trap+0x26a>
80106d73:	8b 45 08             	mov    0x8(%ebp),%eax
80106d76:	0f b7 40 3c          	movzwl 0x3c(%eax),%eax
80106d7a:	0f b7 c0             	movzwl %ax,%eax
80106d7d:	83 e0 03             	and    $0x3,%eax
80106d80:	83 f8 03             	cmp    $0x3,%eax
80106d83:	75 08                	jne    80106d8d <trap+0x26a>
    exit();
80106d85:	e8 36 dd ff ff       	call   80104ac0 <exit>
80106d8a:	eb 01                	jmp    80106d8d <trap+0x26a>
    return;
80106d8c:	90                   	nop
}
80106d8d:	8d 65 f4             	lea    -0xc(%ebp),%esp
80106d90:	5b                   	pop    %ebx
80106d91:	5e                   	pop    %esi
80106d92:	5f                   	pop    %edi
80106d93:	5d                   	pop    %ebp
80106d94:	c3                   	ret    

80106d95 <inb>:
{
80106d95:	55                   	push   %ebp
80106d96:	89 e5                	mov    %esp,%ebp
80106d98:	83 ec 14             	sub    $0x14,%esp
80106d9b:	8b 45 08             	mov    0x8(%ebp),%eax
80106d9e:	66 89 45 ec          	mov    %ax,-0x14(%ebp)
  asm volatile("in %1,%0" : "=a" (data) : "d" (port));
80106da2:	0f b7 45 ec          	movzwl -0x14(%ebp),%eax
80106da6:	89 c2                	mov    %eax,%edx
80106da8:	ec                   	in     (%dx),%al
80106da9:	88 45 ff             	mov    %al,-0x1(%ebp)
  return data;
80106dac:	0f b6 45 ff          	movzbl -0x1(%ebp),%eax
}
80106db0:	c9                   	leave  
80106db1:	c3                   	ret    

80106db2 <outb>:
{
80106db2:	55                   	push   %ebp
80106db3:	89 e5                	mov    %esp,%ebp
80106db5:	83 ec 08             	sub    $0x8,%esp
80106db8:	8b 45 08             	mov    0x8(%ebp),%eax
80106dbb:	8b 55 0c             	mov    0xc(%ebp),%edx
80106dbe:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
80106dc2:	89 d0                	mov    %edx,%eax
80106dc4:	88 45 f8             	mov    %al,-0x8(%ebp)
  asm volatile("out %0,%1" : : "a" (data), "d" (port));
80106dc7:	0f b6 45 f8          	movzbl -0x8(%ebp),%eax
80106dcb:	0f b7 55 fc          	movzwl -0x4(%ebp),%edx
80106dcf:	ee                   	out    %al,(%dx)
}
80106dd0:	90                   	nop
80106dd1:	c9                   	leave  
80106dd2:	c3                   	ret    

80106dd3 <uartinit>:

static int uart;    // is there a uart?

void
uartinit(void)
{
80106dd3:	f3 0f 1e fb          	endbr32 
80106dd7:	55                   	push   %ebp
80106dd8:	89 e5                	mov    %esp,%ebp
80106dda:	83 ec 18             	sub    $0x18,%esp
  char *p;

  // Turn off the FIFO
  outb(COM1+2, 0);
80106ddd:	6a 00                	push   $0x0
80106ddf:	68 fa 03 00 00       	push   $0x3fa
80106de4:	e8 c9 ff ff ff       	call   80106db2 <outb>
80106de9:	83 c4 08             	add    $0x8,%esp
  
  // 9600 baud, 8 data bits, 1 stop bit, parity off.
  outb(COM1+3, 0x80);    // Unlock divisor
80106dec:	68 80 00 00 00       	push   $0x80
80106df1:	68 fb 03 00 00       	push   $0x3fb
80106df6:	e8 b7 ff ff ff       	call   80106db2 <outb>
80106dfb:	83 c4 08             	add    $0x8,%esp
  outb(COM1+0, 115200/9600);
80106dfe:	6a 0c                	push   $0xc
80106e00:	68 f8 03 00 00       	push   $0x3f8
80106e05:	e8 a8 ff ff ff       	call   80106db2 <outb>
80106e0a:	83 c4 08             	add    $0x8,%esp
  outb(COM1+1, 0);
80106e0d:	6a 00                	push   $0x0
80106e0f:	68 f9 03 00 00       	push   $0x3f9
80106e14:	e8 99 ff ff ff       	call   80106db2 <outb>
80106e19:	83 c4 08             	add    $0x8,%esp
  outb(COM1+3, 0x03);    // Lock divisor, 8 data bits.
80106e1c:	6a 03                	push   $0x3
80106e1e:	68 fb 03 00 00       	push   $0x3fb
80106e23:	e8 8a ff ff ff       	call   80106db2 <outb>
80106e28:	83 c4 08             	add    $0x8,%esp
  outb(COM1+4, 0);
80106e2b:	6a 00                	push   $0x0
80106e2d:	68 fc 03 00 00       	push   $0x3fc
80106e32:	e8 7b ff ff ff       	call   80106db2 <outb>
80106e37:	83 c4 08             	add    $0x8,%esp
  outb(COM1+1, 0x01);    // Enable receive interrupts.
80106e3a:	6a 01                	push   $0x1
80106e3c:	68 f9 03 00 00       	push   $0x3f9
80106e41:	e8 6c ff ff ff       	call   80106db2 <outb>
80106e46:	83 c4 08             	add    $0x8,%esp

  // If status is 0xFF, no serial port.
  if(inb(COM1+5) == 0xFF)
80106e49:	68 fd 03 00 00       	push   $0x3fd
80106e4e:	e8 42 ff ff ff       	call   80106d95 <inb>
80106e53:	83 c4 04             	add    $0x4,%esp
80106e56:	3c ff                	cmp    $0xff,%al
80106e58:	74 6e                	je     80106ec8 <uartinit+0xf5>
    return;
  uart = 1;
80106e5a:	c7 05 4c b6 10 80 01 	movl   $0x1,0x8010b64c
80106e61:	00 00 00 

  // Acknowledge pre-existing interrupt conditions;
  // enable interrupts.
  inb(COM1+2);
80106e64:	68 fa 03 00 00       	push   $0x3fa
80106e69:	e8 27 ff ff ff       	call   80106d95 <inb>
80106e6e:	83 c4 04             	add    $0x4,%esp
  inb(COM1+0);
80106e71:	68 f8 03 00 00       	push   $0x3f8
80106e76:	e8 1a ff ff ff       	call   80106d95 <inb>
80106e7b:	83 c4 04             	add    $0x4,%esp
  picenable(IRQ_COM1);
80106e7e:	83 ec 0c             	sub    $0xc,%esp
80106e81:	6a 04                	push   $0x4
80106e83:	e8 6e d2 ff ff       	call   801040f6 <picenable>
80106e88:	83 c4 10             	add    $0x10,%esp
  ioapicenable(IRQ_COM1, 0);
80106e8b:	83 ec 08             	sub    $0x8,%esp
80106e8e:	6a 00                	push   $0x0
80106e90:	6a 04                	push   $0x4
80106e92:	e8 3f bd ff ff       	call   80102bd6 <ioapicenable>
80106e97:	83 c4 10             	add    $0x10,%esp
  
  // Announce that we're here.
  for(p="xv6...\n"; *p; p++)
80106e9a:	c7 45 f4 98 8e 10 80 	movl   $0x80108e98,-0xc(%ebp)
80106ea1:	eb 19                	jmp    80106ebc <uartinit+0xe9>
    uartputc(*p);
80106ea3:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106ea6:	0f b6 00             	movzbl (%eax),%eax
80106ea9:	0f be c0             	movsbl %al,%eax
80106eac:	83 ec 0c             	sub    $0xc,%esp
80106eaf:	50                   	push   %eax
80106eb0:	e8 16 00 00 00       	call   80106ecb <uartputc>
80106eb5:	83 c4 10             	add    $0x10,%esp
  for(p="xv6...\n"; *p; p++)
80106eb8:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80106ebc:	8b 45 f4             	mov    -0xc(%ebp),%eax
80106ebf:	0f b6 00             	movzbl (%eax),%eax
80106ec2:	84 c0                	test   %al,%al
80106ec4:	75 dd                	jne    80106ea3 <uartinit+0xd0>
80106ec6:	eb 01                	jmp    80106ec9 <uartinit+0xf6>
    return;
80106ec8:	90                   	nop
}
80106ec9:	c9                   	leave  
80106eca:	c3                   	ret    

80106ecb <uartputc>:

void
uartputc(int c)
{
80106ecb:	f3 0f 1e fb          	endbr32 
80106ecf:	55                   	push   %ebp
80106ed0:	89 e5                	mov    %esp,%ebp
80106ed2:	83 ec 18             	sub    $0x18,%esp
  int i;

  if(!uart)
80106ed5:	a1 4c b6 10 80       	mov    0x8010b64c,%eax
80106eda:	85 c0                	test   %eax,%eax
80106edc:	74 53                	je     80106f31 <uartputc+0x66>
    return;
  for(i = 0; i < 128 && !(inb(COM1+5) & 0x20); i++)
80106ede:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80106ee5:	eb 11                	jmp    80106ef8 <uartputc+0x2d>
    microdelay(10);
80106ee7:	83 ec 0c             	sub    $0xc,%esp
80106eea:	6a 0a                	push   $0xa
80106eec:	e8 7f c2 ff ff       	call   80103170 <microdelay>
80106ef1:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < 128 && !(inb(COM1+5) & 0x20); i++)
80106ef4:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
80106ef8:	83 7d f4 7f          	cmpl   $0x7f,-0xc(%ebp)
80106efc:	7f 1a                	jg     80106f18 <uartputc+0x4d>
80106efe:	83 ec 0c             	sub    $0xc,%esp
80106f01:	68 fd 03 00 00       	push   $0x3fd
80106f06:	e8 8a fe ff ff       	call   80106d95 <inb>
80106f0b:	83 c4 10             	add    $0x10,%esp
80106f0e:	0f b6 c0             	movzbl %al,%eax
80106f11:	83 e0 20             	and    $0x20,%eax
80106f14:	85 c0                	test   %eax,%eax
80106f16:	74 cf                	je     80106ee7 <uartputc+0x1c>
  outb(COM1+0, c);
80106f18:	8b 45 08             	mov    0x8(%ebp),%eax
80106f1b:	0f b6 c0             	movzbl %al,%eax
80106f1e:	83 ec 08             	sub    $0x8,%esp
80106f21:	50                   	push   %eax
80106f22:	68 f8 03 00 00       	push   $0x3f8
80106f27:	e8 86 fe ff ff       	call   80106db2 <outb>
80106f2c:	83 c4 10             	add    $0x10,%esp
80106f2f:	eb 01                	jmp    80106f32 <uartputc+0x67>
    return;
80106f31:	90                   	nop
}
80106f32:	c9                   	leave  
80106f33:	c3                   	ret    

80106f34 <uartgetc>:

static int
uartgetc(void)
{
80106f34:	f3 0f 1e fb          	endbr32 
80106f38:	55                   	push   %ebp
80106f39:	89 e5                	mov    %esp,%ebp
  if(!uart)
80106f3b:	a1 4c b6 10 80       	mov    0x8010b64c,%eax
80106f40:	85 c0                	test   %eax,%eax
80106f42:	75 07                	jne    80106f4b <uartgetc+0x17>
    return -1;
80106f44:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106f49:	eb 2e                	jmp    80106f79 <uartgetc+0x45>
  if(!(inb(COM1+5) & 0x01))
80106f4b:	68 fd 03 00 00       	push   $0x3fd
80106f50:	e8 40 fe ff ff       	call   80106d95 <inb>
80106f55:	83 c4 04             	add    $0x4,%esp
80106f58:	0f b6 c0             	movzbl %al,%eax
80106f5b:	83 e0 01             	and    $0x1,%eax
80106f5e:	85 c0                	test   %eax,%eax
80106f60:	75 07                	jne    80106f69 <uartgetc+0x35>
    return -1;
80106f62:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80106f67:	eb 10                	jmp    80106f79 <uartgetc+0x45>
  return inb(COM1+0);
80106f69:	68 f8 03 00 00       	push   $0x3f8
80106f6e:	e8 22 fe ff ff       	call   80106d95 <inb>
80106f73:	83 c4 04             	add    $0x4,%esp
80106f76:	0f b6 c0             	movzbl %al,%eax
}
80106f79:	c9                   	leave  
80106f7a:	c3                   	ret    

80106f7b <uartintr>:

void
uartintr(void)
{
80106f7b:	f3 0f 1e fb          	endbr32 
80106f7f:	55                   	push   %ebp
80106f80:	89 e5                	mov    %esp,%ebp
80106f82:	83 ec 08             	sub    $0x8,%esp
  consoleintr(uartgetc);
80106f85:	83 ec 0c             	sub    $0xc,%esp
80106f88:	68 34 6f 10 80       	push   $0x80106f34
80106f8d:	e8 ac 98 ff ff       	call   8010083e <consoleintr>
80106f92:	83 c4 10             	add    $0x10,%esp
}
80106f95:	90                   	nop
80106f96:	c9                   	leave  
80106f97:	c3                   	ret    

80106f98 <vector0>:
# generated by vectors.pl - do not edit
# handlers
.globl alltraps
.globl vector0
vector0:
  pushl $0
80106f98:	6a 00                	push   $0x0
  pushl $0
80106f9a:	6a 00                	push   $0x0
  jmp alltraps
80106f9c:	e9 86 f9 ff ff       	jmp    80106927 <alltraps>

80106fa1 <vector1>:
.globl vector1
vector1:
  pushl $0
80106fa1:	6a 00                	push   $0x0
  pushl $1
80106fa3:	6a 01                	push   $0x1
  jmp alltraps
80106fa5:	e9 7d f9 ff ff       	jmp    80106927 <alltraps>

80106faa <vector2>:
.globl vector2
vector2:
  pushl $0
80106faa:	6a 00                	push   $0x0
  pushl $2
80106fac:	6a 02                	push   $0x2
  jmp alltraps
80106fae:	e9 74 f9 ff ff       	jmp    80106927 <alltraps>

80106fb3 <vector3>:
.globl vector3
vector3:
  pushl $0
80106fb3:	6a 00                	push   $0x0
  pushl $3
80106fb5:	6a 03                	push   $0x3
  jmp alltraps
80106fb7:	e9 6b f9 ff ff       	jmp    80106927 <alltraps>

80106fbc <vector4>:
.globl vector4
vector4:
  pushl $0
80106fbc:	6a 00                	push   $0x0
  pushl $4
80106fbe:	6a 04                	push   $0x4
  jmp alltraps
80106fc0:	e9 62 f9 ff ff       	jmp    80106927 <alltraps>

80106fc5 <vector5>:
.globl vector5
vector5:
  pushl $0
80106fc5:	6a 00                	push   $0x0
  pushl $5
80106fc7:	6a 05                	push   $0x5
  jmp alltraps
80106fc9:	e9 59 f9 ff ff       	jmp    80106927 <alltraps>

80106fce <vector6>:
.globl vector6
vector6:
  pushl $0
80106fce:	6a 00                	push   $0x0
  pushl $6
80106fd0:	6a 06                	push   $0x6
  jmp alltraps
80106fd2:	e9 50 f9 ff ff       	jmp    80106927 <alltraps>

80106fd7 <vector7>:
.globl vector7
vector7:
  pushl $0
80106fd7:	6a 00                	push   $0x0
  pushl $7
80106fd9:	6a 07                	push   $0x7
  jmp alltraps
80106fdb:	e9 47 f9 ff ff       	jmp    80106927 <alltraps>

80106fe0 <vector8>:
.globl vector8
vector8:
  pushl $8
80106fe0:	6a 08                	push   $0x8
  jmp alltraps
80106fe2:	e9 40 f9 ff ff       	jmp    80106927 <alltraps>

80106fe7 <vector9>:
.globl vector9
vector9:
  pushl $0
80106fe7:	6a 00                	push   $0x0
  pushl $9
80106fe9:	6a 09                	push   $0x9
  jmp alltraps
80106feb:	e9 37 f9 ff ff       	jmp    80106927 <alltraps>

80106ff0 <vector10>:
.globl vector10
vector10:
  pushl $10
80106ff0:	6a 0a                	push   $0xa
  jmp alltraps
80106ff2:	e9 30 f9 ff ff       	jmp    80106927 <alltraps>

80106ff7 <vector11>:
.globl vector11
vector11:
  pushl $11
80106ff7:	6a 0b                	push   $0xb
  jmp alltraps
80106ff9:	e9 29 f9 ff ff       	jmp    80106927 <alltraps>

80106ffe <vector12>:
.globl vector12
vector12:
  pushl $12
80106ffe:	6a 0c                	push   $0xc
  jmp alltraps
80107000:	e9 22 f9 ff ff       	jmp    80106927 <alltraps>

80107005 <vector13>:
.globl vector13
vector13:
  pushl $13
80107005:	6a 0d                	push   $0xd
  jmp alltraps
80107007:	e9 1b f9 ff ff       	jmp    80106927 <alltraps>

8010700c <vector14>:
.globl vector14
vector14:
  pushl $14
8010700c:	6a 0e                	push   $0xe
  jmp alltraps
8010700e:	e9 14 f9 ff ff       	jmp    80106927 <alltraps>

80107013 <vector15>:
.globl vector15
vector15:
  pushl $0
80107013:	6a 00                	push   $0x0
  pushl $15
80107015:	6a 0f                	push   $0xf
  jmp alltraps
80107017:	e9 0b f9 ff ff       	jmp    80106927 <alltraps>

8010701c <vector16>:
.globl vector16
vector16:
  pushl $0
8010701c:	6a 00                	push   $0x0
  pushl $16
8010701e:	6a 10                	push   $0x10
  jmp alltraps
80107020:	e9 02 f9 ff ff       	jmp    80106927 <alltraps>

80107025 <vector17>:
.globl vector17
vector17:
  pushl $17
80107025:	6a 11                	push   $0x11
  jmp alltraps
80107027:	e9 fb f8 ff ff       	jmp    80106927 <alltraps>

8010702c <vector18>:
.globl vector18
vector18:
  pushl $0
8010702c:	6a 00                	push   $0x0
  pushl $18
8010702e:	6a 12                	push   $0x12
  jmp alltraps
80107030:	e9 f2 f8 ff ff       	jmp    80106927 <alltraps>

80107035 <vector19>:
.globl vector19
vector19:
  pushl $0
80107035:	6a 00                	push   $0x0
  pushl $19
80107037:	6a 13                	push   $0x13
  jmp alltraps
80107039:	e9 e9 f8 ff ff       	jmp    80106927 <alltraps>

8010703e <vector20>:
.globl vector20
vector20:
  pushl $0
8010703e:	6a 00                	push   $0x0
  pushl $20
80107040:	6a 14                	push   $0x14
  jmp alltraps
80107042:	e9 e0 f8 ff ff       	jmp    80106927 <alltraps>

80107047 <vector21>:
.globl vector21
vector21:
  pushl $0
80107047:	6a 00                	push   $0x0
  pushl $21
80107049:	6a 15                	push   $0x15
  jmp alltraps
8010704b:	e9 d7 f8 ff ff       	jmp    80106927 <alltraps>

80107050 <vector22>:
.globl vector22
vector22:
  pushl $0
80107050:	6a 00                	push   $0x0
  pushl $22
80107052:	6a 16                	push   $0x16
  jmp alltraps
80107054:	e9 ce f8 ff ff       	jmp    80106927 <alltraps>

80107059 <vector23>:
.globl vector23
vector23:
  pushl $0
80107059:	6a 00                	push   $0x0
  pushl $23
8010705b:	6a 17                	push   $0x17
  jmp alltraps
8010705d:	e9 c5 f8 ff ff       	jmp    80106927 <alltraps>

80107062 <vector24>:
.globl vector24
vector24:
  pushl $0
80107062:	6a 00                	push   $0x0
  pushl $24
80107064:	6a 18                	push   $0x18
  jmp alltraps
80107066:	e9 bc f8 ff ff       	jmp    80106927 <alltraps>

8010706b <vector25>:
.globl vector25
vector25:
  pushl $0
8010706b:	6a 00                	push   $0x0
  pushl $25
8010706d:	6a 19                	push   $0x19
  jmp alltraps
8010706f:	e9 b3 f8 ff ff       	jmp    80106927 <alltraps>

80107074 <vector26>:
.globl vector26
vector26:
  pushl $0
80107074:	6a 00                	push   $0x0
  pushl $26
80107076:	6a 1a                	push   $0x1a
  jmp alltraps
80107078:	e9 aa f8 ff ff       	jmp    80106927 <alltraps>

8010707d <vector27>:
.globl vector27
vector27:
  pushl $0
8010707d:	6a 00                	push   $0x0
  pushl $27
8010707f:	6a 1b                	push   $0x1b
  jmp alltraps
80107081:	e9 a1 f8 ff ff       	jmp    80106927 <alltraps>

80107086 <vector28>:
.globl vector28
vector28:
  pushl $0
80107086:	6a 00                	push   $0x0
  pushl $28
80107088:	6a 1c                	push   $0x1c
  jmp alltraps
8010708a:	e9 98 f8 ff ff       	jmp    80106927 <alltraps>

8010708f <vector29>:
.globl vector29
vector29:
  pushl $0
8010708f:	6a 00                	push   $0x0
  pushl $29
80107091:	6a 1d                	push   $0x1d
  jmp alltraps
80107093:	e9 8f f8 ff ff       	jmp    80106927 <alltraps>

80107098 <vector30>:
.globl vector30
vector30:
  pushl $0
80107098:	6a 00                	push   $0x0
  pushl $30
8010709a:	6a 1e                	push   $0x1e
  jmp alltraps
8010709c:	e9 86 f8 ff ff       	jmp    80106927 <alltraps>

801070a1 <vector31>:
.globl vector31
vector31:
  pushl $0
801070a1:	6a 00                	push   $0x0
  pushl $31
801070a3:	6a 1f                	push   $0x1f
  jmp alltraps
801070a5:	e9 7d f8 ff ff       	jmp    80106927 <alltraps>

801070aa <vector32>:
.globl vector32
vector32:
  pushl $0
801070aa:	6a 00                	push   $0x0
  pushl $32
801070ac:	6a 20                	push   $0x20
  jmp alltraps
801070ae:	e9 74 f8 ff ff       	jmp    80106927 <alltraps>

801070b3 <vector33>:
.globl vector33
vector33:
  pushl $0
801070b3:	6a 00                	push   $0x0
  pushl $33
801070b5:	6a 21                	push   $0x21
  jmp alltraps
801070b7:	e9 6b f8 ff ff       	jmp    80106927 <alltraps>

801070bc <vector34>:
.globl vector34
vector34:
  pushl $0
801070bc:	6a 00                	push   $0x0
  pushl $34
801070be:	6a 22                	push   $0x22
  jmp alltraps
801070c0:	e9 62 f8 ff ff       	jmp    80106927 <alltraps>

801070c5 <vector35>:
.globl vector35
vector35:
  pushl $0
801070c5:	6a 00                	push   $0x0
  pushl $35
801070c7:	6a 23                	push   $0x23
  jmp alltraps
801070c9:	e9 59 f8 ff ff       	jmp    80106927 <alltraps>

801070ce <vector36>:
.globl vector36
vector36:
  pushl $0
801070ce:	6a 00                	push   $0x0
  pushl $36
801070d0:	6a 24                	push   $0x24
  jmp alltraps
801070d2:	e9 50 f8 ff ff       	jmp    80106927 <alltraps>

801070d7 <vector37>:
.globl vector37
vector37:
  pushl $0
801070d7:	6a 00                	push   $0x0
  pushl $37
801070d9:	6a 25                	push   $0x25
  jmp alltraps
801070db:	e9 47 f8 ff ff       	jmp    80106927 <alltraps>

801070e0 <vector38>:
.globl vector38
vector38:
  pushl $0
801070e0:	6a 00                	push   $0x0
  pushl $38
801070e2:	6a 26                	push   $0x26
  jmp alltraps
801070e4:	e9 3e f8 ff ff       	jmp    80106927 <alltraps>

801070e9 <vector39>:
.globl vector39
vector39:
  pushl $0
801070e9:	6a 00                	push   $0x0
  pushl $39
801070eb:	6a 27                	push   $0x27
  jmp alltraps
801070ed:	e9 35 f8 ff ff       	jmp    80106927 <alltraps>

801070f2 <vector40>:
.globl vector40
vector40:
  pushl $0
801070f2:	6a 00                	push   $0x0
  pushl $40
801070f4:	6a 28                	push   $0x28
  jmp alltraps
801070f6:	e9 2c f8 ff ff       	jmp    80106927 <alltraps>

801070fb <vector41>:
.globl vector41
vector41:
  pushl $0
801070fb:	6a 00                	push   $0x0
  pushl $41
801070fd:	6a 29                	push   $0x29
  jmp alltraps
801070ff:	e9 23 f8 ff ff       	jmp    80106927 <alltraps>

80107104 <vector42>:
.globl vector42
vector42:
  pushl $0
80107104:	6a 00                	push   $0x0
  pushl $42
80107106:	6a 2a                	push   $0x2a
  jmp alltraps
80107108:	e9 1a f8 ff ff       	jmp    80106927 <alltraps>

8010710d <vector43>:
.globl vector43
vector43:
  pushl $0
8010710d:	6a 00                	push   $0x0
  pushl $43
8010710f:	6a 2b                	push   $0x2b
  jmp alltraps
80107111:	e9 11 f8 ff ff       	jmp    80106927 <alltraps>

80107116 <vector44>:
.globl vector44
vector44:
  pushl $0
80107116:	6a 00                	push   $0x0
  pushl $44
80107118:	6a 2c                	push   $0x2c
  jmp alltraps
8010711a:	e9 08 f8 ff ff       	jmp    80106927 <alltraps>

8010711f <vector45>:
.globl vector45
vector45:
  pushl $0
8010711f:	6a 00                	push   $0x0
  pushl $45
80107121:	6a 2d                	push   $0x2d
  jmp alltraps
80107123:	e9 ff f7 ff ff       	jmp    80106927 <alltraps>

80107128 <vector46>:
.globl vector46
vector46:
  pushl $0
80107128:	6a 00                	push   $0x0
  pushl $46
8010712a:	6a 2e                	push   $0x2e
  jmp alltraps
8010712c:	e9 f6 f7 ff ff       	jmp    80106927 <alltraps>

80107131 <vector47>:
.globl vector47
vector47:
  pushl $0
80107131:	6a 00                	push   $0x0
  pushl $47
80107133:	6a 2f                	push   $0x2f
  jmp alltraps
80107135:	e9 ed f7 ff ff       	jmp    80106927 <alltraps>

8010713a <vector48>:
.globl vector48
vector48:
  pushl $0
8010713a:	6a 00                	push   $0x0
  pushl $48
8010713c:	6a 30                	push   $0x30
  jmp alltraps
8010713e:	e9 e4 f7 ff ff       	jmp    80106927 <alltraps>

80107143 <vector49>:
.globl vector49
vector49:
  pushl $0
80107143:	6a 00                	push   $0x0
  pushl $49
80107145:	6a 31                	push   $0x31
  jmp alltraps
80107147:	e9 db f7 ff ff       	jmp    80106927 <alltraps>

8010714c <vector50>:
.globl vector50
vector50:
  pushl $0
8010714c:	6a 00                	push   $0x0
  pushl $50
8010714e:	6a 32                	push   $0x32
  jmp alltraps
80107150:	e9 d2 f7 ff ff       	jmp    80106927 <alltraps>

80107155 <vector51>:
.globl vector51
vector51:
  pushl $0
80107155:	6a 00                	push   $0x0
  pushl $51
80107157:	6a 33                	push   $0x33
  jmp alltraps
80107159:	e9 c9 f7 ff ff       	jmp    80106927 <alltraps>

8010715e <vector52>:
.globl vector52
vector52:
  pushl $0
8010715e:	6a 00                	push   $0x0
  pushl $52
80107160:	6a 34                	push   $0x34
  jmp alltraps
80107162:	e9 c0 f7 ff ff       	jmp    80106927 <alltraps>

80107167 <vector53>:
.globl vector53
vector53:
  pushl $0
80107167:	6a 00                	push   $0x0
  pushl $53
80107169:	6a 35                	push   $0x35
  jmp alltraps
8010716b:	e9 b7 f7 ff ff       	jmp    80106927 <alltraps>

80107170 <vector54>:
.globl vector54
vector54:
  pushl $0
80107170:	6a 00                	push   $0x0
  pushl $54
80107172:	6a 36                	push   $0x36
  jmp alltraps
80107174:	e9 ae f7 ff ff       	jmp    80106927 <alltraps>

80107179 <vector55>:
.globl vector55
vector55:
  pushl $0
80107179:	6a 00                	push   $0x0
  pushl $55
8010717b:	6a 37                	push   $0x37
  jmp alltraps
8010717d:	e9 a5 f7 ff ff       	jmp    80106927 <alltraps>

80107182 <vector56>:
.globl vector56
vector56:
  pushl $0
80107182:	6a 00                	push   $0x0
  pushl $56
80107184:	6a 38                	push   $0x38
  jmp alltraps
80107186:	e9 9c f7 ff ff       	jmp    80106927 <alltraps>

8010718b <vector57>:
.globl vector57
vector57:
  pushl $0
8010718b:	6a 00                	push   $0x0
  pushl $57
8010718d:	6a 39                	push   $0x39
  jmp alltraps
8010718f:	e9 93 f7 ff ff       	jmp    80106927 <alltraps>

80107194 <vector58>:
.globl vector58
vector58:
  pushl $0
80107194:	6a 00                	push   $0x0
  pushl $58
80107196:	6a 3a                	push   $0x3a
  jmp alltraps
80107198:	e9 8a f7 ff ff       	jmp    80106927 <alltraps>

8010719d <vector59>:
.globl vector59
vector59:
  pushl $0
8010719d:	6a 00                	push   $0x0
  pushl $59
8010719f:	6a 3b                	push   $0x3b
  jmp alltraps
801071a1:	e9 81 f7 ff ff       	jmp    80106927 <alltraps>

801071a6 <vector60>:
.globl vector60
vector60:
  pushl $0
801071a6:	6a 00                	push   $0x0
  pushl $60
801071a8:	6a 3c                	push   $0x3c
  jmp alltraps
801071aa:	e9 78 f7 ff ff       	jmp    80106927 <alltraps>

801071af <vector61>:
.globl vector61
vector61:
  pushl $0
801071af:	6a 00                	push   $0x0
  pushl $61
801071b1:	6a 3d                	push   $0x3d
  jmp alltraps
801071b3:	e9 6f f7 ff ff       	jmp    80106927 <alltraps>

801071b8 <vector62>:
.globl vector62
vector62:
  pushl $0
801071b8:	6a 00                	push   $0x0
  pushl $62
801071ba:	6a 3e                	push   $0x3e
  jmp alltraps
801071bc:	e9 66 f7 ff ff       	jmp    80106927 <alltraps>

801071c1 <vector63>:
.globl vector63
vector63:
  pushl $0
801071c1:	6a 00                	push   $0x0
  pushl $63
801071c3:	6a 3f                	push   $0x3f
  jmp alltraps
801071c5:	e9 5d f7 ff ff       	jmp    80106927 <alltraps>

801071ca <vector64>:
.globl vector64
vector64:
  pushl $0
801071ca:	6a 00                	push   $0x0
  pushl $64
801071cc:	6a 40                	push   $0x40
  jmp alltraps
801071ce:	e9 54 f7 ff ff       	jmp    80106927 <alltraps>

801071d3 <vector65>:
.globl vector65
vector65:
  pushl $0
801071d3:	6a 00                	push   $0x0
  pushl $65
801071d5:	6a 41                	push   $0x41
  jmp alltraps
801071d7:	e9 4b f7 ff ff       	jmp    80106927 <alltraps>

801071dc <vector66>:
.globl vector66
vector66:
  pushl $0
801071dc:	6a 00                	push   $0x0
  pushl $66
801071de:	6a 42                	push   $0x42
  jmp alltraps
801071e0:	e9 42 f7 ff ff       	jmp    80106927 <alltraps>

801071e5 <vector67>:
.globl vector67
vector67:
  pushl $0
801071e5:	6a 00                	push   $0x0
  pushl $67
801071e7:	6a 43                	push   $0x43
  jmp alltraps
801071e9:	e9 39 f7 ff ff       	jmp    80106927 <alltraps>

801071ee <vector68>:
.globl vector68
vector68:
  pushl $0
801071ee:	6a 00                	push   $0x0
  pushl $68
801071f0:	6a 44                	push   $0x44
  jmp alltraps
801071f2:	e9 30 f7 ff ff       	jmp    80106927 <alltraps>

801071f7 <vector69>:
.globl vector69
vector69:
  pushl $0
801071f7:	6a 00                	push   $0x0
  pushl $69
801071f9:	6a 45                	push   $0x45
  jmp alltraps
801071fb:	e9 27 f7 ff ff       	jmp    80106927 <alltraps>

80107200 <vector70>:
.globl vector70
vector70:
  pushl $0
80107200:	6a 00                	push   $0x0
  pushl $70
80107202:	6a 46                	push   $0x46
  jmp alltraps
80107204:	e9 1e f7 ff ff       	jmp    80106927 <alltraps>

80107209 <vector71>:
.globl vector71
vector71:
  pushl $0
80107209:	6a 00                	push   $0x0
  pushl $71
8010720b:	6a 47                	push   $0x47
  jmp alltraps
8010720d:	e9 15 f7 ff ff       	jmp    80106927 <alltraps>

80107212 <vector72>:
.globl vector72
vector72:
  pushl $0
80107212:	6a 00                	push   $0x0
  pushl $72
80107214:	6a 48                	push   $0x48
  jmp alltraps
80107216:	e9 0c f7 ff ff       	jmp    80106927 <alltraps>

8010721b <vector73>:
.globl vector73
vector73:
  pushl $0
8010721b:	6a 00                	push   $0x0
  pushl $73
8010721d:	6a 49                	push   $0x49
  jmp alltraps
8010721f:	e9 03 f7 ff ff       	jmp    80106927 <alltraps>

80107224 <vector74>:
.globl vector74
vector74:
  pushl $0
80107224:	6a 00                	push   $0x0
  pushl $74
80107226:	6a 4a                	push   $0x4a
  jmp alltraps
80107228:	e9 fa f6 ff ff       	jmp    80106927 <alltraps>

8010722d <vector75>:
.globl vector75
vector75:
  pushl $0
8010722d:	6a 00                	push   $0x0
  pushl $75
8010722f:	6a 4b                	push   $0x4b
  jmp alltraps
80107231:	e9 f1 f6 ff ff       	jmp    80106927 <alltraps>

80107236 <vector76>:
.globl vector76
vector76:
  pushl $0
80107236:	6a 00                	push   $0x0
  pushl $76
80107238:	6a 4c                	push   $0x4c
  jmp alltraps
8010723a:	e9 e8 f6 ff ff       	jmp    80106927 <alltraps>

8010723f <vector77>:
.globl vector77
vector77:
  pushl $0
8010723f:	6a 00                	push   $0x0
  pushl $77
80107241:	6a 4d                	push   $0x4d
  jmp alltraps
80107243:	e9 df f6 ff ff       	jmp    80106927 <alltraps>

80107248 <vector78>:
.globl vector78
vector78:
  pushl $0
80107248:	6a 00                	push   $0x0
  pushl $78
8010724a:	6a 4e                	push   $0x4e
  jmp alltraps
8010724c:	e9 d6 f6 ff ff       	jmp    80106927 <alltraps>

80107251 <vector79>:
.globl vector79
vector79:
  pushl $0
80107251:	6a 00                	push   $0x0
  pushl $79
80107253:	6a 4f                	push   $0x4f
  jmp alltraps
80107255:	e9 cd f6 ff ff       	jmp    80106927 <alltraps>

8010725a <vector80>:
.globl vector80
vector80:
  pushl $0
8010725a:	6a 00                	push   $0x0
  pushl $80
8010725c:	6a 50                	push   $0x50
  jmp alltraps
8010725e:	e9 c4 f6 ff ff       	jmp    80106927 <alltraps>

80107263 <vector81>:
.globl vector81
vector81:
  pushl $0
80107263:	6a 00                	push   $0x0
  pushl $81
80107265:	6a 51                	push   $0x51
  jmp alltraps
80107267:	e9 bb f6 ff ff       	jmp    80106927 <alltraps>

8010726c <vector82>:
.globl vector82
vector82:
  pushl $0
8010726c:	6a 00                	push   $0x0
  pushl $82
8010726e:	6a 52                	push   $0x52
  jmp alltraps
80107270:	e9 b2 f6 ff ff       	jmp    80106927 <alltraps>

80107275 <vector83>:
.globl vector83
vector83:
  pushl $0
80107275:	6a 00                	push   $0x0
  pushl $83
80107277:	6a 53                	push   $0x53
  jmp alltraps
80107279:	e9 a9 f6 ff ff       	jmp    80106927 <alltraps>

8010727e <vector84>:
.globl vector84
vector84:
  pushl $0
8010727e:	6a 00                	push   $0x0
  pushl $84
80107280:	6a 54                	push   $0x54
  jmp alltraps
80107282:	e9 a0 f6 ff ff       	jmp    80106927 <alltraps>

80107287 <vector85>:
.globl vector85
vector85:
  pushl $0
80107287:	6a 00                	push   $0x0
  pushl $85
80107289:	6a 55                	push   $0x55
  jmp alltraps
8010728b:	e9 97 f6 ff ff       	jmp    80106927 <alltraps>

80107290 <vector86>:
.globl vector86
vector86:
  pushl $0
80107290:	6a 00                	push   $0x0
  pushl $86
80107292:	6a 56                	push   $0x56
  jmp alltraps
80107294:	e9 8e f6 ff ff       	jmp    80106927 <alltraps>

80107299 <vector87>:
.globl vector87
vector87:
  pushl $0
80107299:	6a 00                	push   $0x0
  pushl $87
8010729b:	6a 57                	push   $0x57
  jmp alltraps
8010729d:	e9 85 f6 ff ff       	jmp    80106927 <alltraps>

801072a2 <vector88>:
.globl vector88
vector88:
  pushl $0
801072a2:	6a 00                	push   $0x0
  pushl $88
801072a4:	6a 58                	push   $0x58
  jmp alltraps
801072a6:	e9 7c f6 ff ff       	jmp    80106927 <alltraps>

801072ab <vector89>:
.globl vector89
vector89:
  pushl $0
801072ab:	6a 00                	push   $0x0
  pushl $89
801072ad:	6a 59                	push   $0x59
  jmp alltraps
801072af:	e9 73 f6 ff ff       	jmp    80106927 <alltraps>

801072b4 <vector90>:
.globl vector90
vector90:
  pushl $0
801072b4:	6a 00                	push   $0x0
  pushl $90
801072b6:	6a 5a                	push   $0x5a
  jmp alltraps
801072b8:	e9 6a f6 ff ff       	jmp    80106927 <alltraps>

801072bd <vector91>:
.globl vector91
vector91:
  pushl $0
801072bd:	6a 00                	push   $0x0
  pushl $91
801072bf:	6a 5b                	push   $0x5b
  jmp alltraps
801072c1:	e9 61 f6 ff ff       	jmp    80106927 <alltraps>

801072c6 <vector92>:
.globl vector92
vector92:
  pushl $0
801072c6:	6a 00                	push   $0x0
  pushl $92
801072c8:	6a 5c                	push   $0x5c
  jmp alltraps
801072ca:	e9 58 f6 ff ff       	jmp    80106927 <alltraps>

801072cf <vector93>:
.globl vector93
vector93:
  pushl $0
801072cf:	6a 00                	push   $0x0
  pushl $93
801072d1:	6a 5d                	push   $0x5d
  jmp alltraps
801072d3:	e9 4f f6 ff ff       	jmp    80106927 <alltraps>

801072d8 <vector94>:
.globl vector94
vector94:
  pushl $0
801072d8:	6a 00                	push   $0x0
  pushl $94
801072da:	6a 5e                	push   $0x5e
  jmp alltraps
801072dc:	e9 46 f6 ff ff       	jmp    80106927 <alltraps>

801072e1 <vector95>:
.globl vector95
vector95:
  pushl $0
801072e1:	6a 00                	push   $0x0
  pushl $95
801072e3:	6a 5f                	push   $0x5f
  jmp alltraps
801072e5:	e9 3d f6 ff ff       	jmp    80106927 <alltraps>

801072ea <vector96>:
.globl vector96
vector96:
  pushl $0
801072ea:	6a 00                	push   $0x0
  pushl $96
801072ec:	6a 60                	push   $0x60
  jmp alltraps
801072ee:	e9 34 f6 ff ff       	jmp    80106927 <alltraps>

801072f3 <vector97>:
.globl vector97
vector97:
  pushl $0
801072f3:	6a 00                	push   $0x0
  pushl $97
801072f5:	6a 61                	push   $0x61
  jmp alltraps
801072f7:	e9 2b f6 ff ff       	jmp    80106927 <alltraps>

801072fc <vector98>:
.globl vector98
vector98:
  pushl $0
801072fc:	6a 00                	push   $0x0
  pushl $98
801072fe:	6a 62                	push   $0x62
  jmp alltraps
80107300:	e9 22 f6 ff ff       	jmp    80106927 <alltraps>

80107305 <vector99>:
.globl vector99
vector99:
  pushl $0
80107305:	6a 00                	push   $0x0
  pushl $99
80107307:	6a 63                	push   $0x63
  jmp alltraps
80107309:	e9 19 f6 ff ff       	jmp    80106927 <alltraps>

8010730e <vector100>:
.globl vector100
vector100:
  pushl $0
8010730e:	6a 00                	push   $0x0
  pushl $100
80107310:	6a 64                	push   $0x64
  jmp alltraps
80107312:	e9 10 f6 ff ff       	jmp    80106927 <alltraps>

80107317 <vector101>:
.globl vector101
vector101:
  pushl $0
80107317:	6a 00                	push   $0x0
  pushl $101
80107319:	6a 65                	push   $0x65
  jmp alltraps
8010731b:	e9 07 f6 ff ff       	jmp    80106927 <alltraps>

80107320 <vector102>:
.globl vector102
vector102:
  pushl $0
80107320:	6a 00                	push   $0x0
  pushl $102
80107322:	6a 66                	push   $0x66
  jmp alltraps
80107324:	e9 fe f5 ff ff       	jmp    80106927 <alltraps>

80107329 <vector103>:
.globl vector103
vector103:
  pushl $0
80107329:	6a 00                	push   $0x0
  pushl $103
8010732b:	6a 67                	push   $0x67
  jmp alltraps
8010732d:	e9 f5 f5 ff ff       	jmp    80106927 <alltraps>

80107332 <vector104>:
.globl vector104
vector104:
  pushl $0
80107332:	6a 00                	push   $0x0
  pushl $104
80107334:	6a 68                	push   $0x68
  jmp alltraps
80107336:	e9 ec f5 ff ff       	jmp    80106927 <alltraps>

8010733b <vector105>:
.globl vector105
vector105:
  pushl $0
8010733b:	6a 00                	push   $0x0
  pushl $105
8010733d:	6a 69                	push   $0x69
  jmp alltraps
8010733f:	e9 e3 f5 ff ff       	jmp    80106927 <alltraps>

80107344 <vector106>:
.globl vector106
vector106:
  pushl $0
80107344:	6a 00                	push   $0x0
  pushl $106
80107346:	6a 6a                	push   $0x6a
  jmp alltraps
80107348:	e9 da f5 ff ff       	jmp    80106927 <alltraps>

8010734d <vector107>:
.globl vector107
vector107:
  pushl $0
8010734d:	6a 00                	push   $0x0
  pushl $107
8010734f:	6a 6b                	push   $0x6b
  jmp alltraps
80107351:	e9 d1 f5 ff ff       	jmp    80106927 <alltraps>

80107356 <vector108>:
.globl vector108
vector108:
  pushl $0
80107356:	6a 00                	push   $0x0
  pushl $108
80107358:	6a 6c                	push   $0x6c
  jmp alltraps
8010735a:	e9 c8 f5 ff ff       	jmp    80106927 <alltraps>

8010735f <vector109>:
.globl vector109
vector109:
  pushl $0
8010735f:	6a 00                	push   $0x0
  pushl $109
80107361:	6a 6d                	push   $0x6d
  jmp alltraps
80107363:	e9 bf f5 ff ff       	jmp    80106927 <alltraps>

80107368 <vector110>:
.globl vector110
vector110:
  pushl $0
80107368:	6a 00                	push   $0x0
  pushl $110
8010736a:	6a 6e                	push   $0x6e
  jmp alltraps
8010736c:	e9 b6 f5 ff ff       	jmp    80106927 <alltraps>

80107371 <vector111>:
.globl vector111
vector111:
  pushl $0
80107371:	6a 00                	push   $0x0
  pushl $111
80107373:	6a 6f                	push   $0x6f
  jmp alltraps
80107375:	e9 ad f5 ff ff       	jmp    80106927 <alltraps>

8010737a <vector112>:
.globl vector112
vector112:
  pushl $0
8010737a:	6a 00                	push   $0x0
  pushl $112
8010737c:	6a 70                	push   $0x70
  jmp alltraps
8010737e:	e9 a4 f5 ff ff       	jmp    80106927 <alltraps>

80107383 <vector113>:
.globl vector113
vector113:
  pushl $0
80107383:	6a 00                	push   $0x0
  pushl $113
80107385:	6a 71                	push   $0x71
  jmp alltraps
80107387:	e9 9b f5 ff ff       	jmp    80106927 <alltraps>

8010738c <vector114>:
.globl vector114
vector114:
  pushl $0
8010738c:	6a 00                	push   $0x0
  pushl $114
8010738e:	6a 72                	push   $0x72
  jmp alltraps
80107390:	e9 92 f5 ff ff       	jmp    80106927 <alltraps>

80107395 <vector115>:
.globl vector115
vector115:
  pushl $0
80107395:	6a 00                	push   $0x0
  pushl $115
80107397:	6a 73                	push   $0x73
  jmp alltraps
80107399:	e9 89 f5 ff ff       	jmp    80106927 <alltraps>

8010739e <vector116>:
.globl vector116
vector116:
  pushl $0
8010739e:	6a 00                	push   $0x0
  pushl $116
801073a0:	6a 74                	push   $0x74
  jmp alltraps
801073a2:	e9 80 f5 ff ff       	jmp    80106927 <alltraps>

801073a7 <vector117>:
.globl vector117
vector117:
  pushl $0
801073a7:	6a 00                	push   $0x0
  pushl $117
801073a9:	6a 75                	push   $0x75
  jmp alltraps
801073ab:	e9 77 f5 ff ff       	jmp    80106927 <alltraps>

801073b0 <vector118>:
.globl vector118
vector118:
  pushl $0
801073b0:	6a 00                	push   $0x0
  pushl $118
801073b2:	6a 76                	push   $0x76
  jmp alltraps
801073b4:	e9 6e f5 ff ff       	jmp    80106927 <alltraps>

801073b9 <vector119>:
.globl vector119
vector119:
  pushl $0
801073b9:	6a 00                	push   $0x0
  pushl $119
801073bb:	6a 77                	push   $0x77
  jmp alltraps
801073bd:	e9 65 f5 ff ff       	jmp    80106927 <alltraps>

801073c2 <vector120>:
.globl vector120
vector120:
  pushl $0
801073c2:	6a 00                	push   $0x0
  pushl $120
801073c4:	6a 78                	push   $0x78
  jmp alltraps
801073c6:	e9 5c f5 ff ff       	jmp    80106927 <alltraps>

801073cb <vector121>:
.globl vector121
vector121:
  pushl $0
801073cb:	6a 00                	push   $0x0
  pushl $121
801073cd:	6a 79                	push   $0x79
  jmp alltraps
801073cf:	e9 53 f5 ff ff       	jmp    80106927 <alltraps>

801073d4 <vector122>:
.globl vector122
vector122:
  pushl $0
801073d4:	6a 00                	push   $0x0
  pushl $122
801073d6:	6a 7a                	push   $0x7a
  jmp alltraps
801073d8:	e9 4a f5 ff ff       	jmp    80106927 <alltraps>

801073dd <vector123>:
.globl vector123
vector123:
  pushl $0
801073dd:	6a 00                	push   $0x0
  pushl $123
801073df:	6a 7b                	push   $0x7b
  jmp alltraps
801073e1:	e9 41 f5 ff ff       	jmp    80106927 <alltraps>

801073e6 <vector124>:
.globl vector124
vector124:
  pushl $0
801073e6:	6a 00                	push   $0x0
  pushl $124
801073e8:	6a 7c                	push   $0x7c
  jmp alltraps
801073ea:	e9 38 f5 ff ff       	jmp    80106927 <alltraps>

801073ef <vector125>:
.globl vector125
vector125:
  pushl $0
801073ef:	6a 00                	push   $0x0
  pushl $125
801073f1:	6a 7d                	push   $0x7d
  jmp alltraps
801073f3:	e9 2f f5 ff ff       	jmp    80106927 <alltraps>

801073f8 <vector126>:
.globl vector126
vector126:
  pushl $0
801073f8:	6a 00                	push   $0x0
  pushl $126
801073fa:	6a 7e                	push   $0x7e
  jmp alltraps
801073fc:	e9 26 f5 ff ff       	jmp    80106927 <alltraps>

80107401 <vector127>:
.globl vector127
vector127:
  pushl $0
80107401:	6a 00                	push   $0x0
  pushl $127
80107403:	6a 7f                	push   $0x7f
  jmp alltraps
80107405:	e9 1d f5 ff ff       	jmp    80106927 <alltraps>

8010740a <vector128>:
.globl vector128
vector128:
  pushl $0
8010740a:	6a 00                	push   $0x0
  pushl $128
8010740c:	68 80 00 00 00       	push   $0x80
  jmp alltraps
80107411:	e9 11 f5 ff ff       	jmp    80106927 <alltraps>

80107416 <vector129>:
.globl vector129
vector129:
  pushl $0
80107416:	6a 00                	push   $0x0
  pushl $129
80107418:	68 81 00 00 00       	push   $0x81
  jmp alltraps
8010741d:	e9 05 f5 ff ff       	jmp    80106927 <alltraps>

80107422 <vector130>:
.globl vector130
vector130:
  pushl $0
80107422:	6a 00                	push   $0x0
  pushl $130
80107424:	68 82 00 00 00       	push   $0x82
  jmp alltraps
80107429:	e9 f9 f4 ff ff       	jmp    80106927 <alltraps>

8010742e <vector131>:
.globl vector131
vector131:
  pushl $0
8010742e:	6a 00                	push   $0x0
  pushl $131
80107430:	68 83 00 00 00       	push   $0x83
  jmp alltraps
80107435:	e9 ed f4 ff ff       	jmp    80106927 <alltraps>

8010743a <vector132>:
.globl vector132
vector132:
  pushl $0
8010743a:	6a 00                	push   $0x0
  pushl $132
8010743c:	68 84 00 00 00       	push   $0x84
  jmp alltraps
80107441:	e9 e1 f4 ff ff       	jmp    80106927 <alltraps>

80107446 <vector133>:
.globl vector133
vector133:
  pushl $0
80107446:	6a 00                	push   $0x0
  pushl $133
80107448:	68 85 00 00 00       	push   $0x85
  jmp alltraps
8010744d:	e9 d5 f4 ff ff       	jmp    80106927 <alltraps>

80107452 <vector134>:
.globl vector134
vector134:
  pushl $0
80107452:	6a 00                	push   $0x0
  pushl $134
80107454:	68 86 00 00 00       	push   $0x86
  jmp alltraps
80107459:	e9 c9 f4 ff ff       	jmp    80106927 <alltraps>

8010745e <vector135>:
.globl vector135
vector135:
  pushl $0
8010745e:	6a 00                	push   $0x0
  pushl $135
80107460:	68 87 00 00 00       	push   $0x87
  jmp alltraps
80107465:	e9 bd f4 ff ff       	jmp    80106927 <alltraps>

8010746a <vector136>:
.globl vector136
vector136:
  pushl $0
8010746a:	6a 00                	push   $0x0
  pushl $136
8010746c:	68 88 00 00 00       	push   $0x88
  jmp alltraps
80107471:	e9 b1 f4 ff ff       	jmp    80106927 <alltraps>

80107476 <vector137>:
.globl vector137
vector137:
  pushl $0
80107476:	6a 00                	push   $0x0
  pushl $137
80107478:	68 89 00 00 00       	push   $0x89
  jmp alltraps
8010747d:	e9 a5 f4 ff ff       	jmp    80106927 <alltraps>

80107482 <vector138>:
.globl vector138
vector138:
  pushl $0
80107482:	6a 00                	push   $0x0
  pushl $138
80107484:	68 8a 00 00 00       	push   $0x8a
  jmp alltraps
80107489:	e9 99 f4 ff ff       	jmp    80106927 <alltraps>

8010748e <vector139>:
.globl vector139
vector139:
  pushl $0
8010748e:	6a 00                	push   $0x0
  pushl $139
80107490:	68 8b 00 00 00       	push   $0x8b
  jmp alltraps
80107495:	e9 8d f4 ff ff       	jmp    80106927 <alltraps>

8010749a <vector140>:
.globl vector140
vector140:
  pushl $0
8010749a:	6a 00                	push   $0x0
  pushl $140
8010749c:	68 8c 00 00 00       	push   $0x8c
  jmp alltraps
801074a1:	e9 81 f4 ff ff       	jmp    80106927 <alltraps>

801074a6 <vector141>:
.globl vector141
vector141:
  pushl $0
801074a6:	6a 00                	push   $0x0
  pushl $141
801074a8:	68 8d 00 00 00       	push   $0x8d
  jmp alltraps
801074ad:	e9 75 f4 ff ff       	jmp    80106927 <alltraps>

801074b2 <vector142>:
.globl vector142
vector142:
  pushl $0
801074b2:	6a 00                	push   $0x0
  pushl $142
801074b4:	68 8e 00 00 00       	push   $0x8e
  jmp alltraps
801074b9:	e9 69 f4 ff ff       	jmp    80106927 <alltraps>

801074be <vector143>:
.globl vector143
vector143:
  pushl $0
801074be:	6a 00                	push   $0x0
  pushl $143
801074c0:	68 8f 00 00 00       	push   $0x8f
  jmp alltraps
801074c5:	e9 5d f4 ff ff       	jmp    80106927 <alltraps>

801074ca <vector144>:
.globl vector144
vector144:
  pushl $0
801074ca:	6a 00                	push   $0x0
  pushl $144
801074cc:	68 90 00 00 00       	push   $0x90
  jmp alltraps
801074d1:	e9 51 f4 ff ff       	jmp    80106927 <alltraps>

801074d6 <vector145>:
.globl vector145
vector145:
  pushl $0
801074d6:	6a 00                	push   $0x0
  pushl $145
801074d8:	68 91 00 00 00       	push   $0x91
  jmp alltraps
801074dd:	e9 45 f4 ff ff       	jmp    80106927 <alltraps>

801074e2 <vector146>:
.globl vector146
vector146:
  pushl $0
801074e2:	6a 00                	push   $0x0
  pushl $146
801074e4:	68 92 00 00 00       	push   $0x92
  jmp alltraps
801074e9:	e9 39 f4 ff ff       	jmp    80106927 <alltraps>

801074ee <vector147>:
.globl vector147
vector147:
  pushl $0
801074ee:	6a 00                	push   $0x0
  pushl $147
801074f0:	68 93 00 00 00       	push   $0x93
  jmp alltraps
801074f5:	e9 2d f4 ff ff       	jmp    80106927 <alltraps>

801074fa <vector148>:
.globl vector148
vector148:
  pushl $0
801074fa:	6a 00                	push   $0x0
  pushl $148
801074fc:	68 94 00 00 00       	push   $0x94
  jmp alltraps
80107501:	e9 21 f4 ff ff       	jmp    80106927 <alltraps>

80107506 <vector149>:
.globl vector149
vector149:
  pushl $0
80107506:	6a 00                	push   $0x0
  pushl $149
80107508:	68 95 00 00 00       	push   $0x95
  jmp alltraps
8010750d:	e9 15 f4 ff ff       	jmp    80106927 <alltraps>

80107512 <vector150>:
.globl vector150
vector150:
  pushl $0
80107512:	6a 00                	push   $0x0
  pushl $150
80107514:	68 96 00 00 00       	push   $0x96
  jmp alltraps
80107519:	e9 09 f4 ff ff       	jmp    80106927 <alltraps>

8010751e <vector151>:
.globl vector151
vector151:
  pushl $0
8010751e:	6a 00                	push   $0x0
  pushl $151
80107520:	68 97 00 00 00       	push   $0x97
  jmp alltraps
80107525:	e9 fd f3 ff ff       	jmp    80106927 <alltraps>

8010752a <vector152>:
.globl vector152
vector152:
  pushl $0
8010752a:	6a 00                	push   $0x0
  pushl $152
8010752c:	68 98 00 00 00       	push   $0x98
  jmp alltraps
80107531:	e9 f1 f3 ff ff       	jmp    80106927 <alltraps>

80107536 <vector153>:
.globl vector153
vector153:
  pushl $0
80107536:	6a 00                	push   $0x0
  pushl $153
80107538:	68 99 00 00 00       	push   $0x99
  jmp alltraps
8010753d:	e9 e5 f3 ff ff       	jmp    80106927 <alltraps>

80107542 <vector154>:
.globl vector154
vector154:
  pushl $0
80107542:	6a 00                	push   $0x0
  pushl $154
80107544:	68 9a 00 00 00       	push   $0x9a
  jmp alltraps
80107549:	e9 d9 f3 ff ff       	jmp    80106927 <alltraps>

8010754e <vector155>:
.globl vector155
vector155:
  pushl $0
8010754e:	6a 00                	push   $0x0
  pushl $155
80107550:	68 9b 00 00 00       	push   $0x9b
  jmp alltraps
80107555:	e9 cd f3 ff ff       	jmp    80106927 <alltraps>

8010755a <vector156>:
.globl vector156
vector156:
  pushl $0
8010755a:	6a 00                	push   $0x0
  pushl $156
8010755c:	68 9c 00 00 00       	push   $0x9c
  jmp alltraps
80107561:	e9 c1 f3 ff ff       	jmp    80106927 <alltraps>

80107566 <vector157>:
.globl vector157
vector157:
  pushl $0
80107566:	6a 00                	push   $0x0
  pushl $157
80107568:	68 9d 00 00 00       	push   $0x9d
  jmp alltraps
8010756d:	e9 b5 f3 ff ff       	jmp    80106927 <alltraps>

80107572 <vector158>:
.globl vector158
vector158:
  pushl $0
80107572:	6a 00                	push   $0x0
  pushl $158
80107574:	68 9e 00 00 00       	push   $0x9e
  jmp alltraps
80107579:	e9 a9 f3 ff ff       	jmp    80106927 <alltraps>

8010757e <vector159>:
.globl vector159
vector159:
  pushl $0
8010757e:	6a 00                	push   $0x0
  pushl $159
80107580:	68 9f 00 00 00       	push   $0x9f
  jmp alltraps
80107585:	e9 9d f3 ff ff       	jmp    80106927 <alltraps>

8010758a <vector160>:
.globl vector160
vector160:
  pushl $0
8010758a:	6a 00                	push   $0x0
  pushl $160
8010758c:	68 a0 00 00 00       	push   $0xa0
  jmp alltraps
80107591:	e9 91 f3 ff ff       	jmp    80106927 <alltraps>

80107596 <vector161>:
.globl vector161
vector161:
  pushl $0
80107596:	6a 00                	push   $0x0
  pushl $161
80107598:	68 a1 00 00 00       	push   $0xa1
  jmp alltraps
8010759d:	e9 85 f3 ff ff       	jmp    80106927 <alltraps>

801075a2 <vector162>:
.globl vector162
vector162:
  pushl $0
801075a2:	6a 00                	push   $0x0
  pushl $162
801075a4:	68 a2 00 00 00       	push   $0xa2
  jmp alltraps
801075a9:	e9 79 f3 ff ff       	jmp    80106927 <alltraps>

801075ae <vector163>:
.globl vector163
vector163:
  pushl $0
801075ae:	6a 00                	push   $0x0
  pushl $163
801075b0:	68 a3 00 00 00       	push   $0xa3
  jmp alltraps
801075b5:	e9 6d f3 ff ff       	jmp    80106927 <alltraps>

801075ba <vector164>:
.globl vector164
vector164:
  pushl $0
801075ba:	6a 00                	push   $0x0
  pushl $164
801075bc:	68 a4 00 00 00       	push   $0xa4
  jmp alltraps
801075c1:	e9 61 f3 ff ff       	jmp    80106927 <alltraps>

801075c6 <vector165>:
.globl vector165
vector165:
  pushl $0
801075c6:	6a 00                	push   $0x0
  pushl $165
801075c8:	68 a5 00 00 00       	push   $0xa5
  jmp alltraps
801075cd:	e9 55 f3 ff ff       	jmp    80106927 <alltraps>

801075d2 <vector166>:
.globl vector166
vector166:
  pushl $0
801075d2:	6a 00                	push   $0x0
  pushl $166
801075d4:	68 a6 00 00 00       	push   $0xa6
  jmp alltraps
801075d9:	e9 49 f3 ff ff       	jmp    80106927 <alltraps>

801075de <vector167>:
.globl vector167
vector167:
  pushl $0
801075de:	6a 00                	push   $0x0
  pushl $167
801075e0:	68 a7 00 00 00       	push   $0xa7
  jmp alltraps
801075e5:	e9 3d f3 ff ff       	jmp    80106927 <alltraps>

801075ea <vector168>:
.globl vector168
vector168:
  pushl $0
801075ea:	6a 00                	push   $0x0
  pushl $168
801075ec:	68 a8 00 00 00       	push   $0xa8
  jmp alltraps
801075f1:	e9 31 f3 ff ff       	jmp    80106927 <alltraps>

801075f6 <vector169>:
.globl vector169
vector169:
  pushl $0
801075f6:	6a 00                	push   $0x0
  pushl $169
801075f8:	68 a9 00 00 00       	push   $0xa9
  jmp alltraps
801075fd:	e9 25 f3 ff ff       	jmp    80106927 <alltraps>

80107602 <vector170>:
.globl vector170
vector170:
  pushl $0
80107602:	6a 00                	push   $0x0
  pushl $170
80107604:	68 aa 00 00 00       	push   $0xaa
  jmp alltraps
80107609:	e9 19 f3 ff ff       	jmp    80106927 <alltraps>

8010760e <vector171>:
.globl vector171
vector171:
  pushl $0
8010760e:	6a 00                	push   $0x0
  pushl $171
80107610:	68 ab 00 00 00       	push   $0xab
  jmp alltraps
80107615:	e9 0d f3 ff ff       	jmp    80106927 <alltraps>

8010761a <vector172>:
.globl vector172
vector172:
  pushl $0
8010761a:	6a 00                	push   $0x0
  pushl $172
8010761c:	68 ac 00 00 00       	push   $0xac
  jmp alltraps
80107621:	e9 01 f3 ff ff       	jmp    80106927 <alltraps>

80107626 <vector173>:
.globl vector173
vector173:
  pushl $0
80107626:	6a 00                	push   $0x0
  pushl $173
80107628:	68 ad 00 00 00       	push   $0xad
  jmp alltraps
8010762d:	e9 f5 f2 ff ff       	jmp    80106927 <alltraps>

80107632 <vector174>:
.globl vector174
vector174:
  pushl $0
80107632:	6a 00                	push   $0x0
  pushl $174
80107634:	68 ae 00 00 00       	push   $0xae
  jmp alltraps
80107639:	e9 e9 f2 ff ff       	jmp    80106927 <alltraps>

8010763e <vector175>:
.globl vector175
vector175:
  pushl $0
8010763e:	6a 00                	push   $0x0
  pushl $175
80107640:	68 af 00 00 00       	push   $0xaf
  jmp alltraps
80107645:	e9 dd f2 ff ff       	jmp    80106927 <alltraps>

8010764a <vector176>:
.globl vector176
vector176:
  pushl $0
8010764a:	6a 00                	push   $0x0
  pushl $176
8010764c:	68 b0 00 00 00       	push   $0xb0
  jmp alltraps
80107651:	e9 d1 f2 ff ff       	jmp    80106927 <alltraps>

80107656 <vector177>:
.globl vector177
vector177:
  pushl $0
80107656:	6a 00                	push   $0x0
  pushl $177
80107658:	68 b1 00 00 00       	push   $0xb1
  jmp alltraps
8010765d:	e9 c5 f2 ff ff       	jmp    80106927 <alltraps>

80107662 <vector178>:
.globl vector178
vector178:
  pushl $0
80107662:	6a 00                	push   $0x0
  pushl $178
80107664:	68 b2 00 00 00       	push   $0xb2
  jmp alltraps
80107669:	e9 b9 f2 ff ff       	jmp    80106927 <alltraps>

8010766e <vector179>:
.globl vector179
vector179:
  pushl $0
8010766e:	6a 00                	push   $0x0
  pushl $179
80107670:	68 b3 00 00 00       	push   $0xb3
  jmp alltraps
80107675:	e9 ad f2 ff ff       	jmp    80106927 <alltraps>

8010767a <vector180>:
.globl vector180
vector180:
  pushl $0
8010767a:	6a 00                	push   $0x0
  pushl $180
8010767c:	68 b4 00 00 00       	push   $0xb4
  jmp alltraps
80107681:	e9 a1 f2 ff ff       	jmp    80106927 <alltraps>

80107686 <vector181>:
.globl vector181
vector181:
  pushl $0
80107686:	6a 00                	push   $0x0
  pushl $181
80107688:	68 b5 00 00 00       	push   $0xb5
  jmp alltraps
8010768d:	e9 95 f2 ff ff       	jmp    80106927 <alltraps>

80107692 <vector182>:
.globl vector182
vector182:
  pushl $0
80107692:	6a 00                	push   $0x0
  pushl $182
80107694:	68 b6 00 00 00       	push   $0xb6
  jmp alltraps
80107699:	e9 89 f2 ff ff       	jmp    80106927 <alltraps>

8010769e <vector183>:
.globl vector183
vector183:
  pushl $0
8010769e:	6a 00                	push   $0x0
  pushl $183
801076a0:	68 b7 00 00 00       	push   $0xb7
  jmp alltraps
801076a5:	e9 7d f2 ff ff       	jmp    80106927 <alltraps>

801076aa <vector184>:
.globl vector184
vector184:
  pushl $0
801076aa:	6a 00                	push   $0x0
  pushl $184
801076ac:	68 b8 00 00 00       	push   $0xb8
  jmp alltraps
801076b1:	e9 71 f2 ff ff       	jmp    80106927 <alltraps>

801076b6 <vector185>:
.globl vector185
vector185:
  pushl $0
801076b6:	6a 00                	push   $0x0
  pushl $185
801076b8:	68 b9 00 00 00       	push   $0xb9
  jmp alltraps
801076bd:	e9 65 f2 ff ff       	jmp    80106927 <alltraps>

801076c2 <vector186>:
.globl vector186
vector186:
  pushl $0
801076c2:	6a 00                	push   $0x0
  pushl $186
801076c4:	68 ba 00 00 00       	push   $0xba
  jmp alltraps
801076c9:	e9 59 f2 ff ff       	jmp    80106927 <alltraps>

801076ce <vector187>:
.globl vector187
vector187:
  pushl $0
801076ce:	6a 00                	push   $0x0
  pushl $187
801076d0:	68 bb 00 00 00       	push   $0xbb
  jmp alltraps
801076d5:	e9 4d f2 ff ff       	jmp    80106927 <alltraps>

801076da <vector188>:
.globl vector188
vector188:
  pushl $0
801076da:	6a 00                	push   $0x0
  pushl $188
801076dc:	68 bc 00 00 00       	push   $0xbc
  jmp alltraps
801076e1:	e9 41 f2 ff ff       	jmp    80106927 <alltraps>

801076e6 <vector189>:
.globl vector189
vector189:
  pushl $0
801076e6:	6a 00                	push   $0x0
  pushl $189
801076e8:	68 bd 00 00 00       	push   $0xbd
  jmp alltraps
801076ed:	e9 35 f2 ff ff       	jmp    80106927 <alltraps>

801076f2 <vector190>:
.globl vector190
vector190:
  pushl $0
801076f2:	6a 00                	push   $0x0
  pushl $190
801076f4:	68 be 00 00 00       	push   $0xbe
  jmp alltraps
801076f9:	e9 29 f2 ff ff       	jmp    80106927 <alltraps>

801076fe <vector191>:
.globl vector191
vector191:
  pushl $0
801076fe:	6a 00                	push   $0x0
  pushl $191
80107700:	68 bf 00 00 00       	push   $0xbf
  jmp alltraps
80107705:	e9 1d f2 ff ff       	jmp    80106927 <alltraps>

8010770a <vector192>:
.globl vector192
vector192:
  pushl $0
8010770a:	6a 00                	push   $0x0
  pushl $192
8010770c:	68 c0 00 00 00       	push   $0xc0
  jmp alltraps
80107711:	e9 11 f2 ff ff       	jmp    80106927 <alltraps>

80107716 <vector193>:
.globl vector193
vector193:
  pushl $0
80107716:	6a 00                	push   $0x0
  pushl $193
80107718:	68 c1 00 00 00       	push   $0xc1
  jmp alltraps
8010771d:	e9 05 f2 ff ff       	jmp    80106927 <alltraps>

80107722 <vector194>:
.globl vector194
vector194:
  pushl $0
80107722:	6a 00                	push   $0x0
  pushl $194
80107724:	68 c2 00 00 00       	push   $0xc2
  jmp alltraps
80107729:	e9 f9 f1 ff ff       	jmp    80106927 <alltraps>

8010772e <vector195>:
.globl vector195
vector195:
  pushl $0
8010772e:	6a 00                	push   $0x0
  pushl $195
80107730:	68 c3 00 00 00       	push   $0xc3
  jmp alltraps
80107735:	e9 ed f1 ff ff       	jmp    80106927 <alltraps>

8010773a <vector196>:
.globl vector196
vector196:
  pushl $0
8010773a:	6a 00                	push   $0x0
  pushl $196
8010773c:	68 c4 00 00 00       	push   $0xc4
  jmp alltraps
80107741:	e9 e1 f1 ff ff       	jmp    80106927 <alltraps>

80107746 <vector197>:
.globl vector197
vector197:
  pushl $0
80107746:	6a 00                	push   $0x0
  pushl $197
80107748:	68 c5 00 00 00       	push   $0xc5
  jmp alltraps
8010774d:	e9 d5 f1 ff ff       	jmp    80106927 <alltraps>

80107752 <vector198>:
.globl vector198
vector198:
  pushl $0
80107752:	6a 00                	push   $0x0
  pushl $198
80107754:	68 c6 00 00 00       	push   $0xc6
  jmp alltraps
80107759:	e9 c9 f1 ff ff       	jmp    80106927 <alltraps>

8010775e <vector199>:
.globl vector199
vector199:
  pushl $0
8010775e:	6a 00                	push   $0x0
  pushl $199
80107760:	68 c7 00 00 00       	push   $0xc7
  jmp alltraps
80107765:	e9 bd f1 ff ff       	jmp    80106927 <alltraps>

8010776a <vector200>:
.globl vector200
vector200:
  pushl $0
8010776a:	6a 00                	push   $0x0
  pushl $200
8010776c:	68 c8 00 00 00       	push   $0xc8
  jmp alltraps
80107771:	e9 b1 f1 ff ff       	jmp    80106927 <alltraps>

80107776 <vector201>:
.globl vector201
vector201:
  pushl $0
80107776:	6a 00                	push   $0x0
  pushl $201
80107778:	68 c9 00 00 00       	push   $0xc9
  jmp alltraps
8010777d:	e9 a5 f1 ff ff       	jmp    80106927 <alltraps>

80107782 <vector202>:
.globl vector202
vector202:
  pushl $0
80107782:	6a 00                	push   $0x0
  pushl $202
80107784:	68 ca 00 00 00       	push   $0xca
  jmp alltraps
80107789:	e9 99 f1 ff ff       	jmp    80106927 <alltraps>

8010778e <vector203>:
.globl vector203
vector203:
  pushl $0
8010778e:	6a 00                	push   $0x0
  pushl $203
80107790:	68 cb 00 00 00       	push   $0xcb
  jmp alltraps
80107795:	e9 8d f1 ff ff       	jmp    80106927 <alltraps>

8010779a <vector204>:
.globl vector204
vector204:
  pushl $0
8010779a:	6a 00                	push   $0x0
  pushl $204
8010779c:	68 cc 00 00 00       	push   $0xcc
  jmp alltraps
801077a1:	e9 81 f1 ff ff       	jmp    80106927 <alltraps>

801077a6 <vector205>:
.globl vector205
vector205:
  pushl $0
801077a6:	6a 00                	push   $0x0
  pushl $205
801077a8:	68 cd 00 00 00       	push   $0xcd
  jmp alltraps
801077ad:	e9 75 f1 ff ff       	jmp    80106927 <alltraps>

801077b2 <vector206>:
.globl vector206
vector206:
  pushl $0
801077b2:	6a 00                	push   $0x0
  pushl $206
801077b4:	68 ce 00 00 00       	push   $0xce
  jmp alltraps
801077b9:	e9 69 f1 ff ff       	jmp    80106927 <alltraps>

801077be <vector207>:
.globl vector207
vector207:
  pushl $0
801077be:	6a 00                	push   $0x0
  pushl $207
801077c0:	68 cf 00 00 00       	push   $0xcf
  jmp alltraps
801077c5:	e9 5d f1 ff ff       	jmp    80106927 <alltraps>

801077ca <vector208>:
.globl vector208
vector208:
  pushl $0
801077ca:	6a 00                	push   $0x0
  pushl $208
801077cc:	68 d0 00 00 00       	push   $0xd0
  jmp alltraps
801077d1:	e9 51 f1 ff ff       	jmp    80106927 <alltraps>

801077d6 <vector209>:
.globl vector209
vector209:
  pushl $0
801077d6:	6a 00                	push   $0x0
  pushl $209
801077d8:	68 d1 00 00 00       	push   $0xd1
  jmp alltraps
801077dd:	e9 45 f1 ff ff       	jmp    80106927 <alltraps>

801077e2 <vector210>:
.globl vector210
vector210:
  pushl $0
801077e2:	6a 00                	push   $0x0
  pushl $210
801077e4:	68 d2 00 00 00       	push   $0xd2
  jmp alltraps
801077e9:	e9 39 f1 ff ff       	jmp    80106927 <alltraps>

801077ee <vector211>:
.globl vector211
vector211:
  pushl $0
801077ee:	6a 00                	push   $0x0
  pushl $211
801077f0:	68 d3 00 00 00       	push   $0xd3
  jmp alltraps
801077f5:	e9 2d f1 ff ff       	jmp    80106927 <alltraps>

801077fa <vector212>:
.globl vector212
vector212:
  pushl $0
801077fa:	6a 00                	push   $0x0
  pushl $212
801077fc:	68 d4 00 00 00       	push   $0xd4
  jmp alltraps
80107801:	e9 21 f1 ff ff       	jmp    80106927 <alltraps>

80107806 <vector213>:
.globl vector213
vector213:
  pushl $0
80107806:	6a 00                	push   $0x0
  pushl $213
80107808:	68 d5 00 00 00       	push   $0xd5
  jmp alltraps
8010780d:	e9 15 f1 ff ff       	jmp    80106927 <alltraps>

80107812 <vector214>:
.globl vector214
vector214:
  pushl $0
80107812:	6a 00                	push   $0x0
  pushl $214
80107814:	68 d6 00 00 00       	push   $0xd6
  jmp alltraps
80107819:	e9 09 f1 ff ff       	jmp    80106927 <alltraps>

8010781e <vector215>:
.globl vector215
vector215:
  pushl $0
8010781e:	6a 00                	push   $0x0
  pushl $215
80107820:	68 d7 00 00 00       	push   $0xd7
  jmp alltraps
80107825:	e9 fd f0 ff ff       	jmp    80106927 <alltraps>

8010782a <vector216>:
.globl vector216
vector216:
  pushl $0
8010782a:	6a 00                	push   $0x0
  pushl $216
8010782c:	68 d8 00 00 00       	push   $0xd8
  jmp alltraps
80107831:	e9 f1 f0 ff ff       	jmp    80106927 <alltraps>

80107836 <vector217>:
.globl vector217
vector217:
  pushl $0
80107836:	6a 00                	push   $0x0
  pushl $217
80107838:	68 d9 00 00 00       	push   $0xd9
  jmp alltraps
8010783d:	e9 e5 f0 ff ff       	jmp    80106927 <alltraps>

80107842 <vector218>:
.globl vector218
vector218:
  pushl $0
80107842:	6a 00                	push   $0x0
  pushl $218
80107844:	68 da 00 00 00       	push   $0xda
  jmp alltraps
80107849:	e9 d9 f0 ff ff       	jmp    80106927 <alltraps>

8010784e <vector219>:
.globl vector219
vector219:
  pushl $0
8010784e:	6a 00                	push   $0x0
  pushl $219
80107850:	68 db 00 00 00       	push   $0xdb
  jmp alltraps
80107855:	e9 cd f0 ff ff       	jmp    80106927 <alltraps>

8010785a <vector220>:
.globl vector220
vector220:
  pushl $0
8010785a:	6a 00                	push   $0x0
  pushl $220
8010785c:	68 dc 00 00 00       	push   $0xdc
  jmp alltraps
80107861:	e9 c1 f0 ff ff       	jmp    80106927 <alltraps>

80107866 <vector221>:
.globl vector221
vector221:
  pushl $0
80107866:	6a 00                	push   $0x0
  pushl $221
80107868:	68 dd 00 00 00       	push   $0xdd
  jmp alltraps
8010786d:	e9 b5 f0 ff ff       	jmp    80106927 <alltraps>

80107872 <vector222>:
.globl vector222
vector222:
  pushl $0
80107872:	6a 00                	push   $0x0
  pushl $222
80107874:	68 de 00 00 00       	push   $0xde
  jmp alltraps
80107879:	e9 a9 f0 ff ff       	jmp    80106927 <alltraps>

8010787e <vector223>:
.globl vector223
vector223:
  pushl $0
8010787e:	6a 00                	push   $0x0
  pushl $223
80107880:	68 df 00 00 00       	push   $0xdf
  jmp alltraps
80107885:	e9 9d f0 ff ff       	jmp    80106927 <alltraps>

8010788a <vector224>:
.globl vector224
vector224:
  pushl $0
8010788a:	6a 00                	push   $0x0
  pushl $224
8010788c:	68 e0 00 00 00       	push   $0xe0
  jmp alltraps
80107891:	e9 91 f0 ff ff       	jmp    80106927 <alltraps>

80107896 <vector225>:
.globl vector225
vector225:
  pushl $0
80107896:	6a 00                	push   $0x0
  pushl $225
80107898:	68 e1 00 00 00       	push   $0xe1
  jmp alltraps
8010789d:	e9 85 f0 ff ff       	jmp    80106927 <alltraps>

801078a2 <vector226>:
.globl vector226
vector226:
  pushl $0
801078a2:	6a 00                	push   $0x0
  pushl $226
801078a4:	68 e2 00 00 00       	push   $0xe2
  jmp alltraps
801078a9:	e9 79 f0 ff ff       	jmp    80106927 <alltraps>

801078ae <vector227>:
.globl vector227
vector227:
  pushl $0
801078ae:	6a 00                	push   $0x0
  pushl $227
801078b0:	68 e3 00 00 00       	push   $0xe3
  jmp alltraps
801078b5:	e9 6d f0 ff ff       	jmp    80106927 <alltraps>

801078ba <vector228>:
.globl vector228
vector228:
  pushl $0
801078ba:	6a 00                	push   $0x0
  pushl $228
801078bc:	68 e4 00 00 00       	push   $0xe4
  jmp alltraps
801078c1:	e9 61 f0 ff ff       	jmp    80106927 <alltraps>

801078c6 <vector229>:
.globl vector229
vector229:
  pushl $0
801078c6:	6a 00                	push   $0x0
  pushl $229
801078c8:	68 e5 00 00 00       	push   $0xe5
  jmp alltraps
801078cd:	e9 55 f0 ff ff       	jmp    80106927 <alltraps>

801078d2 <vector230>:
.globl vector230
vector230:
  pushl $0
801078d2:	6a 00                	push   $0x0
  pushl $230
801078d4:	68 e6 00 00 00       	push   $0xe6
  jmp alltraps
801078d9:	e9 49 f0 ff ff       	jmp    80106927 <alltraps>

801078de <vector231>:
.globl vector231
vector231:
  pushl $0
801078de:	6a 00                	push   $0x0
  pushl $231
801078e0:	68 e7 00 00 00       	push   $0xe7
  jmp alltraps
801078e5:	e9 3d f0 ff ff       	jmp    80106927 <alltraps>

801078ea <vector232>:
.globl vector232
vector232:
  pushl $0
801078ea:	6a 00                	push   $0x0
  pushl $232
801078ec:	68 e8 00 00 00       	push   $0xe8
  jmp alltraps
801078f1:	e9 31 f0 ff ff       	jmp    80106927 <alltraps>

801078f6 <vector233>:
.globl vector233
vector233:
  pushl $0
801078f6:	6a 00                	push   $0x0
  pushl $233
801078f8:	68 e9 00 00 00       	push   $0xe9
  jmp alltraps
801078fd:	e9 25 f0 ff ff       	jmp    80106927 <alltraps>

80107902 <vector234>:
.globl vector234
vector234:
  pushl $0
80107902:	6a 00                	push   $0x0
  pushl $234
80107904:	68 ea 00 00 00       	push   $0xea
  jmp alltraps
80107909:	e9 19 f0 ff ff       	jmp    80106927 <alltraps>

8010790e <vector235>:
.globl vector235
vector235:
  pushl $0
8010790e:	6a 00                	push   $0x0
  pushl $235
80107910:	68 eb 00 00 00       	push   $0xeb
  jmp alltraps
80107915:	e9 0d f0 ff ff       	jmp    80106927 <alltraps>

8010791a <vector236>:
.globl vector236
vector236:
  pushl $0
8010791a:	6a 00                	push   $0x0
  pushl $236
8010791c:	68 ec 00 00 00       	push   $0xec
  jmp alltraps
80107921:	e9 01 f0 ff ff       	jmp    80106927 <alltraps>

80107926 <vector237>:
.globl vector237
vector237:
  pushl $0
80107926:	6a 00                	push   $0x0
  pushl $237
80107928:	68 ed 00 00 00       	push   $0xed
  jmp alltraps
8010792d:	e9 f5 ef ff ff       	jmp    80106927 <alltraps>

80107932 <vector238>:
.globl vector238
vector238:
  pushl $0
80107932:	6a 00                	push   $0x0
  pushl $238
80107934:	68 ee 00 00 00       	push   $0xee
  jmp alltraps
80107939:	e9 e9 ef ff ff       	jmp    80106927 <alltraps>

8010793e <vector239>:
.globl vector239
vector239:
  pushl $0
8010793e:	6a 00                	push   $0x0
  pushl $239
80107940:	68 ef 00 00 00       	push   $0xef
  jmp alltraps
80107945:	e9 dd ef ff ff       	jmp    80106927 <alltraps>

8010794a <vector240>:
.globl vector240
vector240:
  pushl $0
8010794a:	6a 00                	push   $0x0
  pushl $240
8010794c:	68 f0 00 00 00       	push   $0xf0
  jmp alltraps
80107951:	e9 d1 ef ff ff       	jmp    80106927 <alltraps>

80107956 <vector241>:
.globl vector241
vector241:
  pushl $0
80107956:	6a 00                	push   $0x0
  pushl $241
80107958:	68 f1 00 00 00       	push   $0xf1
  jmp alltraps
8010795d:	e9 c5 ef ff ff       	jmp    80106927 <alltraps>

80107962 <vector242>:
.globl vector242
vector242:
  pushl $0
80107962:	6a 00                	push   $0x0
  pushl $242
80107964:	68 f2 00 00 00       	push   $0xf2
  jmp alltraps
80107969:	e9 b9 ef ff ff       	jmp    80106927 <alltraps>

8010796e <vector243>:
.globl vector243
vector243:
  pushl $0
8010796e:	6a 00                	push   $0x0
  pushl $243
80107970:	68 f3 00 00 00       	push   $0xf3
  jmp alltraps
80107975:	e9 ad ef ff ff       	jmp    80106927 <alltraps>

8010797a <vector244>:
.globl vector244
vector244:
  pushl $0
8010797a:	6a 00                	push   $0x0
  pushl $244
8010797c:	68 f4 00 00 00       	push   $0xf4
  jmp alltraps
80107981:	e9 a1 ef ff ff       	jmp    80106927 <alltraps>

80107986 <vector245>:
.globl vector245
vector245:
  pushl $0
80107986:	6a 00                	push   $0x0
  pushl $245
80107988:	68 f5 00 00 00       	push   $0xf5
  jmp alltraps
8010798d:	e9 95 ef ff ff       	jmp    80106927 <alltraps>

80107992 <vector246>:
.globl vector246
vector246:
  pushl $0
80107992:	6a 00                	push   $0x0
  pushl $246
80107994:	68 f6 00 00 00       	push   $0xf6
  jmp alltraps
80107999:	e9 89 ef ff ff       	jmp    80106927 <alltraps>

8010799e <vector247>:
.globl vector247
vector247:
  pushl $0
8010799e:	6a 00                	push   $0x0
  pushl $247
801079a0:	68 f7 00 00 00       	push   $0xf7
  jmp alltraps
801079a5:	e9 7d ef ff ff       	jmp    80106927 <alltraps>

801079aa <vector248>:
.globl vector248
vector248:
  pushl $0
801079aa:	6a 00                	push   $0x0
  pushl $248
801079ac:	68 f8 00 00 00       	push   $0xf8
  jmp alltraps
801079b1:	e9 71 ef ff ff       	jmp    80106927 <alltraps>

801079b6 <vector249>:
.globl vector249
vector249:
  pushl $0
801079b6:	6a 00                	push   $0x0
  pushl $249
801079b8:	68 f9 00 00 00       	push   $0xf9
  jmp alltraps
801079bd:	e9 65 ef ff ff       	jmp    80106927 <alltraps>

801079c2 <vector250>:
.globl vector250
vector250:
  pushl $0
801079c2:	6a 00                	push   $0x0
  pushl $250
801079c4:	68 fa 00 00 00       	push   $0xfa
  jmp alltraps
801079c9:	e9 59 ef ff ff       	jmp    80106927 <alltraps>

801079ce <vector251>:
.globl vector251
vector251:
  pushl $0
801079ce:	6a 00                	push   $0x0
  pushl $251
801079d0:	68 fb 00 00 00       	push   $0xfb
  jmp alltraps
801079d5:	e9 4d ef ff ff       	jmp    80106927 <alltraps>

801079da <vector252>:
.globl vector252
vector252:
  pushl $0
801079da:	6a 00                	push   $0x0
  pushl $252
801079dc:	68 fc 00 00 00       	push   $0xfc
  jmp alltraps
801079e1:	e9 41 ef ff ff       	jmp    80106927 <alltraps>

801079e6 <vector253>:
.globl vector253
vector253:
  pushl $0
801079e6:	6a 00                	push   $0x0
  pushl $253
801079e8:	68 fd 00 00 00       	push   $0xfd
  jmp alltraps
801079ed:	e9 35 ef ff ff       	jmp    80106927 <alltraps>

801079f2 <vector254>:
.globl vector254
vector254:
  pushl $0
801079f2:	6a 00                	push   $0x0
  pushl $254
801079f4:	68 fe 00 00 00       	push   $0xfe
  jmp alltraps
801079f9:	e9 29 ef ff ff       	jmp    80106927 <alltraps>

801079fe <vector255>:
.globl vector255
vector255:
  pushl $0
801079fe:	6a 00                	push   $0x0
  pushl $255
80107a00:	68 ff 00 00 00       	push   $0xff
  jmp alltraps
80107a05:	e9 1d ef ff ff       	jmp    80106927 <alltraps>

80107a0a <lgdt>:
{
80107a0a:	55                   	push   %ebp
80107a0b:	89 e5                	mov    %esp,%ebp
80107a0d:	83 ec 10             	sub    $0x10,%esp
  pd[0] = size-1;
80107a10:	8b 45 0c             	mov    0xc(%ebp),%eax
80107a13:	83 e8 01             	sub    $0x1,%eax
80107a16:	66 89 45 fa          	mov    %ax,-0x6(%ebp)
  pd[1] = (uint)p;
80107a1a:	8b 45 08             	mov    0x8(%ebp),%eax
80107a1d:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  pd[2] = (uint)p >> 16;
80107a21:	8b 45 08             	mov    0x8(%ebp),%eax
80107a24:	c1 e8 10             	shr    $0x10,%eax
80107a27:	66 89 45 fe          	mov    %ax,-0x2(%ebp)
  asm volatile("lgdt (%0)" : : "r" (pd));
80107a2b:	8d 45 fa             	lea    -0x6(%ebp),%eax
80107a2e:	0f 01 10             	lgdtl  (%eax)
}
80107a31:	90                   	nop
80107a32:	c9                   	leave  
80107a33:	c3                   	ret    

80107a34 <ltr>:
{
80107a34:	55                   	push   %ebp
80107a35:	89 e5                	mov    %esp,%ebp
80107a37:	83 ec 04             	sub    $0x4,%esp
80107a3a:	8b 45 08             	mov    0x8(%ebp),%eax
80107a3d:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  asm volatile("ltr %0" : : "r" (sel));
80107a41:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
80107a45:	0f 00 d8             	ltr    %ax
}
80107a48:	90                   	nop
80107a49:	c9                   	leave  
80107a4a:	c3                   	ret    

80107a4b <loadgs>:
{
80107a4b:	55                   	push   %ebp
80107a4c:	89 e5                	mov    %esp,%ebp
80107a4e:	83 ec 04             	sub    $0x4,%esp
80107a51:	8b 45 08             	mov    0x8(%ebp),%eax
80107a54:	66 89 45 fc          	mov    %ax,-0x4(%ebp)
  asm volatile("movw %0, %%gs" : : "r" (v));
80107a58:	0f b7 45 fc          	movzwl -0x4(%ebp),%eax
80107a5c:	8e e8                	mov    %eax,%gs
}
80107a5e:	90                   	nop
80107a5f:	c9                   	leave  
80107a60:	c3                   	ret    

80107a61 <lcr3>:
{
80107a61:	55                   	push   %ebp
80107a62:	89 e5                	mov    %esp,%ebp
  asm volatile("movl %0,%%cr3" : : "r" (val));
80107a64:	8b 45 08             	mov    0x8(%ebp),%eax
80107a67:	0f 22 d8             	mov    %eax,%cr3
}
80107a6a:	90                   	nop
80107a6b:	5d                   	pop    %ebp
80107a6c:	c3                   	ret    

80107a6d <v2p>:
static inline uint v2p(void *a) { return ((uint) (a))  - KERNBASE; }
80107a6d:	55                   	push   %ebp
80107a6e:	89 e5                	mov    %esp,%ebp
80107a70:	8b 45 08             	mov    0x8(%ebp),%eax
80107a73:	05 00 00 00 80       	add    $0x80000000,%eax
80107a78:	5d                   	pop    %ebp
80107a79:	c3                   	ret    

80107a7a <p2v>:
static inline void *p2v(uint a) { return (void *) ((a) + KERNBASE); }
80107a7a:	55                   	push   %ebp
80107a7b:	89 e5                	mov    %esp,%ebp
80107a7d:	8b 45 08             	mov    0x8(%ebp),%eax
80107a80:	05 00 00 00 80       	add    $0x80000000,%eax
80107a85:	5d                   	pop    %ebp
80107a86:	c3                   	ret    

80107a87 <seginit>:

// Set up CPU's kernel segment descriptors.
// Run once on entry on each CPU.
void
seginit(void)
{
80107a87:	f3 0f 1e fb          	endbr32 
80107a8b:	55                   	push   %ebp
80107a8c:	89 e5                	mov    %esp,%ebp
80107a8e:	53                   	push   %ebx
80107a8f:	83 ec 14             	sub    $0x14,%esp

  // Map "logical" addresses to virtual addresses using identity map.
  // Cannot share a CODE descriptor for both kernel and user
  // because it would have to have DPL_USR, but the CPU forbids
  // an interrupt from CPL=0 to DPL=3.
  c = &cpus[cpunum()];
80107a92:	e8 5d b6 ff ff       	call   801030f4 <cpunum>
80107a97:	69 c0 bc 00 00 00    	imul   $0xbc,%eax,%eax
80107a9d:	05 60 23 11 80       	add    $0x80112360,%eax
80107aa2:	89 45 f4             	mov    %eax,-0xc(%ebp)
  c->gdt[SEG_KCODE] = SEG(STA_X|STA_R, 0, 0xffffffff, 0);
80107aa5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107aa8:	66 c7 40 78 ff ff    	movw   $0xffff,0x78(%eax)
80107aae:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ab1:	66 c7 40 7a 00 00    	movw   $0x0,0x7a(%eax)
80107ab7:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107aba:	c6 40 7c 00          	movb   $0x0,0x7c(%eax)
80107abe:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ac1:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
80107ac5:	83 e2 f0             	and    $0xfffffff0,%edx
80107ac8:	83 ca 0a             	or     $0xa,%edx
80107acb:	88 50 7d             	mov    %dl,0x7d(%eax)
80107ace:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ad1:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
80107ad5:	83 ca 10             	or     $0x10,%edx
80107ad8:	88 50 7d             	mov    %dl,0x7d(%eax)
80107adb:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ade:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
80107ae2:	83 e2 9f             	and    $0xffffff9f,%edx
80107ae5:	88 50 7d             	mov    %dl,0x7d(%eax)
80107ae8:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107aeb:	0f b6 50 7d          	movzbl 0x7d(%eax),%edx
80107aef:	83 ca 80             	or     $0xffffff80,%edx
80107af2:	88 50 7d             	mov    %dl,0x7d(%eax)
80107af5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107af8:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
80107afc:	83 ca 0f             	or     $0xf,%edx
80107aff:	88 50 7e             	mov    %dl,0x7e(%eax)
80107b02:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b05:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
80107b09:	83 e2 ef             	and    $0xffffffef,%edx
80107b0c:	88 50 7e             	mov    %dl,0x7e(%eax)
80107b0f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b12:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
80107b16:	83 e2 df             	and    $0xffffffdf,%edx
80107b19:	88 50 7e             	mov    %dl,0x7e(%eax)
80107b1c:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b1f:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
80107b23:	83 ca 40             	or     $0x40,%edx
80107b26:	88 50 7e             	mov    %dl,0x7e(%eax)
80107b29:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b2c:	0f b6 50 7e          	movzbl 0x7e(%eax),%edx
80107b30:	83 ca 80             	or     $0xffffff80,%edx
80107b33:	88 50 7e             	mov    %dl,0x7e(%eax)
80107b36:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b39:	c6 40 7f 00          	movb   $0x0,0x7f(%eax)
  c->gdt[SEG_KDATA] = SEG(STA_W, 0, 0xffffffff, 0);
80107b3d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b40:	66 c7 80 80 00 00 00 	movw   $0xffff,0x80(%eax)
80107b47:	ff ff 
80107b49:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b4c:	66 c7 80 82 00 00 00 	movw   $0x0,0x82(%eax)
80107b53:	00 00 
80107b55:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b58:	c6 80 84 00 00 00 00 	movb   $0x0,0x84(%eax)
80107b5f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b62:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
80107b69:	83 e2 f0             	and    $0xfffffff0,%edx
80107b6c:	83 ca 02             	or     $0x2,%edx
80107b6f:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
80107b75:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b78:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
80107b7f:	83 ca 10             	or     $0x10,%edx
80107b82:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
80107b88:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b8b:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
80107b92:	83 e2 9f             	and    $0xffffff9f,%edx
80107b95:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
80107b9b:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107b9e:	0f b6 90 85 00 00 00 	movzbl 0x85(%eax),%edx
80107ba5:	83 ca 80             	or     $0xffffff80,%edx
80107ba8:	88 90 85 00 00 00    	mov    %dl,0x85(%eax)
80107bae:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107bb1:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
80107bb8:	83 ca 0f             	or     $0xf,%edx
80107bbb:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107bc1:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107bc4:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
80107bcb:	83 e2 ef             	and    $0xffffffef,%edx
80107bce:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107bd4:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107bd7:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
80107bde:	83 e2 df             	and    $0xffffffdf,%edx
80107be1:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107be7:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107bea:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
80107bf1:	83 ca 40             	or     $0x40,%edx
80107bf4:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107bfa:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107bfd:	0f b6 90 86 00 00 00 	movzbl 0x86(%eax),%edx
80107c04:	83 ca 80             	or     $0xffffff80,%edx
80107c07:	88 90 86 00 00 00    	mov    %dl,0x86(%eax)
80107c0d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107c10:	c6 80 87 00 00 00 00 	movb   $0x0,0x87(%eax)
  c->gdt[SEG_UCODE] = SEG(STA_X|STA_R, 0, 0xffffffff, DPL_USER);
80107c17:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107c1a:	66 c7 80 90 00 00 00 	movw   $0xffff,0x90(%eax)
80107c21:	ff ff 
80107c23:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107c26:	66 c7 80 92 00 00 00 	movw   $0x0,0x92(%eax)
80107c2d:	00 00 
80107c2f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107c32:	c6 80 94 00 00 00 00 	movb   $0x0,0x94(%eax)
80107c39:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107c3c:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
80107c43:	83 e2 f0             	and    $0xfffffff0,%edx
80107c46:	83 ca 0a             	or     $0xa,%edx
80107c49:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
80107c4f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107c52:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
80107c59:	83 ca 10             	or     $0x10,%edx
80107c5c:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
80107c62:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107c65:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
80107c6c:	83 ca 60             	or     $0x60,%edx
80107c6f:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
80107c75:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107c78:	0f b6 90 95 00 00 00 	movzbl 0x95(%eax),%edx
80107c7f:	83 ca 80             	or     $0xffffff80,%edx
80107c82:	88 90 95 00 00 00    	mov    %dl,0x95(%eax)
80107c88:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107c8b:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107c92:	83 ca 0f             	or     $0xf,%edx
80107c95:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
80107c9b:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107c9e:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107ca5:	83 e2 ef             	and    $0xffffffef,%edx
80107ca8:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
80107cae:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107cb1:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107cb8:	83 e2 df             	and    $0xffffffdf,%edx
80107cbb:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
80107cc1:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107cc4:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107ccb:	83 ca 40             	or     $0x40,%edx
80107cce:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
80107cd4:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107cd7:	0f b6 90 96 00 00 00 	movzbl 0x96(%eax),%edx
80107cde:	83 ca 80             	or     $0xffffff80,%edx
80107ce1:	88 90 96 00 00 00    	mov    %dl,0x96(%eax)
80107ce7:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107cea:	c6 80 97 00 00 00 00 	movb   $0x0,0x97(%eax)
  c->gdt[SEG_UDATA] = SEG(STA_W, 0, 0xffffffff, DPL_USER);
80107cf1:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107cf4:	66 c7 80 98 00 00 00 	movw   $0xffff,0x98(%eax)
80107cfb:	ff ff 
80107cfd:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d00:	66 c7 80 9a 00 00 00 	movw   $0x0,0x9a(%eax)
80107d07:	00 00 
80107d09:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d0c:	c6 80 9c 00 00 00 00 	movb   $0x0,0x9c(%eax)
80107d13:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d16:	0f b6 90 9d 00 00 00 	movzbl 0x9d(%eax),%edx
80107d1d:	83 e2 f0             	and    $0xfffffff0,%edx
80107d20:	83 ca 02             	or     $0x2,%edx
80107d23:	88 90 9d 00 00 00    	mov    %dl,0x9d(%eax)
80107d29:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d2c:	0f b6 90 9d 00 00 00 	movzbl 0x9d(%eax),%edx
80107d33:	83 ca 10             	or     $0x10,%edx
80107d36:	88 90 9d 00 00 00    	mov    %dl,0x9d(%eax)
80107d3c:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d3f:	0f b6 90 9d 00 00 00 	movzbl 0x9d(%eax),%edx
80107d46:	83 ca 60             	or     $0x60,%edx
80107d49:	88 90 9d 00 00 00    	mov    %dl,0x9d(%eax)
80107d4f:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d52:	0f b6 90 9d 00 00 00 	movzbl 0x9d(%eax),%edx
80107d59:	83 ca 80             	or     $0xffffff80,%edx
80107d5c:	88 90 9d 00 00 00    	mov    %dl,0x9d(%eax)
80107d62:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d65:	0f b6 90 9e 00 00 00 	movzbl 0x9e(%eax),%edx
80107d6c:	83 ca 0f             	or     $0xf,%edx
80107d6f:	88 90 9e 00 00 00    	mov    %dl,0x9e(%eax)
80107d75:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d78:	0f b6 90 9e 00 00 00 	movzbl 0x9e(%eax),%edx
80107d7f:	83 e2 ef             	and    $0xffffffef,%edx
80107d82:	88 90 9e 00 00 00    	mov    %dl,0x9e(%eax)
80107d88:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d8b:	0f b6 90 9e 00 00 00 	movzbl 0x9e(%eax),%edx
80107d92:	83 e2 df             	and    $0xffffffdf,%edx
80107d95:	88 90 9e 00 00 00    	mov    %dl,0x9e(%eax)
80107d9b:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107d9e:	0f b6 90 9e 00 00 00 	movzbl 0x9e(%eax),%edx
80107da5:	83 ca 40             	or     $0x40,%edx
80107da8:	88 90 9e 00 00 00    	mov    %dl,0x9e(%eax)
80107dae:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107db1:	0f b6 90 9e 00 00 00 	movzbl 0x9e(%eax),%edx
80107db8:	83 ca 80             	or     $0xffffff80,%edx
80107dbb:	88 90 9e 00 00 00    	mov    %dl,0x9e(%eax)
80107dc1:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107dc4:	c6 80 9f 00 00 00 00 	movb   $0x0,0x9f(%eax)

  // Map cpu, and curproc
  c->gdt[SEG_KCPU] = SEG(STA_W, &c->cpu, 8, 0);
80107dcb:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107dce:	05 b4 00 00 00       	add    $0xb4,%eax
80107dd3:	89 c3                	mov    %eax,%ebx
80107dd5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107dd8:	05 b4 00 00 00       	add    $0xb4,%eax
80107ddd:	c1 e8 10             	shr    $0x10,%eax
80107de0:	89 c2                	mov    %eax,%edx
80107de2:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107de5:	05 b4 00 00 00       	add    $0xb4,%eax
80107dea:	c1 e8 18             	shr    $0x18,%eax
80107ded:	89 c1                	mov    %eax,%ecx
80107def:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107df2:	66 c7 80 88 00 00 00 	movw   $0x0,0x88(%eax)
80107df9:	00 00 
80107dfb:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107dfe:	66 89 98 8a 00 00 00 	mov    %bx,0x8a(%eax)
80107e05:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e08:	88 90 8c 00 00 00    	mov    %dl,0x8c(%eax)
80107e0e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e11:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
80107e18:	83 e2 f0             	and    $0xfffffff0,%edx
80107e1b:	83 ca 02             	or     $0x2,%edx
80107e1e:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
80107e24:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e27:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
80107e2e:	83 ca 10             	or     $0x10,%edx
80107e31:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
80107e37:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e3a:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
80107e41:	83 e2 9f             	and    $0xffffff9f,%edx
80107e44:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
80107e4a:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e4d:	0f b6 90 8d 00 00 00 	movzbl 0x8d(%eax),%edx
80107e54:	83 ca 80             	or     $0xffffff80,%edx
80107e57:	88 90 8d 00 00 00    	mov    %dl,0x8d(%eax)
80107e5d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e60:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
80107e67:	83 e2 f0             	and    $0xfffffff0,%edx
80107e6a:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
80107e70:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e73:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
80107e7a:	83 e2 ef             	and    $0xffffffef,%edx
80107e7d:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
80107e83:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e86:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
80107e8d:	83 e2 df             	and    $0xffffffdf,%edx
80107e90:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
80107e96:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107e99:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
80107ea0:	83 ca 40             	or     $0x40,%edx
80107ea3:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
80107ea9:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107eac:	0f b6 90 8e 00 00 00 	movzbl 0x8e(%eax),%edx
80107eb3:	83 ca 80             	or     $0xffffff80,%edx
80107eb6:	88 90 8e 00 00 00    	mov    %dl,0x8e(%eax)
80107ebc:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ebf:	88 88 8f 00 00 00    	mov    %cl,0x8f(%eax)

  lgdt(c->gdt, sizeof(c->gdt));
80107ec5:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ec8:	83 c0 70             	add    $0x70,%eax
80107ecb:	83 ec 08             	sub    $0x8,%esp
80107ece:	6a 38                	push   $0x38
80107ed0:	50                   	push   %eax
80107ed1:	e8 34 fb ff ff       	call   80107a0a <lgdt>
80107ed6:	83 c4 10             	add    $0x10,%esp
  loadgs(SEG_KCPU << 3);
80107ed9:	83 ec 0c             	sub    $0xc,%esp
80107edc:	6a 18                	push   $0x18
80107ede:	e8 68 fb ff ff       	call   80107a4b <loadgs>
80107ee3:	83 c4 10             	add    $0x10,%esp
  
  // Initialize cpu-local storage.
  cpu = c;
80107ee6:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107ee9:	65 a3 00 00 00 00    	mov    %eax,%gs:0x0
  proc = 0;
80107eef:	65 c7 05 04 00 00 00 	movl   $0x0,%gs:0x4
80107ef6:	00 00 00 00 
}
80107efa:	90                   	nop
80107efb:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80107efe:	c9                   	leave  
80107eff:	c3                   	ret    

80107f00 <walkpgdir>:
// Return the address of the PTE in page table pgdir
// that corresponds to virtual address va.  If alloc!=0,
// create any required page table pages.
static pte_t *
walkpgdir(pde_t *pgdir, const void *va, int alloc)
{
80107f00:	f3 0f 1e fb          	endbr32 
80107f04:	55                   	push   %ebp
80107f05:	89 e5                	mov    %esp,%ebp
80107f07:	83 ec 18             	sub    $0x18,%esp
  pde_t *pde;
  pte_t *pgtab;

  pde = &pgdir[PDX(va)];
80107f0a:	8b 45 0c             	mov    0xc(%ebp),%eax
80107f0d:	c1 e8 16             	shr    $0x16,%eax
80107f10:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80107f17:	8b 45 08             	mov    0x8(%ebp),%eax
80107f1a:	01 d0                	add    %edx,%eax
80107f1c:	89 45 f0             	mov    %eax,-0x10(%ebp)
  if(*pde & PTE_P){
80107f1f:	8b 45 f0             	mov    -0x10(%ebp),%eax
80107f22:	8b 00                	mov    (%eax),%eax
80107f24:	83 e0 01             	and    $0x1,%eax
80107f27:	85 c0                	test   %eax,%eax
80107f29:	74 18                	je     80107f43 <walkpgdir+0x43>
    pgtab = (pte_t*)p2v(PTE_ADDR(*pde));
80107f2b:	8b 45 f0             	mov    -0x10(%ebp),%eax
80107f2e:	8b 00                	mov    (%eax),%eax
80107f30:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107f35:	50                   	push   %eax
80107f36:	e8 3f fb ff ff       	call   80107a7a <p2v>
80107f3b:	83 c4 04             	add    $0x4,%esp
80107f3e:	89 45 f4             	mov    %eax,-0xc(%ebp)
80107f41:	eb 48                	jmp    80107f8b <walkpgdir+0x8b>
  } else {
    if(!alloc || (pgtab = (pte_t*)kalloc()) == 0)
80107f43:	83 7d 10 00          	cmpl   $0x0,0x10(%ebp)
80107f47:	74 0e                	je     80107f57 <walkpgdir+0x57>
80107f49:	e8 29 ae ff ff       	call   80102d77 <kalloc>
80107f4e:	89 45 f4             	mov    %eax,-0xc(%ebp)
80107f51:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
80107f55:	75 07                	jne    80107f5e <walkpgdir+0x5e>
      return 0;
80107f57:	b8 00 00 00 00       	mov    $0x0,%eax
80107f5c:	eb 44                	jmp    80107fa2 <walkpgdir+0xa2>
    // Make sure all those PTE_P bits are zero.
    memset(pgtab, 0, PGSIZE);
80107f5e:	83 ec 04             	sub    $0x4,%esp
80107f61:	68 00 10 00 00       	push   $0x1000
80107f66:	6a 00                	push   $0x0
80107f68:	ff 75 f4             	pushl  -0xc(%ebp)
80107f6b:	e8 59 d5 ff ff       	call   801054c9 <memset>
80107f70:	83 c4 10             	add    $0x10,%esp
    // The permissions here are overly generous, but they can
    // be further restricted by the permissions in the page table 
    // entries, if necessary.
    *pde = v2p(pgtab) | PTE_P | PTE_W | PTE_U;
80107f73:	83 ec 0c             	sub    $0xc,%esp
80107f76:	ff 75 f4             	pushl  -0xc(%ebp)
80107f79:	e8 ef fa ff ff       	call   80107a6d <v2p>
80107f7e:	83 c4 10             	add    $0x10,%esp
80107f81:	83 c8 07             	or     $0x7,%eax
80107f84:	89 c2                	mov    %eax,%edx
80107f86:	8b 45 f0             	mov    -0x10(%ebp),%eax
80107f89:	89 10                	mov    %edx,(%eax)
  }
  return &pgtab[PTX(va)];
80107f8b:	8b 45 0c             	mov    0xc(%ebp),%eax
80107f8e:	c1 e8 0c             	shr    $0xc,%eax
80107f91:	25 ff 03 00 00       	and    $0x3ff,%eax
80107f96:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
80107f9d:	8b 45 f4             	mov    -0xc(%ebp),%eax
80107fa0:	01 d0                	add    %edx,%eax
}
80107fa2:	c9                   	leave  
80107fa3:	c3                   	ret    

80107fa4 <mappages>:
// Create PTEs for virtual addresses starting at va that refer to
// physical addresses starting at pa. va and size might not
// be page-aligned.
static int
mappages(pde_t *pgdir, void *va, uint size, uint pa, int perm)
{
80107fa4:	f3 0f 1e fb          	endbr32 
80107fa8:	55                   	push   %ebp
80107fa9:	89 e5                	mov    %esp,%ebp
80107fab:	83 ec 18             	sub    $0x18,%esp
  char *a, *last;
  pte_t *pte;
  
  a = (char*)PGROUNDDOWN((uint)va);
80107fae:	8b 45 0c             	mov    0xc(%ebp),%eax
80107fb1:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107fb6:	89 45 f4             	mov    %eax,-0xc(%ebp)
  last = (char*)PGROUNDDOWN(((uint)va) + size - 1);
80107fb9:	8b 55 0c             	mov    0xc(%ebp),%edx
80107fbc:	8b 45 10             	mov    0x10(%ebp),%eax
80107fbf:	01 d0                	add    %edx,%eax
80107fc1:	83 e8 01             	sub    $0x1,%eax
80107fc4:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80107fc9:	89 45 f0             	mov    %eax,-0x10(%ebp)
  for(;;){
    if((pte = walkpgdir(pgdir, a, 1)) == 0)
80107fcc:	83 ec 04             	sub    $0x4,%esp
80107fcf:	6a 01                	push   $0x1
80107fd1:	ff 75 f4             	pushl  -0xc(%ebp)
80107fd4:	ff 75 08             	pushl  0x8(%ebp)
80107fd7:	e8 24 ff ff ff       	call   80107f00 <walkpgdir>
80107fdc:	83 c4 10             	add    $0x10,%esp
80107fdf:	89 45 ec             	mov    %eax,-0x14(%ebp)
80107fe2:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80107fe6:	75 07                	jne    80107fef <mappages+0x4b>
      return -1;
80107fe8:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80107fed:	eb 47                	jmp    80108036 <mappages+0x92>
    if(*pte & PTE_P)
80107fef:	8b 45 ec             	mov    -0x14(%ebp),%eax
80107ff2:	8b 00                	mov    (%eax),%eax
80107ff4:	83 e0 01             	and    $0x1,%eax
80107ff7:	85 c0                	test   %eax,%eax
80107ff9:	74 0d                	je     80108008 <mappages+0x64>
      panic("remap");
80107ffb:	83 ec 0c             	sub    $0xc,%esp
80107ffe:	68 a0 8e 10 80       	push   $0x80108ea0
80108003:	e8 8f 85 ff ff       	call   80100597 <panic>
    *pte = pa | perm | PTE_P;
80108008:	8b 45 18             	mov    0x18(%ebp),%eax
8010800b:	0b 45 14             	or     0x14(%ebp),%eax
8010800e:	83 c8 01             	or     $0x1,%eax
80108011:	89 c2                	mov    %eax,%edx
80108013:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108016:	89 10                	mov    %edx,(%eax)
    if(a == last)
80108018:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010801b:	3b 45 f0             	cmp    -0x10(%ebp),%eax
8010801e:	74 10                	je     80108030 <mappages+0x8c>
      break;
    a += PGSIZE;
80108020:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
    pa += PGSIZE;
80108027:	81 45 14 00 10 00 00 	addl   $0x1000,0x14(%ebp)
    if((pte = walkpgdir(pgdir, a, 1)) == 0)
8010802e:	eb 9c                	jmp    80107fcc <mappages+0x28>
      break;
80108030:	90                   	nop
  }
  return 0;
80108031:	b8 00 00 00 00       	mov    $0x0,%eax
}
80108036:	c9                   	leave  
80108037:	c3                   	ret    

80108038 <setupkvm>:
};

// Set up kernel part of a page table.
pde_t*
setupkvm(void)
{
80108038:	f3 0f 1e fb          	endbr32 
8010803c:	55                   	push   %ebp
8010803d:	89 e5                	mov    %esp,%ebp
8010803f:	53                   	push   %ebx
80108040:	83 ec 14             	sub    $0x14,%esp
  pde_t *pgdir;
  struct kmap *k;

  if((pgdir = (pde_t*)kalloc()) == 0)
80108043:	e8 2f ad ff ff       	call   80102d77 <kalloc>
80108048:	89 45 f0             	mov    %eax,-0x10(%ebp)
8010804b:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
8010804f:	75 0a                	jne    8010805b <setupkvm+0x23>
    return 0;
80108051:	b8 00 00 00 00       	mov    $0x0,%eax
80108056:	e9 8e 00 00 00       	jmp    801080e9 <setupkvm+0xb1>
  memset(pgdir, 0, PGSIZE);
8010805b:	83 ec 04             	sub    $0x4,%esp
8010805e:	68 00 10 00 00       	push   $0x1000
80108063:	6a 00                	push   $0x0
80108065:	ff 75 f0             	pushl  -0x10(%ebp)
80108068:	e8 5c d4 ff ff       	call   801054c9 <memset>
8010806d:	83 c4 10             	add    $0x10,%esp
  if (p2v(PHYSTOP) > (void*)DEVSPACE)
80108070:	83 ec 0c             	sub    $0xc,%esp
80108073:	68 00 00 00 0e       	push   $0xe000000
80108078:	e8 fd f9 ff ff       	call   80107a7a <p2v>
8010807d:	83 c4 10             	add    $0x10,%esp
80108080:	3d 00 00 00 fe       	cmp    $0xfe000000,%eax
80108085:	76 0d                	jbe    80108094 <setupkvm+0x5c>
    panic("PHYSTOP too high");
80108087:	83 ec 0c             	sub    $0xc,%esp
8010808a:	68 a6 8e 10 80       	push   $0x80108ea6
8010808f:	e8 03 85 ff ff       	call   80100597 <panic>
  for(k = kmap; k < &kmap[NELEM(kmap)]; k++)
80108094:	c7 45 f4 a0 b4 10 80 	movl   $0x8010b4a0,-0xc(%ebp)
8010809b:	eb 40                	jmp    801080dd <setupkvm+0xa5>
    if(mappages(pgdir, k->virt, k->phys_end - k->phys_start, 
8010809d:	8b 45 f4             	mov    -0xc(%ebp),%eax
801080a0:	8b 48 0c             	mov    0xc(%eax),%ecx
                (uint)k->phys_start, k->perm) < 0)
801080a3:	8b 45 f4             	mov    -0xc(%ebp),%eax
801080a6:	8b 50 04             	mov    0x4(%eax),%edx
    if(mappages(pgdir, k->virt, k->phys_end - k->phys_start, 
801080a9:	8b 45 f4             	mov    -0xc(%ebp),%eax
801080ac:	8b 58 08             	mov    0x8(%eax),%ebx
801080af:	8b 45 f4             	mov    -0xc(%ebp),%eax
801080b2:	8b 40 04             	mov    0x4(%eax),%eax
801080b5:	29 c3                	sub    %eax,%ebx
801080b7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801080ba:	8b 00                	mov    (%eax),%eax
801080bc:	83 ec 0c             	sub    $0xc,%esp
801080bf:	51                   	push   %ecx
801080c0:	52                   	push   %edx
801080c1:	53                   	push   %ebx
801080c2:	50                   	push   %eax
801080c3:	ff 75 f0             	pushl  -0x10(%ebp)
801080c6:	e8 d9 fe ff ff       	call   80107fa4 <mappages>
801080cb:	83 c4 20             	add    $0x20,%esp
801080ce:	85 c0                	test   %eax,%eax
801080d0:	79 07                	jns    801080d9 <setupkvm+0xa1>
      return 0;
801080d2:	b8 00 00 00 00       	mov    $0x0,%eax
801080d7:	eb 10                	jmp    801080e9 <setupkvm+0xb1>
  for(k = kmap; k < &kmap[NELEM(kmap)]; k++)
801080d9:	83 45 f4 10          	addl   $0x10,-0xc(%ebp)
801080dd:	81 7d f4 e0 b4 10 80 	cmpl   $0x8010b4e0,-0xc(%ebp)
801080e4:	72 b7                	jb     8010809d <setupkvm+0x65>
  return pgdir;
801080e6:	8b 45 f0             	mov    -0x10(%ebp),%eax
}
801080e9:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801080ec:	c9                   	leave  
801080ed:	c3                   	ret    

801080ee <kvmalloc>:

// Allocate one page table for the machine for the kernel address
// space for scheduler processes.
void
kvmalloc(void)
{
801080ee:	f3 0f 1e fb          	endbr32 
801080f2:	55                   	push   %ebp
801080f3:	89 e5                	mov    %esp,%ebp
801080f5:	83 ec 08             	sub    $0x8,%esp
  kpgdir = setupkvm();
801080f8:	e8 3b ff ff ff       	call   80108038 <setupkvm>
801080fd:	a3 38 51 11 80       	mov    %eax,0x80115138
  switchkvm();
80108102:	e8 03 00 00 00       	call   8010810a <switchkvm>
}
80108107:	90                   	nop
80108108:	c9                   	leave  
80108109:	c3                   	ret    

8010810a <switchkvm>:

// Switch h/w page table register to the kernel-only page table,
// for when no process is running.
void
switchkvm(void)
{
8010810a:	f3 0f 1e fb          	endbr32 
8010810e:	55                   	push   %ebp
8010810f:	89 e5                	mov    %esp,%ebp
  lcr3(v2p(kpgdir));   // switch to the kernel page table
80108111:	a1 38 51 11 80       	mov    0x80115138,%eax
80108116:	50                   	push   %eax
80108117:	e8 51 f9 ff ff       	call   80107a6d <v2p>
8010811c:	83 c4 04             	add    $0x4,%esp
8010811f:	50                   	push   %eax
80108120:	e8 3c f9 ff ff       	call   80107a61 <lcr3>
80108125:	83 c4 04             	add    $0x4,%esp
}
80108128:	90                   	nop
80108129:	c9                   	leave  
8010812a:	c3                   	ret    

8010812b <switchuvm>:

// Switch TSS and h/w page table to correspond to process p.
void
switchuvm(struct proc *p)
{
8010812b:	f3 0f 1e fb          	endbr32 
8010812f:	55                   	push   %ebp
80108130:	89 e5                	mov    %esp,%ebp
80108132:	56                   	push   %esi
80108133:	53                   	push   %ebx
  pushcli();
80108134:	e8 82 d2 ff ff       	call   801053bb <pushcli>
  cpu->gdt[SEG_TSS] = SEG16(STS_T32A, &cpu->ts, sizeof(cpu->ts)-1, 0);
80108139:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
8010813f:	65 8b 15 00 00 00 00 	mov    %gs:0x0,%edx
80108146:	83 c2 08             	add    $0x8,%edx
80108149:	89 d6                	mov    %edx,%esi
8010814b:	65 8b 15 00 00 00 00 	mov    %gs:0x0,%edx
80108152:	83 c2 08             	add    $0x8,%edx
80108155:	c1 ea 10             	shr    $0x10,%edx
80108158:	89 d3                	mov    %edx,%ebx
8010815a:	65 8b 15 00 00 00 00 	mov    %gs:0x0,%edx
80108161:	83 c2 08             	add    $0x8,%edx
80108164:	c1 ea 18             	shr    $0x18,%edx
80108167:	89 d1                	mov    %edx,%ecx
80108169:	66 c7 80 a0 00 00 00 	movw   $0x67,0xa0(%eax)
80108170:	67 00 
80108172:	66 89 b0 a2 00 00 00 	mov    %si,0xa2(%eax)
80108179:	88 98 a4 00 00 00    	mov    %bl,0xa4(%eax)
8010817f:	0f b6 90 a5 00 00 00 	movzbl 0xa5(%eax),%edx
80108186:	83 e2 f0             	and    $0xfffffff0,%edx
80108189:	83 ca 09             	or     $0x9,%edx
8010818c:	88 90 a5 00 00 00    	mov    %dl,0xa5(%eax)
80108192:	0f b6 90 a5 00 00 00 	movzbl 0xa5(%eax),%edx
80108199:	83 ca 10             	or     $0x10,%edx
8010819c:	88 90 a5 00 00 00    	mov    %dl,0xa5(%eax)
801081a2:	0f b6 90 a5 00 00 00 	movzbl 0xa5(%eax),%edx
801081a9:	83 e2 9f             	and    $0xffffff9f,%edx
801081ac:	88 90 a5 00 00 00    	mov    %dl,0xa5(%eax)
801081b2:	0f b6 90 a5 00 00 00 	movzbl 0xa5(%eax),%edx
801081b9:	83 ca 80             	or     $0xffffff80,%edx
801081bc:	88 90 a5 00 00 00    	mov    %dl,0xa5(%eax)
801081c2:	0f b6 90 a6 00 00 00 	movzbl 0xa6(%eax),%edx
801081c9:	83 e2 f0             	and    $0xfffffff0,%edx
801081cc:	88 90 a6 00 00 00    	mov    %dl,0xa6(%eax)
801081d2:	0f b6 90 a6 00 00 00 	movzbl 0xa6(%eax),%edx
801081d9:	83 e2 ef             	and    $0xffffffef,%edx
801081dc:	88 90 a6 00 00 00    	mov    %dl,0xa6(%eax)
801081e2:	0f b6 90 a6 00 00 00 	movzbl 0xa6(%eax),%edx
801081e9:	83 e2 df             	and    $0xffffffdf,%edx
801081ec:	88 90 a6 00 00 00    	mov    %dl,0xa6(%eax)
801081f2:	0f b6 90 a6 00 00 00 	movzbl 0xa6(%eax),%edx
801081f9:	83 ca 40             	or     $0x40,%edx
801081fc:	88 90 a6 00 00 00    	mov    %dl,0xa6(%eax)
80108202:	0f b6 90 a6 00 00 00 	movzbl 0xa6(%eax),%edx
80108209:	83 e2 7f             	and    $0x7f,%edx
8010820c:	88 90 a6 00 00 00    	mov    %dl,0xa6(%eax)
80108212:	88 88 a7 00 00 00    	mov    %cl,0xa7(%eax)
  cpu->gdt[SEG_TSS].s = 0;
80108218:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
8010821e:	0f b6 90 a5 00 00 00 	movzbl 0xa5(%eax),%edx
80108225:	83 e2 ef             	and    $0xffffffef,%edx
80108228:	88 90 a5 00 00 00    	mov    %dl,0xa5(%eax)
  cpu->ts.ss0 = SEG_KDATA << 3;
8010822e:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
80108234:	66 c7 40 10 10 00    	movw   $0x10,0x10(%eax)
  cpu->ts.esp0 = (uint)proc->kstack + KSTACKSIZE;
8010823a:	65 a1 04 00 00 00    	mov    %gs:0x4,%eax
80108240:	8b 40 08             	mov    0x8(%eax),%eax
80108243:	89 c2                	mov    %eax,%edx
80108245:	65 a1 00 00 00 00    	mov    %gs:0x0,%eax
8010824b:	81 c2 00 10 00 00    	add    $0x1000,%edx
80108251:	89 50 0c             	mov    %edx,0xc(%eax)
  ltr(SEG_TSS << 3);
80108254:	83 ec 0c             	sub    $0xc,%esp
80108257:	6a 30                	push   $0x30
80108259:	e8 d6 f7 ff ff       	call   80107a34 <ltr>
8010825e:	83 c4 10             	add    $0x10,%esp
  if(p->pgdir == 0)
80108261:	8b 45 08             	mov    0x8(%ebp),%eax
80108264:	8b 40 04             	mov    0x4(%eax),%eax
80108267:	85 c0                	test   %eax,%eax
80108269:	75 0d                	jne    80108278 <switchuvm+0x14d>
    panic("switchuvm: no pgdir");
8010826b:	83 ec 0c             	sub    $0xc,%esp
8010826e:	68 b7 8e 10 80       	push   $0x80108eb7
80108273:	e8 1f 83 ff ff       	call   80100597 <panic>
  lcr3(v2p(p->pgdir));  // switch to new address space
80108278:	8b 45 08             	mov    0x8(%ebp),%eax
8010827b:	8b 40 04             	mov    0x4(%eax),%eax
8010827e:	83 ec 0c             	sub    $0xc,%esp
80108281:	50                   	push   %eax
80108282:	e8 e6 f7 ff ff       	call   80107a6d <v2p>
80108287:	83 c4 10             	add    $0x10,%esp
8010828a:	83 ec 0c             	sub    $0xc,%esp
8010828d:	50                   	push   %eax
8010828e:	e8 ce f7 ff ff       	call   80107a61 <lcr3>
80108293:	83 c4 10             	add    $0x10,%esp
  popcli();
80108296:	e8 69 d1 ff ff       	call   80105404 <popcli>
}
8010829b:	90                   	nop
8010829c:	8d 65 f8             	lea    -0x8(%ebp),%esp
8010829f:	5b                   	pop    %ebx
801082a0:	5e                   	pop    %esi
801082a1:	5d                   	pop    %ebp
801082a2:	c3                   	ret    

801082a3 <inituvm>:

// Load the initcode into address 0 of pgdir.
// sz must be less than a page.
void
inituvm(pde_t *pgdir, char *init, uint sz)
{
801082a3:	f3 0f 1e fb          	endbr32 
801082a7:	55                   	push   %ebp
801082a8:	89 e5                	mov    %esp,%ebp
801082aa:	83 ec 18             	sub    $0x18,%esp
  char *mem;
  
  if(sz >= PGSIZE)
801082ad:	81 7d 10 ff 0f 00 00 	cmpl   $0xfff,0x10(%ebp)
801082b4:	76 0d                	jbe    801082c3 <inituvm+0x20>
    panic("inituvm: more than a page");
801082b6:	83 ec 0c             	sub    $0xc,%esp
801082b9:	68 cb 8e 10 80       	push   $0x80108ecb
801082be:	e8 d4 82 ff ff       	call   80100597 <panic>
  mem = kalloc();
801082c3:	e8 af aa ff ff       	call   80102d77 <kalloc>
801082c8:	89 45 f4             	mov    %eax,-0xc(%ebp)
  memset(mem, 0, PGSIZE);
801082cb:	83 ec 04             	sub    $0x4,%esp
801082ce:	68 00 10 00 00       	push   $0x1000
801082d3:	6a 00                	push   $0x0
801082d5:	ff 75 f4             	pushl  -0xc(%ebp)
801082d8:	e8 ec d1 ff ff       	call   801054c9 <memset>
801082dd:	83 c4 10             	add    $0x10,%esp
  mappages(pgdir, 0, PGSIZE, v2p(mem), PTE_W|PTE_U);
801082e0:	83 ec 0c             	sub    $0xc,%esp
801082e3:	ff 75 f4             	pushl  -0xc(%ebp)
801082e6:	e8 82 f7 ff ff       	call   80107a6d <v2p>
801082eb:	83 c4 10             	add    $0x10,%esp
801082ee:	83 ec 0c             	sub    $0xc,%esp
801082f1:	6a 06                	push   $0x6
801082f3:	50                   	push   %eax
801082f4:	68 00 10 00 00       	push   $0x1000
801082f9:	6a 00                	push   $0x0
801082fb:	ff 75 08             	pushl  0x8(%ebp)
801082fe:	e8 a1 fc ff ff       	call   80107fa4 <mappages>
80108303:	83 c4 20             	add    $0x20,%esp
  memmove(mem, init, sz);
80108306:	83 ec 04             	sub    $0x4,%esp
80108309:	ff 75 10             	pushl  0x10(%ebp)
8010830c:	ff 75 0c             	pushl  0xc(%ebp)
8010830f:	ff 75 f4             	pushl  -0xc(%ebp)
80108312:	e8 79 d2 ff ff       	call   80105590 <memmove>
80108317:	83 c4 10             	add    $0x10,%esp
}
8010831a:	90                   	nop
8010831b:	c9                   	leave  
8010831c:	c3                   	ret    

8010831d <loaduvm>:

// Load a program segment into pgdir.  addr must be page-aligned
// and the pages from addr to addr+sz must already be mapped.
int
loaduvm(pde_t *pgdir, char *addr, struct inode *ip, uint offset, uint sz)
{
8010831d:	f3 0f 1e fb          	endbr32 
80108321:	55                   	push   %ebp
80108322:	89 e5                	mov    %esp,%ebp
80108324:	53                   	push   %ebx
80108325:	83 ec 14             	sub    $0x14,%esp
  uint i, pa, n;
  pte_t *pte;

  if((uint) addr % PGSIZE != 0)
80108328:	8b 45 0c             	mov    0xc(%ebp),%eax
8010832b:	25 ff 0f 00 00       	and    $0xfff,%eax
80108330:	85 c0                	test   %eax,%eax
80108332:	74 0d                	je     80108341 <loaduvm+0x24>
    panic("loaduvm: addr must be page aligned");
80108334:	83 ec 0c             	sub    $0xc,%esp
80108337:	68 e8 8e 10 80       	push   $0x80108ee8
8010833c:	e8 56 82 ff ff       	call   80100597 <panic>
  for(i = 0; i < sz; i += PGSIZE){
80108341:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80108348:	e9 95 00 00 00       	jmp    801083e2 <loaduvm+0xc5>
    if((pte = walkpgdir(pgdir, addr+i, 0)) == 0)
8010834d:	8b 55 0c             	mov    0xc(%ebp),%edx
80108350:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108353:	01 d0                	add    %edx,%eax
80108355:	83 ec 04             	sub    $0x4,%esp
80108358:	6a 00                	push   $0x0
8010835a:	50                   	push   %eax
8010835b:	ff 75 08             	pushl  0x8(%ebp)
8010835e:	e8 9d fb ff ff       	call   80107f00 <walkpgdir>
80108363:	83 c4 10             	add    $0x10,%esp
80108366:	89 45 ec             	mov    %eax,-0x14(%ebp)
80108369:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
8010836d:	75 0d                	jne    8010837c <loaduvm+0x5f>
      panic("loaduvm: address should exist");
8010836f:	83 ec 0c             	sub    $0xc,%esp
80108372:	68 0b 8f 10 80       	push   $0x80108f0b
80108377:	e8 1b 82 ff ff       	call   80100597 <panic>
    pa = PTE_ADDR(*pte);
8010837c:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010837f:	8b 00                	mov    (%eax),%eax
80108381:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80108386:	89 45 e8             	mov    %eax,-0x18(%ebp)
    if(sz - i < PGSIZE)
80108389:	8b 45 18             	mov    0x18(%ebp),%eax
8010838c:	2b 45 f4             	sub    -0xc(%ebp),%eax
8010838f:	3d ff 0f 00 00       	cmp    $0xfff,%eax
80108394:	77 0b                	ja     801083a1 <loaduvm+0x84>
      n = sz - i;
80108396:	8b 45 18             	mov    0x18(%ebp),%eax
80108399:	2b 45 f4             	sub    -0xc(%ebp),%eax
8010839c:	89 45 f0             	mov    %eax,-0x10(%ebp)
8010839f:	eb 07                	jmp    801083a8 <loaduvm+0x8b>
    else
      n = PGSIZE;
801083a1:	c7 45 f0 00 10 00 00 	movl   $0x1000,-0x10(%ebp)
    if(readi(ip, p2v(pa), offset+i, n) != n)
801083a8:	8b 55 14             	mov    0x14(%ebp),%edx
801083ab:	8b 45 f4             	mov    -0xc(%ebp),%eax
801083ae:	8d 1c 02             	lea    (%edx,%eax,1),%ebx
801083b1:	83 ec 0c             	sub    $0xc,%esp
801083b4:	ff 75 e8             	pushl  -0x18(%ebp)
801083b7:	e8 be f6 ff ff       	call   80107a7a <p2v>
801083bc:	83 c4 10             	add    $0x10,%esp
801083bf:	ff 75 f0             	pushl  -0x10(%ebp)
801083c2:	53                   	push   %ebx
801083c3:	50                   	push   %eax
801083c4:	ff 75 10             	pushl  0x10(%ebp)
801083c7:	e8 ca 9b ff ff       	call   80101f96 <readi>
801083cc:	83 c4 10             	add    $0x10,%esp
801083cf:	39 45 f0             	cmp    %eax,-0x10(%ebp)
801083d2:	74 07                	je     801083db <loaduvm+0xbe>
      return -1;
801083d4:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
801083d9:	eb 18                	jmp    801083f3 <loaduvm+0xd6>
  for(i = 0; i < sz; i += PGSIZE){
801083db:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
801083e2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801083e5:	3b 45 18             	cmp    0x18(%ebp),%eax
801083e8:	0f 82 5f ff ff ff    	jb     8010834d <loaduvm+0x30>
  }
  return 0;
801083ee:	b8 00 00 00 00       	mov    $0x0,%eax
}
801083f3:	8b 5d fc             	mov    -0x4(%ebp),%ebx
801083f6:	c9                   	leave  
801083f7:	c3                   	ret    

801083f8 <allocuvm>:

// Allocate page tables and physical memory to grow process from oldsz to
// newsz, which need not be page aligned.  Returns new size or 0 on error.
int
allocuvm(pde_t *pgdir, uint oldsz, uint newsz)
{
801083f8:	f3 0f 1e fb          	endbr32 
801083fc:	55                   	push   %ebp
801083fd:	89 e5                	mov    %esp,%ebp
801083ff:	83 ec 18             	sub    $0x18,%esp
  char *mem;
  uint a;

  if(newsz >= KERNBASE)
80108402:	8b 45 10             	mov    0x10(%ebp),%eax
80108405:	85 c0                	test   %eax,%eax
80108407:	79 0a                	jns    80108413 <allocuvm+0x1b>
    return 0;
80108409:	b8 00 00 00 00       	mov    $0x0,%eax
8010840e:	e9 ae 00 00 00       	jmp    801084c1 <allocuvm+0xc9>
  if(newsz < oldsz)
80108413:	8b 45 10             	mov    0x10(%ebp),%eax
80108416:	3b 45 0c             	cmp    0xc(%ebp),%eax
80108419:	73 08                	jae    80108423 <allocuvm+0x2b>
    return oldsz;
8010841b:	8b 45 0c             	mov    0xc(%ebp),%eax
8010841e:	e9 9e 00 00 00       	jmp    801084c1 <allocuvm+0xc9>

  a = PGROUNDUP(oldsz);
80108423:	8b 45 0c             	mov    0xc(%ebp),%eax
80108426:	05 ff 0f 00 00       	add    $0xfff,%eax
8010842b:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80108430:	89 45 f4             	mov    %eax,-0xc(%ebp)
  for(; a < newsz; a += PGSIZE){
80108433:	eb 7d                	jmp    801084b2 <allocuvm+0xba>
    mem = kalloc();
80108435:	e8 3d a9 ff ff       	call   80102d77 <kalloc>
8010843a:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(mem == 0){
8010843d:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80108441:	75 2b                	jne    8010846e <allocuvm+0x76>
      cprintf("allocuvm out of memory\n");
80108443:	83 ec 0c             	sub    $0xc,%esp
80108446:	68 29 8f 10 80       	push   $0x80108f29
8010844b:	e8 8e 7f ff ff       	call   801003de <cprintf>
80108450:	83 c4 10             	add    $0x10,%esp
      deallocuvm(pgdir, newsz, oldsz);
80108453:	83 ec 04             	sub    $0x4,%esp
80108456:	ff 75 0c             	pushl  0xc(%ebp)
80108459:	ff 75 10             	pushl  0x10(%ebp)
8010845c:	ff 75 08             	pushl  0x8(%ebp)
8010845f:	e8 5f 00 00 00       	call   801084c3 <deallocuvm>
80108464:	83 c4 10             	add    $0x10,%esp
      return 0;
80108467:	b8 00 00 00 00       	mov    $0x0,%eax
8010846c:	eb 53                	jmp    801084c1 <allocuvm+0xc9>
    }
    memset(mem, 0, PGSIZE);
8010846e:	83 ec 04             	sub    $0x4,%esp
80108471:	68 00 10 00 00       	push   $0x1000
80108476:	6a 00                	push   $0x0
80108478:	ff 75 f0             	pushl  -0x10(%ebp)
8010847b:	e8 49 d0 ff ff       	call   801054c9 <memset>
80108480:	83 c4 10             	add    $0x10,%esp
    mappages(pgdir, (char*)a, PGSIZE, v2p(mem), PTE_W|PTE_U);
80108483:	83 ec 0c             	sub    $0xc,%esp
80108486:	ff 75 f0             	pushl  -0x10(%ebp)
80108489:	e8 df f5 ff ff       	call   80107a6d <v2p>
8010848e:	83 c4 10             	add    $0x10,%esp
80108491:	8b 55 f4             	mov    -0xc(%ebp),%edx
80108494:	83 ec 0c             	sub    $0xc,%esp
80108497:	6a 06                	push   $0x6
80108499:	50                   	push   %eax
8010849a:	68 00 10 00 00       	push   $0x1000
8010849f:	52                   	push   %edx
801084a0:	ff 75 08             	pushl  0x8(%ebp)
801084a3:	e8 fc fa ff ff       	call   80107fa4 <mappages>
801084a8:	83 c4 20             	add    $0x20,%esp
  for(; a < newsz; a += PGSIZE){
801084ab:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
801084b2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801084b5:	3b 45 10             	cmp    0x10(%ebp),%eax
801084b8:	0f 82 77 ff ff ff    	jb     80108435 <allocuvm+0x3d>
  }
  return newsz;
801084be:	8b 45 10             	mov    0x10(%ebp),%eax
}
801084c1:	c9                   	leave  
801084c2:	c3                   	ret    

801084c3 <deallocuvm>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
int
deallocuvm(pde_t *pgdir, uint oldsz, uint newsz)
{
801084c3:	f3 0f 1e fb          	endbr32 
801084c7:	55                   	push   %ebp
801084c8:	89 e5                	mov    %esp,%ebp
801084ca:	83 ec 18             	sub    $0x18,%esp
  pte_t *pte;
  uint a, pa;

  if(newsz >= oldsz)
801084cd:	8b 45 10             	mov    0x10(%ebp),%eax
801084d0:	3b 45 0c             	cmp    0xc(%ebp),%eax
801084d3:	72 08                	jb     801084dd <deallocuvm+0x1a>
    return oldsz;
801084d5:	8b 45 0c             	mov    0xc(%ebp),%eax
801084d8:	e9 a5 00 00 00       	jmp    80108582 <deallocuvm+0xbf>

  a = PGROUNDUP(newsz);
801084dd:	8b 45 10             	mov    0x10(%ebp),%eax
801084e0:	05 ff 0f 00 00       	add    $0xfff,%eax
801084e5:	25 00 f0 ff ff       	and    $0xfffff000,%eax
801084ea:	89 45 f4             	mov    %eax,-0xc(%ebp)
  for(; a  < oldsz; a += PGSIZE){
801084ed:	e9 81 00 00 00       	jmp    80108573 <deallocuvm+0xb0>
    pte = walkpgdir(pgdir, (char*)a, 0);
801084f2:	8b 45 f4             	mov    -0xc(%ebp),%eax
801084f5:	83 ec 04             	sub    $0x4,%esp
801084f8:	6a 00                	push   $0x0
801084fa:	50                   	push   %eax
801084fb:	ff 75 08             	pushl  0x8(%ebp)
801084fe:	e8 fd f9 ff ff       	call   80107f00 <walkpgdir>
80108503:	83 c4 10             	add    $0x10,%esp
80108506:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(!pte)
80108509:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
8010850d:	75 09                	jne    80108518 <deallocuvm+0x55>
      a += (NPTENTRIES - 1) * PGSIZE;
8010850f:	81 45 f4 00 f0 3f 00 	addl   $0x3ff000,-0xc(%ebp)
80108516:	eb 54                	jmp    8010856c <deallocuvm+0xa9>
    else if((*pte & PTE_P) != 0){
80108518:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010851b:	8b 00                	mov    (%eax),%eax
8010851d:	83 e0 01             	and    $0x1,%eax
80108520:	85 c0                	test   %eax,%eax
80108522:	74 48                	je     8010856c <deallocuvm+0xa9>
      pa = PTE_ADDR(*pte);
80108524:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108527:	8b 00                	mov    (%eax),%eax
80108529:	25 00 f0 ff ff       	and    $0xfffff000,%eax
8010852e:	89 45 ec             	mov    %eax,-0x14(%ebp)
      if(pa == 0)
80108531:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
80108535:	75 0d                	jne    80108544 <deallocuvm+0x81>
        panic("kfree");
80108537:	83 ec 0c             	sub    $0xc,%esp
8010853a:	68 41 8f 10 80       	push   $0x80108f41
8010853f:	e8 53 80 ff ff       	call   80100597 <panic>
      char *v = p2v(pa);
80108544:	83 ec 0c             	sub    $0xc,%esp
80108547:	ff 75 ec             	pushl  -0x14(%ebp)
8010854a:	e8 2b f5 ff ff       	call   80107a7a <p2v>
8010854f:	83 c4 10             	add    $0x10,%esp
80108552:	89 45 e8             	mov    %eax,-0x18(%ebp)
      kfree(v);
80108555:	83 ec 0c             	sub    $0xc,%esp
80108558:	ff 75 e8             	pushl  -0x18(%ebp)
8010855b:	e8 76 a7 ff ff       	call   80102cd6 <kfree>
80108560:	83 c4 10             	add    $0x10,%esp
      *pte = 0;
80108563:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108566:	c7 00 00 00 00 00    	movl   $0x0,(%eax)
  for(; a  < oldsz; a += PGSIZE){
8010856c:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
80108573:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108576:	3b 45 0c             	cmp    0xc(%ebp),%eax
80108579:	0f 82 73 ff ff ff    	jb     801084f2 <deallocuvm+0x2f>
    }
  }
  return newsz;
8010857f:	8b 45 10             	mov    0x10(%ebp),%eax
}
80108582:	c9                   	leave  
80108583:	c3                   	ret    

80108584 <freevm>:

// Free a page table and all the physical memory pages
// in the user part.
void
freevm(pde_t *pgdir)
{
80108584:	f3 0f 1e fb          	endbr32 
80108588:	55                   	push   %ebp
80108589:	89 e5                	mov    %esp,%ebp
8010858b:	83 ec 18             	sub    $0x18,%esp
  uint i;

  if(pgdir == 0)
8010858e:	83 7d 08 00          	cmpl   $0x0,0x8(%ebp)
80108592:	75 0d                	jne    801085a1 <freevm+0x1d>
    panic("freevm: no pgdir");
80108594:	83 ec 0c             	sub    $0xc,%esp
80108597:	68 47 8f 10 80       	push   $0x80108f47
8010859c:	e8 f6 7f ff ff       	call   80100597 <panic>
  deallocuvm(pgdir, KERNBASE, 0);
801085a1:	83 ec 04             	sub    $0x4,%esp
801085a4:	6a 00                	push   $0x0
801085a6:	68 00 00 00 80       	push   $0x80000000
801085ab:	ff 75 08             	pushl  0x8(%ebp)
801085ae:	e8 10 ff ff ff       	call   801084c3 <deallocuvm>
801085b3:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < NPDENTRIES; i++){
801085b6:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
801085bd:	eb 4f                	jmp    8010860e <freevm+0x8a>
    if(pgdir[i] & PTE_P){
801085bf:	8b 45 f4             	mov    -0xc(%ebp),%eax
801085c2:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
801085c9:	8b 45 08             	mov    0x8(%ebp),%eax
801085cc:	01 d0                	add    %edx,%eax
801085ce:	8b 00                	mov    (%eax),%eax
801085d0:	83 e0 01             	and    $0x1,%eax
801085d3:	85 c0                	test   %eax,%eax
801085d5:	74 33                	je     8010860a <freevm+0x86>
      char * v = p2v(PTE_ADDR(pgdir[i]));
801085d7:	8b 45 f4             	mov    -0xc(%ebp),%eax
801085da:	8d 14 85 00 00 00 00 	lea    0x0(,%eax,4),%edx
801085e1:	8b 45 08             	mov    0x8(%ebp),%eax
801085e4:	01 d0                	add    %edx,%eax
801085e6:	8b 00                	mov    (%eax),%eax
801085e8:	25 00 f0 ff ff       	and    $0xfffff000,%eax
801085ed:	83 ec 0c             	sub    $0xc,%esp
801085f0:	50                   	push   %eax
801085f1:	e8 84 f4 ff ff       	call   80107a7a <p2v>
801085f6:	83 c4 10             	add    $0x10,%esp
801085f9:	89 45 f0             	mov    %eax,-0x10(%ebp)
      kfree(v);
801085fc:	83 ec 0c             	sub    $0xc,%esp
801085ff:	ff 75 f0             	pushl  -0x10(%ebp)
80108602:	e8 cf a6 ff ff       	call   80102cd6 <kfree>
80108607:	83 c4 10             	add    $0x10,%esp
  for(i = 0; i < NPDENTRIES; i++){
8010860a:	83 45 f4 01          	addl   $0x1,-0xc(%ebp)
8010860e:	81 7d f4 ff 03 00 00 	cmpl   $0x3ff,-0xc(%ebp)
80108615:	76 a8                	jbe    801085bf <freevm+0x3b>
    }
  }
  kfree((char*)pgdir);
80108617:	83 ec 0c             	sub    $0xc,%esp
8010861a:	ff 75 08             	pushl  0x8(%ebp)
8010861d:	e8 b4 a6 ff ff       	call   80102cd6 <kfree>
80108622:	83 c4 10             	add    $0x10,%esp
}
80108625:	90                   	nop
80108626:	c9                   	leave  
80108627:	c3                   	ret    

80108628 <clearpteu>:

// Clear PTE_U on a page. Used to create an inaccessible
// page beneath the user stack.
void
clearpteu(pde_t *pgdir, char *uva)
{
80108628:	f3 0f 1e fb          	endbr32 
8010862c:	55                   	push   %ebp
8010862d:	89 e5                	mov    %esp,%ebp
8010862f:	83 ec 18             	sub    $0x18,%esp
  pte_t *pte;

  pte = walkpgdir(pgdir, uva, 0);
80108632:	83 ec 04             	sub    $0x4,%esp
80108635:	6a 00                	push   $0x0
80108637:	ff 75 0c             	pushl  0xc(%ebp)
8010863a:	ff 75 08             	pushl  0x8(%ebp)
8010863d:	e8 be f8 ff ff       	call   80107f00 <walkpgdir>
80108642:	83 c4 10             	add    $0x10,%esp
80108645:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if(pte == 0)
80108648:	83 7d f4 00          	cmpl   $0x0,-0xc(%ebp)
8010864c:	75 0d                	jne    8010865b <clearpteu+0x33>
    panic("clearpteu");
8010864e:	83 ec 0c             	sub    $0xc,%esp
80108651:	68 58 8f 10 80       	push   $0x80108f58
80108656:	e8 3c 7f ff ff       	call   80100597 <panic>
  *pte &= ~PTE_U;
8010865b:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010865e:	8b 00                	mov    (%eax),%eax
80108660:	83 e0 fb             	and    $0xfffffffb,%eax
80108663:	89 c2                	mov    %eax,%edx
80108665:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108668:	89 10                	mov    %edx,(%eax)
}
8010866a:	90                   	nop
8010866b:	c9                   	leave  
8010866c:	c3                   	ret    

8010866d <copyuvm>:

// Given a parent process's page table, create a copy
// of it for a child.
pde_t*
copyuvm(pde_t *pgdir, uint sz)
{
8010866d:	f3 0f 1e fb          	endbr32 
80108671:	55                   	push   %ebp
80108672:	89 e5                	mov    %esp,%ebp
80108674:	53                   	push   %ebx
80108675:	83 ec 24             	sub    $0x24,%esp
  pde_t *d;
  pte_t *pte;
  uint pa, i, flags;
  char *mem;

  if((d = setupkvm()) == 0)
80108678:	e8 bb f9 ff ff       	call   80108038 <setupkvm>
8010867d:	89 45 f0             	mov    %eax,-0x10(%ebp)
80108680:	83 7d f0 00          	cmpl   $0x0,-0x10(%ebp)
80108684:	75 0a                	jne    80108690 <copyuvm+0x23>
    return 0;
80108686:	b8 00 00 00 00       	mov    $0x0,%eax
8010868b:	e9 f6 00 00 00       	jmp    80108786 <copyuvm+0x119>
  for(i = 0; i < sz; i += PGSIZE){
80108690:	c7 45 f4 00 00 00 00 	movl   $0x0,-0xc(%ebp)
80108697:	e9 c2 00 00 00       	jmp    8010875e <copyuvm+0xf1>
    if((pte = walkpgdir(pgdir, (void *) i, 0)) == 0)
8010869c:	8b 45 f4             	mov    -0xc(%ebp),%eax
8010869f:	83 ec 04             	sub    $0x4,%esp
801086a2:	6a 00                	push   $0x0
801086a4:	50                   	push   %eax
801086a5:	ff 75 08             	pushl  0x8(%ebp)
801086a8:	e8 53 f8 ff ff       	call   80107f00 <walkpgdir>
801086ad:	83 c4 10             	add    $0x10,%esp
801086b0:	89 45 ec             	mov    %eax,-0x14(%ebp)
801086b3:	83 7d ec 00          	cmpl   $0x0,-0x14(%ebp)
801086b7:	75 0d                	jne    801086c6 <copyuvm+0x59>
      panic("copyuvm: pte should exist");
801086b9:	83 ec 0c             	sub    $0xc,%esp
801086bc:	68 62 8f 10 80       	push   $0x80108f62
801086c1:	e8 d1 7e ff ff       	call   80100597 <panic>
    if(!(*pte & PTE_P))
801086c6:	8b 45 ec             	mov    -0x14(%ebp),%eax
801086c9:	8b 00                	mov    (%eax),%eax
801086cb:	83 e0 01             	and    $0x1,%eax
801086ce:	85 c0                	test   %eax,%eax
801086d0:	75 0d                	jne    801086df <copyuvm+0x72>
      panic("copyuvm: page not present");
801086d2:	83 ec 0c             	sub    $0xc,%esp
801086d5:	68 7c 8f 10 80       	push   $0x80108f7c
801086da:	e8 b8 7e ff ff       	call   80100597 <panic>
    pa = PTE_ADDR(*pte);
801086df:	8b 45 ec             	mov    -0x14(%ebp),%eax
801086e2:	8b 00                	mov    (%eax),%eax
801086e4:	25 00 f0 ff ff       	and    $0xfffff000,%eax
801086e9:	89 45 e8             	mov    %eax,-0x18(%ebp)
    flags = PTE_FLAGS(*pte);
801086ec:	8b 45 ec             	mov    -0x14(%ebp),%eax
801086ef:	8b 00                	mov    (%eax),%eax
801086f1:	25 ff 0f 00 00       	and    $0xfff,%eax
801086f6:	89 45 e4             	mov    %eax,-0x1c(%ebp)
    if((mem = kalloc()) == 0)
801086f9:	e8 79 a6 ff ff       	call   80102d77 <kalloc>
801086fe:	89 45 e0             	mov    %eax,-0x20(%ebp)
80108701:	83 7d e0 00          	cmpl   $0x0,-0x20(%ebp)
80108705:	74 68                	je     8010876f <copyuvm+0x102>
      goto bad;
    memmove(mem, (char*)p2v(pa), PGSIZE);
80108707:	83 ec 0c             	sub    $0xc,%esp
8010870a:	ff 75 e8             	pushl  -0x18(%ebp)
8010870d:	e8 68 f3 ff ff       	call   80107a7a <p2v>
80108712:	83 c4 10             	add    $0x10,%esp
80108715:	83 ec 04             	sub    $0x4,%esp
80108718:	68 00 10 00 00       	push   $0x1000
8010871d:	50                   	push   %eax
8010871e:	ff 75 e0             	pushl  -0x20(%ebp)
80108721:	e8 6a ce ff ff       	call   80105590 <memmove>
80108726:	83 c4 10             	add    $0x10,%esp
    if(mappages(d, (void*)i, PGSIZE, v2p(mem), flags) < 0)
80108729:	8b 5d e4             	mov    -0x1c(%ebp),%ebx
8010872c:	83 ec 0c             	sub    $0xc,%esp
8010872f:	ff 75 e0             	pushl  -0x20(%ebp)
80108732:	e8 36 f3 ff ff       	call   80107a6d <v2p>
80108737:	83 c4 10             	add    $0x10,%esp
8010873a:	8b 55 f4             	mov    -0xc(%ebp),%edx
8010873d:	83 ec 0c             	sub    $0xc,%esp
80108740:	53                   	push   %ebx
80108741:	50                   	push   %eax
80108742:	68 00 10 00 00       	push   $0x1000
80108747:	52                   	push   %edx
80108748:	ff 75 f0             	pushl  -0x10(%ebp)
8010874b:	e8 54 f8 ff ff       	call   80107fa4 <mappages>
80108750:	83 c4 20             	add    $0x20,%esp
80108753:	85 c0                	test   %eax,%eax
80108755:	78 1b                	js     80108772 <copyuvm+0x105>
  for(i = 0; i < sz; i += PGSIZE){
80108757:	81 45 f4 00 10 00 00 	addl   $0x1000,-0xc(%ebp)
8010875e:	8b 45 f4             	mov    -0xc(%ebp),%eax
80108761:	3b 45 0c             	cmp    0xc(%ebp),%eax
80108764:	0f 82 32 ff ff ff    	jb     8010869c <copyuvm+0x2f>
      goto bad;
  }
  return d;
8010876a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010876d:	eb 17                	jmp    80108786 <copyuvm+0x119>
      goto bad;
8010876f:	90                   	nop
80108770:	eb 01                	jmp    80108773 <copyuvm+0x106>
      goto bad;
80108772:	90                   	nop

bad:
  freevm(d);
80108773:	83 ec 0c             	sub    $0xc,%esp
80108776:	ff 75 f0             	pushl  -0x10(%ebp)
80108779:	e8 06 fe ff ff       	call   80108584 <freevm>
8010877e:	83 c4 10             	add    $0x10,%esp
  return 0;
80108781:	b8 00 00 00 00       	mov    $0x0,%eax
}
80108786:	8b 5d fc             	mov    -0x4(%ebp),%ebx
80108789:	c9                   	leave  
8010878a:	c3                   	ret    

8010878b <uva2ka>:

//PAGEBREAK!
// Map user virtual address to kernel address.
char*
uva2ka(pde_t *pgdir, char *uva)
{
8010878b:	f3 0f 1e fb          	endbr32 
8010878f:	55                   	push   %ebp
80108790:	89 e5                	mov    %esp,%ebp
80108792:	83 ec 18             	sub    $0x18,%esp
  pte_t *pte;

  pte = walkpgdir(pgdir, uva, 0);
80108795:	83 ec 04             	sub    $0x4,%esp
80108798:	6a 00                	push   $0x0
8010879a:	ff 75 0c             	pushl  0xc(%ebp)
8010879d:	ff 75 08             	pushl  0x8(%ebp)
801087a0:	e8 5b f7 ff ff       	call   80107f00 <walkpgdir>
801087a5:	83 c4 10             	add    $0x10,%esp
801087a8:	89 45 f4             	mov    %eax,-0xc(%ebp)
  if((*pte & PTE_P) == 0)
801087ab:	8b 45 f4             	mov    -0xc(%ebp),%eax
801087ae:	8b 00                	mov    (%eax),%eax
801087b0:	83 e0 01             	and    $0x1,%eax
801087b3:	85 c0                	test   %eax,%eax
801087b5:	75 07                	jne    801087be <uva2ka+0x33>
    return 0;
801087b7:	b8 00 00 00 00       	mov    $0x0,%eax
801087bc:	eb 2a                	jmp    801087e8 <uva2ka+0x5d>
  if((*pte & PTE_U) == 0)
801087be:	8b 45 f4             	mov    -0xc(%ebp),%eax
801087c1:	8b 00                	mov    (%eax),%eax
801087c3:	83 e0 04             	and    $0x4,%eax
801087c6:	85 c0                	test   %eax,%eax
801087c8:	75 07                	jne    801087d1 <uva2ka+0x46>
    return 0;
801087ca:	b8 00 00 00 00       	mov    $0x0,%eax
801087cf:	eb 17                	jmp    801087e8 <uva2ka+0x5d>
  return (char*)p2v(PTE_ADDR(*pte));
801087d1:	8b 45 f4             	mov    -0xc(%ebp),%eax
801087d4:	8b 00                	mov    (%eax),%eax
801087d6:	25 00 f0 ff ff       	and    $0xfffff000,%eax
801087db:	83 ec 0c             	sub    $0xc,%esp
801087de:	50                   	push   %eax
801087df:	e8 96 f2 ff ff       	call   80107a7a <p2v>
801087e4:	83 c4 10             	add    $0x10,%esp
801087e7:	90                   	nop
}
801087e8:	c9                   	leave  
801087e9:	c3                   	ret    

801087ea <copyout>:
// Copy len bytes from p to user address va in page table pgdir.
// Most useful when pgdir is not the current page table.
// uva2ka ensures this only works for PTE_U pages.
int
copyout(pde_t *pgdir, uint va, void *p, uint len)
{
801087ea:	f3 0f 1e fb          	endbr32 
801087ee:	55                   	push   %ebp
801087ef:	89 e5                	mov    %esp,%ebp
801087f1:	83 ec 18             	sub    $0x18,%esp
  char *buf, *pa0;
  uint n, va0;

  buf = (char*)p;
801087f4:	8b 45 10             	mov    0x10(%ebp),%eax
801087f7:	89 45 f4             	mov    %eax,-0xc(%ebp)
  while(len > 0){
801087fa:	eb 7f                	jmp    8010887b <copyout+0x91>
    va0 = (uint)PGROUNDDOWN(va);
801087fc:	8b 45 0c             	mov    0xc(%ebp),%eax
801087ff:	25 00 f0 ff ff       	and    $0xfffff000,%eax
80108804:	89 45 ec             	mov    %eax,-0x14(%ebp)
    pa0 = uva2ka(pgdir, (char*)va0);
80108807:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010880a:	83 ec 08             	sub    $0x8,%esp
8010880d:	50                   	push   %eax
8010880e:	ff 75 08             	pushl  0x8(%ebp)
80108811:	e8 75 ff ff ff       	call   8010878b <uva2ka>
80108816:	83 c4 10             	add    $0x10,%esp
80108819:	89 45 e8             	mov    %eax,-0x18(%ebp)
    if(pa0 == 0)
8010881c:	83 7d e8 00          	cmpl   $0x0,-0x18(%ebp)
80108820:	75 07                	jne    80108829 <copyout+0x3f>
      return -1;
80108822:	b8 ff ff ff ff       	mov    $0xffffffff,%eax
80108827:	eb 61                	jmp    8010888a <copyout+0xa0>
    n = PGSIZE - (va - va0);
80108829:	8b 45 ec             	mov    -0x14(%ebp),%eax
8010882c:	2b 45 0c             	sub    0xc(%ebp),%eax
8010882f:	05 00 10 00 00       	add    $0x1000,%eax
80108834:	89 45 f0             	mov    %eax,-0x10(%ebp)
    if(n > len)
80108837:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010883a:	3b 45 14             	cmp    0x14(%ebp),%eax
8010883d:	76 06                	jbe    80108845 <copyout+0x5b>
      n = len;
8010883f:	8b 45 14             	mov    0x14(%ebp),%eax
80108842:	89 45 f0             	mov    %eax,-0x10(%ebp)
    memmove(pa0 + (va - va0), buf, n);
80108845:	8b 45 0c             	mov    0xc(%ebp),%eax
80108848:	2b 45 ec             	sub    -0x14(%ebp),%eax
8010884b:	89 c2                	mov    %eax,%edx
8010884d:	8b 45 e8             	mov    -0x18(%ebp),%eax
80108850:	01 d0                	add    %edx,%eax
80108852:	83 ec 04             	sub    $0x4,%esp
80108855:	ff 75 f0             	pushl  -0x10(%ebp)
80108858:	ff 75 f4             	pushl  -0xc(%ebp)
8010885b:	50                   	push   %eax
8010885c:	e8 2f cd ff ff       	call   80105590 <memmove>
80108861:	83 c4 10             	add    $0x10,%esp
    len -= n;
80108864:	8b 45 f0             	mov    -0x10(%ebp),%eax
80108867:	29 45 14             	sub    %eax,0x14(%ebp)
    buf += n;
8010886a:	8b 45 f0             	mov    -0x10(%ebp),%eax
8010886d:	01 45 f4             	add    %eax,-0xc(%ebp)
    va = va0 + PGSIZE;
80108870:	8b 45 ec             	mov    -0x14(%ebp),%eax
80108873:	05 00 10 00 00       	add    $0x1000,%eax
80108878:	89 45 0c             	mov    %eax,0xc(%ebp)
  while(len > 0){
8010887b:	83 7d 14 00          	cmpl   $0x0,0x14(%ebp)
8010887f:	0f 85 77 ff ff ff    	jne    801087fc <copyout+0x12>
  }
  return 0;
80108885:	b8 00 00 00 00       	mov    $0x0,%eax
}
8010888a:	c9                   	leave  
8010888b:	c3                   	ret    
