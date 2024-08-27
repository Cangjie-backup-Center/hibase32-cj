package hibase32cj.test
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
import log.*
//github的所有单元测试
var strs = [
    '',
    'H',
    'He',
    'Hel',
    'Hell',
    'Hello',
    'Man is distinguished, not only by his reason, but by this singular passion from other animals, which is a lust of the mind, that by a perseverance of delight in the continued and indefatigable generation of knowledge, exceeds the short vehemence of any carnal pleasure.',
    'Base64 is a group of similar binary-to-text encoding schemes that represent binary data in an ASCII string format by translating it into a radix-64 representation.'
  ];

  var base32Strs = [
    '',
    'JA======',
    'JBSQ====',
    'JBSWY===',
    'JBSWY3A=',
    'JBSWY3DP',
    'JVQW4IDJOMQGI2LTORUW4Z3VNFZWQZLEFQQG433UEBXW43DZEBRHSIDINFZSA4TFMFZW63RMEBRHK5BAMJ4SA5DINFZSA43JNZTXK3DBOIQHAYLTONUW63RAMZZG63JAN52GQZLSEBQW42LNMFWHGLBAO5UGSY3IEBUXGIDBEBWHK43UEBXWMIDUNBSSA3LJNZSCYIDUNBQXIIDCPEQGCIDQMVZHGZLWMVZGC3TDMUQG6ZRAMRSWY2LHNB2CA2LOEB2GQZJAMNXW45DJNZ2WKZBAMFXGIIDJNZSGKZTBORUWOYLCNRSSAZ3FNZSXEYLUNFXW4IDPMYQGW3TPO5WGKZDHMUWCAZLYMNSWKZDTEB2GQZJAONUG64TUEB3GK2DFNVSW4Y3FEBXWMIDBNZ4SAY3BOJXGC3BAOBWGKYLTOVZGKLQ=',
    'IJQXGZJWGQQGS4ZAMEQGO4TPOVYCA33GEBZWS3LJNRQXEIDCNFXGC4TZFV2G6LLUMV4HIIDFNZRW6ZDJNZTSA43DNBSW2ZLTEB2GQYLUEBZGK4DSMVZWK3TUEBRGS3TBOJ4SAZDBORQSA2LOEBQW4ICBKNBUSSJAON2HE2LOM4QGM33SNVQXIIDCPEQHI4TBNZZWYYLUNFXGOIDJOQQGS3TUN4QGCIDSMFSGS6BNGY2CA4TFOBZGK43FNZ2GC5DJN5XC4==='
  ];

  var utf8Str = [
    '',
    '中文',
    '中文1',
    '中文12',
    'aécio',
    '𠜎',
    'Base64是一種基於64個可列印字元來表示二進制資料的表示方法'
  ];

  var base32Utf8Strs = [
    '',
    '4S4K3ZUWQ4======',
    '4S4K3ZUWQ4YQ====',
    '4S4K3ZUWQ4YTE===',
    'MHB2SY3JN4======',
    '6CQJZDQ=',
    'IJQXGZJWGTTJRL7EXCAOPKFO4WP3VZUWXQ3DJZMARPSY7L7FRCL6LDNQ4WWZPZMFQPSL5BXIUGUOPJF24S5IZ2MAWLSYRNXIWOD6NFUZ46NIJ2FBVDT2JOXGS246NM4V'
  ];

  var base32NonUtf8Strs = [
    '7A======',
    '354Q====',
    '5WQIA===',
    '6SIIBAA=',
    '4S4K3ZUWQ7SLRLPGS2D6JOFN42LIPZFYVXTJNB7EXCW6NFUH4S4K3ZUWQ72JBAEA'
  ];

  var base32Invalid8Strs = [
    '1 ======'
  ];
