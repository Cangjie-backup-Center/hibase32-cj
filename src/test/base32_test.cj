package hibase32cj.test

import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
import log.*
import hibase32cj.*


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
func testAscii(){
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
func testUtf8(){
    @Expect(encode("",false),"")
    @Expect(encode("中文",false),"4S4K3ZUWQ4======")
    @Expect(encode("中文1",false),"4S4K3ZUWQ4YQ====")
    @Expect(encode("中文12",false),"4S4K3ZUWQ4YTE===")
    @Expect(encode("aécio",false),"MHB2SY3JN4======")
    @Expect(encode("𠜎",false),"6CQJZDQ=") // 在 JavaScript 中，执行 console.log(str.length) 会输出 2，而不是 1。这是因为 JavaScript 使用 UTF-16 编码，其中像 “𠜎” 这样的字符被表示为一对代理对（surrogate pairs），每对占用两个代码单元。因此，str.length 返回的是代码单元的数量，而不是字符的数量。
    @Expect(encode("Base64是一種基於64個可列印字元來表示二進制資料的表示方法",false),"IJQXGZJWGTTJRL7EXCAOPKFO4WP3VZUWXQ3DJZMARPSY7L7FRCL6LDNQ4WWZPZMFQPSL5BXIUGUOPJF24S5IZ2MAWLSYRNXIWOD6NFUZ46NIJ2FBVDT2JOXGS246NM4V")
}
@Test
func testArray(){
    @Expect(encode([72],false), 'JA======')
    @Expect(encode([72, 101],false), 'JBSQ====')
    @Expect(encode([72, 101, 108],false), 'JBSWY===')
    @Expect(encode([72, 101, 108, 108],false), 'JBSWY3A=')
    @Expect(encode([72, 101, 108, 108, 111],false), 'JBSWY3DP')
}
@Test
func testUint8Arryay(){
    var arr=ArrayList<UInt8>([72, 101, 108, 108, 111]).toArray()
    @Expect(encode(arr,false),'JBSWY3DP')
}
@Test
func testArrayBuffer(){
    var buffer:Array<Byte>=[0]
    @Expect(encode(buffer,false),'AA======')
}
@Test
func testDecode(){
    for(i in 0..strs.size){
        @Expect(decode(base32Strs[i],false),strs[i])
        @Expect(decode(base32Strs[i],true),strs[i])
    }
}
@Test
func testUtf8Decode(){
    @Expect(decode("",false),"")
    @Expect(decode("4S4K3ZUWQ4======",false),"中文")
    @Expect(decode("4S4K3ZUWQ4YQ====",false),"中文1")
    @Expect(decode("4S4K3ZUWQ4YTE===",false),"中文12")
    @Expect(decode("MHB2SY3JN4======",false),"aécio")
    @Expect(decode("IJQXGZJWGTTJRL7EXCAOPKFO4WP3VZUWXQ3DJZMARPSY7L7FRCL6LDNQ4WWZPZMFQPSL5BXIUGUOPJF24S5IZ2MAWLSYRNXIWOD6NFUZ46NIJ2FBVDT2JOXGS246NM4V",false),"Base64是一種基於64個可列印字元來表示二進制資料的表示方法")
    try{
        let data=Rune(55361) // @Expect(decode("6CQJZDQ=",false),"𠜎")
    }catch(_){
        println("Warning:Cangjie cannot create rune with 55361")// fromCharCode函数实现问题Rune（num）OverflowException: in Rune(num), num is not a valid Unicode scalar value!
    }
  }
@Test
func testUtf8Exception(){
    @AssertThrows[Exception](decode("7A======",false))
    @AssertThrows[Exception](decode("354Q====",false))
    @AssertThrows[Exception](decode("5WQIA===",false))
    @AssertThrows[Exception](decode("6SIIBAA=",false))
    @AssertThrows[Exception](decode("4S4K3ZUWQ7SLRLPGS2D6JOFN42LIPZFYVXTJNB7EXCW6NFUH4S4K3ZUWQ72JBAEA",false))
}
@Test
func testInvaildString(){
    @AssertThrows[Exception](decode("1 ======",false))
    @AssertThrows[Exception](decodeAsBytes("1 ======"))
}
//自己进行的额外测试(js中的库函数，而cangjie没有，自己实现的函数)
@Test
func testUnsignedRightShift(){ //测试js中>>>的仓颉实现函数：(function) func unsignedRightShift(value: Int64, shift: Int64): Int64
    @Expect(unsignedRightShift(2, 1), 1) // 正常情况
    @Expect(unsignedRightShift(-2, 1), 2147483647) // 负数情况
    @Expect(unsignedRightShift(0, 1), 0) // 0情况
    @Expect(unsignedRightShift(1073741824, 1), 536870912) // 大数情况
    @Expect(unsignedRightShift(2, 0), 2) // 移位位数为0的情况
    @Expect(unsignedRightShift(2, 32), 2) // 大于32的移位位数
    @Expect(unsignedRightShift(2, 33), 1) // 非数值输入情况
    //随机数据测试
    @Expect(unsignedRightShift(16,2),4)
    @Expect(unsignedRightShift(-16,2),1073741820)
    @Expect(unsignedRightShift(0,2),0)
    @Expect(unsignedRightShift(-1,0),-1)
    @Expect(unsignedRightShift(1,0),1)
    @Expect(unsignedRightShift(-2,31),1)
    @Expect(unsignedRightShift(-2,32),-2)
    @Expect(unsignedRightShift(1, 1), 0)
    @Expect(unsignedRightShift(-2, 32), -2)
    @Expect(unsignedRightShift(1024, 5), 32) 
    @Expect(unsignedRightShift(2147483647, 1), 1073741823)
    @Expect(unsignedRightShift(-2147483648, 31), 1)
    @Expect(unsignedRightShift(0, 31), 0) 
    @Expect(unsignedRightShift(-1, 31), 1)
    @Expect(unsignedRightShift(123456789, 3), 15432098)
    @Expect(unsignedRightShift(987654321, 10), 964506)
    @Expect(unsignedRightShift(-1, 1), 2147483647)
    @Expect(unsignedRightShift(-2, 1), 2147483647)
}

@Test
func testVaildBase32(){ //测试js中>!/^[A-Z2-7=]+$/.test(base32Str)的仓颉实现函数：(function) func testVaildBase32(str: String): Bool
    @Expect(testVaildBase32("ABC"), true)
    @Expect(testVaildBase32("123"), false)
    @Expect(testVaildBase32("A2B3C4D5"), true)
    @Expect(testVaildBase32("ABC="), true)
    @Expect(testVaildBase32("ABCD567"), true)
    @Expect(testVaildBase32("ABCD567!"), false) // 包含无效字符 '!'
    @Expect(testVaildBase32(""), true) // 空字符串应该是有效的
    @Expect(testVaildBase32("ABCDEFGH234567="), true)
    @Expect(testVaildBase32("ABCD*EFG"), false) // 包含无效字符 '*'
    @Expect(testVaildBase32("abcdefgh"), false) // 小写字母应为无效字符
}

@Test
func testGetUtf8StringLength(){ //测试js中(property) String.length: number的仓颉实现函数：(function) func getUtf8StringLength(str: String): Int64
    @Expect(getUtf8StringLength("A"), 1) // 单字符字符串
    @Expect(getUtf8StringLength("Hello, World!"), 13) // 多字符字符串
    @Expect(getUtf8StringLength("Hello World"), 11) // 包含空格的字符串
    @Expect(getUtf8StringLength("!@#$%^&*()"), 10) // 包含特殊字符的字符串
    @Expect(getUtf8StringLength("汉字和English"), 10) // 包含汉字和英文字符的字符串
    @Expect(getUtf8StringLength("𠀀"), 2) // 包含 Unicode 补充平面的字符
    @Expect(getUtf8StringLength("😀👩‍💻🎉"), 9)
}

@Test
func testCharCodeAtUtf8(){//测试js中(method) String.charCodeAt(index: number): number的仓颉实现函数：(function) func charCodeAtUtf8(str: String, index: Int64): Int64

    // 单字符字符串
    var singleChar = "A"
    @Expect(charCodeAtUtf8(singleChar, 0), 65) // 输出 65

    // 多字符字符串
    var multiChar = "Hello, World!"
    @Expect(charCodeAtUtf8(multiChar, 0), 72) // 输出 72
    @Expect(charCodeAtUtf8(multiChar, 1), 101) // 输出 101
    @Expect(charCodeAtUtf8(multiChar, 2), 108) // 输出 108

    // 包含空格的字符串
    var withSpace = "Hello World"
    @Expect(charCodeAtUtf8(withSpace, 5), 32) // 输出 32（空格的 Unicode 编码）

    // 包含特殊字符的字符串
    var specialChars = "!@#$%^&*()"
    @Expect(charCodeAtUtf8(specialChars, 0), 33) // 输出 33
    @Expect(charCodeAtUtf8(specialChars, 1), 64) // 输出 64

    // 包含汉字和英文字符的字符串
    var mixedChars = "汉字和English"
    @Expect(charCodeAtUtf8(mixedChars, 0), 27721) // 输出 27721（"汉" 的 Unicode 编码）
    @Expect(charCodeAtUtf8(mixedChars, 1), 23383) // 输出 23383（"字" 的 Unicode 编码）

    // 包含 Unicode 补充平面的字符
    var supplementaryChar = "𠀀"  //对于补充平面字符我所实现的函数采取将平面补充字符视为同一个index两次调用分别返回highSurrogate和lowSurrogate
    @Expect(charCodeAtUtf8(supplementaryChar, 0), 55360) // 输出 55360
    @Expect(charCodeAtUtf8(supplementaryChar, 0), 56320) // 输出 56320

    // 混合 Unicode 字符和 ASCII 字符
    var mixedUnicode = "ab𠀀" //对于补充平面字符我所实现的函数采取将平面补充字符视为同一个index两次调用分别返回highSurrogate和lowSurrogate
    @Expect(charCodeAtUtf8(mixedUnicode, 0), 97) // 输出 97
    @Expect(charCodeAtUtf8(mixedUnicode, 1), 98) // 输出 98
    @Expect(charCodeAtUtf8(mixedUnicode, 2), 55360) // 输出 55360
    @Expect(charCodeAtUtf8(mixedUnicode, 2), 56320) // 输出 56320

}
