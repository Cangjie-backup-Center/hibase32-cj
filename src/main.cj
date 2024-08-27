package hibase32cj

// func fromCharCode(codePoint:Int64):String{
//   var result=""
 
//     if(codePoint<=0x7F){
//         result+=Rune(codePoint).toString()
//     }else if(codePoint <=0x7FF){
//         result+=Rune(0xC0 | ((codePoint >> 6) & 0x1F)).toString()
//         result+=Rune(0x80 | (codePoint & 0x3F)).toString()
//     }else if(codePoint<=0xFFFF){
//         result += Rune(0xE0 | ((codePoint >> 12) & 0x0F)).toString()
//         result += Rune(0x80 | ((codePoint >> 6) & 0x3F)).toString()
//         result += Rune(0x80 | (codePoint & 0x3F)).toString()
//     }else if(codePoint<=0x10FFFF){
//         result += Rune(0xF0 | ((codePoint >> 18) & 0x07)).toString()
//         result += Rune(0x80 | ((codePoint >> 12) & 0x3F)).toString()
//         result += Rune(0x80 | ((codePoint >> 6) & 0x3F)).toString()
//         result += Rune(0x80 | (codePoint & 0x3F)).toString()
//     }
  
//   return result
// }


// func charCodeAtUtf8(str:String,index:Int64):Int64{
//     if(index<0||index>=str.size){
//         return -2
//     }
//     var charIndex=0
//     var byteIndex=0
//     while(byteIndex<index){
//         var lead=Int64(str[byteIndex])
//         var bytes=1
//         if(lead>=0xF0){
//             bytes=4 // 4字节字符
//         }else if(lead>=0xE0){
//             bytes=3 // 3字节字符（常见于中文字符）
//         }else if(lead>=0xC0){
//             bytes = 2; // 2字节字符
//         }
//         byteIndex+=bytes
//         charIndex++
//     }
//     if(byteIndex!=index){
//         return -1
//     }
//     var code =0
//     var lead=Int64(str[index])
//     var bytes=1

//     if (lead >= 0xF0) {
//         bytes = 4;
//         code = lead & 0x07;
//     } else if (lead >= 0xE0) {
//         bytes = 3;
//         code = lead & 0x0F;
//     } else if (lead >= 0xC0) {
//         bytes = 2;
//         code = lead & 0x1F;
//     } else {
//         return lead; // ASCII字符
//     }
//     var i=1
//     for(i in 1..bytes){
//         code<<=6
//         code += Int64(str[index + i]) & 0x3F;
//     }
//     return code

// }
// func charCodeAtUtf8(str:String,index:Int64):Int64{
//     if(index<0||index>=str.size){
//         return -2
//     }
//     var charIndex=0
//     var byteIndex=0
//     while(byteIndex<str.size&&charIndex<index){
//         var lead=Int64(str[byteIndex])
//         var bytes=1
//         if(lead>=0xF0){
//             bytes=4 // 4字节字符
//         }else if(lead>=0xE0){
//             bytes=3 // 3字节字符（常见于中文字符）
//         }else if(lead>=0xC0){
//             bytes = 2; // 2字节字符
//         }
//         byteIndex+=bytes
//         charIndex++
//     }
//     if(charIndex!=index||byteIndex>=str.size){
//         return -1// Character not found or index out of range
//     }
//     var code =0
//     var lead=Int64(str[byteIndex])
//     var bytes=1

//     if (lead >= 0xF0) {
//         bytes = 4;
//         code = lead & 0x07;
//     } else if (lead >= 0xE0) {
//         bytes = 3;
//         code = lead & 0x0F;
//     } else if (lead >= 0xC0) {
//         bytes = 2;
//         code = lead & 0x1F;
//     } else {
//         return lead; // ASCII字符
//     }
//     var i=1
//     for(i in 1..bytes){
//         code<<=6
//         code += Int64(str[byteIndex + i]) & 0x3F;
//     }
//     return code

// }

// func getUtf8StringLength(str:String){
//     var length=0
//     var i=0
//     while(i<str.size){
//         var lead=Int64(str[i])
//         if(lead<0x80){
//             // ASCII character (1 byte)
//             i+=1
//         }else if ((lead & 0xE0) == 0xC0) {
//             // 2-byte character
//             i += 2
//         } else if ((lead & 0xF0) == 0xE0) {
//             // 3-byte character (common for Chinese characters)
//             i += 3
//         } else if ((lead & 0xF8) == 0xF0) {
//             // 4-byte character
//             i += 4
//         } 
//         length++
//     }
//     return length
// }



main():Unit{
    // var buffer:Array<Byte>=[1]
    // println(buffer is Array<Byte>)
    // println(encodeUtf8("中文"))
    // println(decode("4S4K3ZUWQ4======",false))
    // println(decode("IJQXGZJWGTTJRL7EXCAOPKFO4WP3VZUWXQ3DJZMARPSY7L7FRCL6LDNQ4WWZPZMFQPSL5BXIUGUOPJF24S5IZ2MAWLSYRNXIWOD6NFUZ46NIJ2FBVDT2JOXGS246NM4V",false))
    // var codePoints=[65, 66, 67, -1, 0x1F4A9]
    // println(fromCharCode((67342>> 10) + 0xD800))
    // println(decode("6CQJZDQ=",false))
    // println()

    // let y:Int64=((67342>> 10) + 0xD800)
    // let x:Rune=
    // println(x)
    
    // println(getUtf8StringLength(str))
    //unicode 和hash不同需要个转换
    // println(charCodeAtUtf8(str,0))
    // println(charCodeAtUtf8(str,1))
    // println(charCodeAtUtf8(str,2))
    // println(charCodeAtUtf8(str,3))
    // println(charCodeAtUtf8(str,4))
    // var str="中文"
    // println(str[0])
    // println(str[1])
    // println(str[2])
    // println(str[3])
    // println(str[1])

    // println(getUtf8StringLength(str))
    // println(charCodeAtUtf8(str,3))
    // println(str.size)
    // println(encode("你好啊",false))
    // println(str[0])
    // println(str[2])
    // println(str.tryGet(0).hashCode())
    // println(str.tryGet(2).hashCode())
    // println(str.tryGet(3).hashCode())
    // throw Exception("hahha ")
    var str="IJQXGZJWGTTJRL7EXCAOPKFO4WP3VZUWXQ3DJZMARPSY7L7FRCL6LDNQ4WWZPZMFQPSL5BXIUGUOPJF24S5IZ2MAWLSYRNXIWOD6NFUZ46NIJ2FBVDT2JOXGS246NM4V"
    println(testVaildBase32(str))
    // println(decode("1 ======",false))
    // println(decode("JBSWY3A=",true))
    // var str ="JBSWY3DP"
    // println(str.indexOf("=").hashCode())
    // println(decode("JBSWY3DP",true))
}