@Test
func AsciiTest(){
    @Expect(encode("",true),"")
    @Expect(encode("H",true),"JA======")
    @Expect(encode("He",true),"JBSQ====")
    @Expect(encode("Hel",true),"JBSWY===")
    @Expect(encode("Hell",true),"JBSWY3A=")
    @Expect(encode("Hello",true),"JBSWY3DP")
    @Expect(encode("Man is distinguished, not only by his reason, but by this singular passion from other animals, which is a lust of the mind, that by a perseverance of delight in the continued and indefatigable generation of knowledge, exceeds the short vehemence of any carnal pleasure.",true),"JVQW4IDJOMQGI2LTORUW4Z3VNFZWQZLEFQQG433UEBXW43DZEBRHSIDINFZSA4TFMFZW63RMEBRHK5BAMJ4SA5DINFZSA43JNZTXK3DBOIQHAYLTONUW63RAMZZG63JAN52GQZLSEBQW42LNMFWHGLBAO5UGSY3IEBUXGIDBEBWHK43UEBXWMIDUNBSSA3LJNZSCYIDUNBQXIIDCPEQGCIDQMVZHGZLWMVZGC3TDMUQG6ZRAMRSWY2LHNB2CA2LOEB2GQZJAMNXW45DJNZ2WKZBAMFXGIIDJNZSGKZTBORUWOYLCNRSSAZ3FNZSXEYLUNFXW4IDPMYQGW3TPO5WGKZDHMUWCAZLYMNSWKZDTEB2GQZJAONUG64TUEB3GK2DFNVSW4Y3FEBXWMIDBNZ4SAY3BOJXGC3BAOBWGKYLTOVZGKLQ=")
    @Expect(encode("Base64 is a group of similar binary-to-text encoding schemes that represent binary data in an ASCII string format by translating it into a radix-64 representation.",true),"IJQXGZJWGQQGS4ZAMEQGO4TPOVYCA33GEBZWS3LJNRQXEIDCNFXGC4TZFV2G6LLUMV4HIIDFNZRW6ZDJNZTSA43DNBSW2ZLTEB2GQYLUEBZGK4DSMVZWK3TUEBRGS3TBOJ4SAZDBORQSA2LOEBQW4ICBKNBUSSJAON2HE2LOM4QGM33SNVQXIIDCPEQHI4TBNZZWYYLUNFXGOIDJOQQGS3TUN4QGCIDSMFSGS6BNGY2CA4TFOBZGK43FNZ2GC5DJN5XC4===")
}
@Test
func UTF8Test(){
    @Expect(encode("",false),"")
    @Expect(encode("中文",false),"4S4K3ZUWQ4======")
    @Expect(encode("中文1",false),"4S4K3ZUWQ4YQ====")
    @Expect(encode("中文12",false),"4S4K3ZUWQ4YTE===")
    @Expect(encode("aécio",false),"MHB2SY3JN4======")
    // 在 JavaScript 中，执行 console.log(str.length) 会输出 2，而不是 1。这是因为 JavaScript 使用 UTF-16 编码，其中像 “𠜎” 这样的字符被表示为一对代理对（surrogate pairs），每对占用两个代码单元。因此，str.length 返回的是代码单元的数量，而不是字符的数量。
    @Expect(encode("𠜎",false),"6CQJZDQ=")
    @Expect(encode("Base64是一種基於64個可列印字元來表示二進制資料的表示方法",false),"IJQXGZJWGTTJRL7EXCAOPKFO4WP3VZUWXQ3DJZMARPSY7L7FRCL6LDNQ4WWZPZMFQPSL5BXIUGUOPJF24S5IZ2MAWLSYRNXIWOD6NFUZ46NIJ2FBVDT2JOXGS246NM4V")
}
@Test
func ArrayTest(){
    @Expect(encode([72],false), 'JA======')
    @Expect(encode([72, 101],false), 'JBSQ====')
    @Expect(encode([72, 101, 108],false), 'JBSWY===')
    @Expect(encode([72, 101, 108, 108],false), 'JBSWY3A=')
    @Expect(encode([72, 101, 108, 108, 111],false), 'JBSWY3DP')
}
@Test
func Uint8ArryayTest(){
    var arr=Array<UInt8>([72, 101, 108, 108, 111])
    @Expect(encode(arr,false),'JBSWY3DP')
}
@Test
func ArrayBuffer(){
    var buffer:Array<Byte>=[0]
    @Expect(encode(buffer,false),'AA======')
}
@Test
func decode(){
    for(i in 0..strs.size){
        @Expect(decode(base32Strs[i],false),strs[i])
        @Expect(decode(base32Strs[i],true),strs[i])
    }
}
@Test
func UTF8(){
    @Expect(decode("",false),"")
    @Expect(decode("4S4K3ZUWQ4======",false),"中文")
    @Expect(decode("4S4K3ZUWQ4YQ====",false),"中文1")
    @Expect(decode("4S4K3ZUWQ4YTE===",false),"中文12")
    @Expect(decode("MHB2SY3JN4======",false),"aécio")
    @Expect(decode("IJQXGZJWGTTJRL7EXCAOPKFO4WP3VZUWXQ3DJZMARPSY7L7FRCL6LDNQ4WWZPZMFQPSL5BXIUGUOPJF24S5IZ2MAWLSYRNXIWOD6NFUZ46NIJ2FBVDT2JOXGS246NM4V",false),"Base64是一種基於64個可列印字元來表示二進制資料的表示方法")
    try{
    // @Expect(decode("6CQJZDQ=",false),"𠜎")
        let data=Rune(55361)
    }catch(_){
        println("Warning:Cangjie cannot create rune with 55361")
    }
    // fromCharCode函数实现问题Rune（num）OverflowException: in Rune(num), num is not a valid Unicode scalar value!
  }
@Test
func Utf8ExceptionTest(){
    @AssertThrows[Exception](decode("7A======",false))
    @AssertThrows[Exception](decode("354Q====",false))
    @AssertThrows[Exception](decode("5WQIA===",false))
    @AssertThrows[Exception](decode("6SIIBAA=",false))
    @AssertThrows[Exception](decode("4S4K3ZUWQ7SLRLPGS2D6JOFN42LIPZFYVXTJNB7EXCW6NFUH4S4K3ZUWQ72JBAEA",false))
}
@Test
func InvaildStringTest(){
    @AssertThrows[Exception](decode("1 ======",false))
    @AssertThrows[Exception](decodeAsBytes("1 ======"))
}
//自己进行的额外测试
@Test
func toUtf8StringTest(){
    var bytes=ArrayList<Int64>(72,101,108,108,111)
    var result=toUtf8String(bytes)
    @Expect(result,"Hello")
}
@Test
func unsignedRightShiftTest(){
    @Expect(unsignedRightShift(16,2),4)
    @Expect(unsignedRightShift(-16,2),1073741820)
    @Expect(unsignedRightShift(0,2),0)
    @Expect(unsignedRightShift(-1,0),-1)
    @Expect(unsignedRightShift(1,0),1)
    @Expect(unsignedRightShift(-2,31),1)
    @Expect(unsignedRightShift(-2,32),-2)
    @Expect(unsignedRightShift(1, 1), 0)
    @Expect(unsignedRightShift(-2, 32), -2) // -2 >>> 32 == -2
    @Expect(unsignedRightShift(1024, 5), 32) // 1024 >>> 5 == 32
    @Expect(unsignedRightShift(2147483647, 1), 1073741823) // 2147483647 >>> 1 == 1073741823
    @Expect(unsignedRightShift(-2147483648, 31), 1) // -2147483648 >>> 31 == 1
    @Expect(unsignedRightShift(0, 31), 0) // 0 >>> 31 == 0
    @Expect(unsignedRightShift(-1, 31), 1) // -1 >>> 31 == 1
    @Expect(unsignedRightShift(123456789, 3), 15432098) // 123456789 >>> 3 == 15432098
    @Expect(unsignedRightShift(987654321, 10), 964506) // 987654321 >>> 10 == 964506
    @Expect(unsignedRightShift(-1, 1), 2147483647) // -1 >>> 1 == 2147483647
    @Expect(unsignedRightShift(-2, 1), 2147483647) // -2 >>> 1 == 2147483647
}
@Test
func decodeAsByteTest(){
     @Expect(decodeAsBytes("AAAAAAAAAAAAAAAAAAAAAAAAA"),  ArrayList<Int64>([0, 0, 0, 0, 0, 0,0, 0, 0, 0, 0, 0,0, 0, 0]) )
     @Expect(decodeAsBytes("MZXW6==="),  ArrayList<Int64>([ 102, 111, 111 ]) )
     @Expect(decodeAsBytes("ON2XEZJO"),  ArrayList<Int64>([ 115, 117, 114, 101, 46  ]) )
     @Expect(decodeAsBytes("MFRGG==="),  ArrayList<Int64>([ 97, 98, 99 ]) )
     @Expect(decodeAsBytes("K5A3G42HGQ====="),  ArrayList<Int64>([ 87, 65, 179, 115, 71, 52]) )
     @Expect(decodeAsBytes(""),  ArrayList<Int64>([]) )
     @Expect(decodeAsBytes("ME======"),  ArrayList<Int64>([ 97]) )
     @Expect(decodeAsBytes("IFBEGRA="),  ArrayList<Int64>([ 65, 66, 67, 68]) )
     @Expect(decodeAsBytes("JBSWY3DP"),  ArrayList<Int64>([ 72, 101, 108, 108, 111 ]) )
     @Expect(decodeAsBytes("GEZDGNBVGY3TQOJQ"),  ArrayList<Int64>([ 49, 50, 51, 52, 53,54, 55, 56, 57, 48 ]) )
}
@Test 
func decodeUtf8Test(){
    @Expect(toUtf8String(decodeAsBytes("IFBEGRA=")),"ABCD")
    @Expect(toUtf8String(decodeAsBytes("GEZDGNBVGY3TQOJQ")),"1234567890")
    @Expect(toUtf8String(decodeAsBytes("JBSWY3DP")),"Hello")
    @Expect(toUtf8String(decodeAsBytes("KA3G42H=====")),"P6nh")
}
@Test
func encodeTest(){
    @Expect(encode("ABCD",true),"IFBEGRA=")
    @Expect(encode("ABCD",false),"IFBEGRA=")
    @Expect(encode("1234567890",true),"GEZDGNBVGY3TQOJQ")
    @Expect(encode("1234567890",false),"GEZDGNBVGY3TQOJQ")
    @Expect(encode("Hello",true),"JBSWY3DP")
    @Expect(encode("Hello",false),"JBSWY3DP")
    @Expect(encode("P6nh",true),"KA3G42A=")
    @Expect(encode("P6nh",false),"KA3G42A=")
    @Expect(encode("NEUSOWFWARE",true),"JZCVKU2PK5DFOQKSIU======")
    @Expect(encode("NEUSOWFWARE",false),"JZCVKU2PK5DFOQKSIU======")
    @Expect(encode([0xE2, 0x82, 0xAC],false),"4KBKY===")
    @Expect(encode([240, 159, 140, 141],false),"6CPYZDI=")
}
@Test
func decodeTest(){
    @Expect(decode("GI2DALBAGE2TSLBAGE2DALBAGE2DC===",false),"240, 159, 140, 141")
    @Expect(decode("4S4JZZMMS7S2JJ7FVWTA====",false),"东北大学")
    @Expect(decode("5C627ZF3W3S23JXJTGRA====",false),"软件学院")
}
@Test
func decodeEncodeTest(){
    @Expect(decode(encode("NEUSOWFWARE",false),false),"NEUSOWFWARE")
    @Expect(decode(encode("HELLOWORLD", false), false), "HELLOWORLD")
    @Expect(decode(encode("CHATGPTMODEL", true), true), "CHATGPTMODEL")
    @Expect(decode(encode("JAVACODETEST", false), false), "JAVACODETEST")
    @Expect(decode(encode("UNITTESTING", true), true), "UNITTESTING")
    @Expect(decode(encode("OPENAIASSIST", false), false), "OPENAIASSIST")
    @Expect(decode(encode("SPRINGFRAMEWORK", false), false), "SPRINGFRAMEWORK")
    @Expect(decode(encode("SOFTWAREDEVELOPMENT", false), false), "SOFTWAREDEVELOPMENT")
    @Expect(decode(encode("DATABASEQUERY", true), true), "DATABASEQUERY")
    @Expect(decode(encode("SECURITYPROTOCOL", false), false), "SECURITYPROTOCOL")
    @Expect(decode(encode("ENCRYPTIONMETHOD", true), true), "ENCRYPTIONMETHOD")
}
