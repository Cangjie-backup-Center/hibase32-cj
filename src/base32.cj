package hibase32cj

import std.collection.*
import std.unicode.*

var BASE32_ENCODE_CHAR = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567'.split('')
var BASE32_DECODE_CHAR = HashMap<String,Int64> (
    [ ("A", 0), ("B", 1), ("C", 2), ("D", 3), ("E", 4), 
    ("F", 5), ("G", 6), ("H", 7), ("I", 8), ("J", 9), 
    ("K", 10), ("L", 11), ("M", 12), ("N", 13), ("O", 14), 
    ("P", 15), ("Q", 16), ("R", 17), ("S", 18), ("T", 19), 
    ("U", 20), ("V", 21), ("W", 22), ("X", 23), ("Y", 24), 
    ("Z", 25), ("2", 26), ("3", 27), ("4", 28), ("5", 29), 
    ("6", 30), ("7", 31)]
)

var blocks = [0,0,0,0,0,0,0,0]

public open class InvalidUtf8Exception <: Exception {

    var position:Int64 = 0
    var str = ""

    public init() {
        super("InvalidUtf8Exception")
    }
    public init(position:Int64,str:String) {
        this.position=position
        this.str=str
    }

    public open func printException() {
        println('Decoded data is not valid UTF-8. Maybe try base32.decode.asBytes()? Partial data after reading ${position} bytes:${str} <-')
        throw InvalidUtf8Exception()
    }
}
//若包含超平面字符则抛出异常
public open class InvalidCharException <: Exception {

    var position:Int64 = 0
    var str = ""

    public init() {
        super("InvalidCharException")
    }
    public open func printException() {
        //打印错误信息包含超平面字符
        println('Data error contains hyperplane characters')
        throw InvalidCharException()
    }
}

public func testVaildBase32(str:String):Bool {

    var result = true
    let validCharacters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567="

    for (rune in str) {
        if(!validCharacters.contains(Rune(rune).toString())){
            result = false
            return result
        }
    }
    return result
}

public func getUtf8StringLength(str:String) {

    var length = 0
    var i = 0

    while (i<str.size) {
        var lead = Int64(str[i])
        if(lead<0x80){
            i += 1
        }else if ((lead & 0xE0) == 0xC0) {
            i += 2
        } else if ((lead & 0xF0) == 0xE0) {
            i += 3
        } else if ((lead & 0xF8) == 0xF0) {
            i += 4
            length += 1 //超平面字符长度为2
        } 
        length++
    }
    return length
}


public func charCodeAtUtf8(str:String,index:Int64):Int64 {

    if (index < 0 || index >= str.size) {
        return -1
    }

    var charIndex = 0
    var byteIndex = 0

    while(byteIndex < str.size && charIndex < index) {
        var lead = Int64(str[byteIndex])
        var bytes = 1
        if (lead >= 0xF0) {
            bytes = 4 // 4字节字符
        }else if (lead >= 0xE0) {
            bytes=3 // 3字节字符（常见于中文字符）
        }else if (lead >= 0xC0){
            bytes = 2; // 2字节字符
        }
        byteIndex += bytes
        charIndex++
    }
    if(charIndex != index || byteIndex >= str.size) {
        return -1
    }
    
    var code = 0
    var lead = Int64(str[byteIndex])
    var bytes = 1

    if (lead >= 0xF0) {
        bytes = 4;
        code = lead & 0x07;
    } else if (lead >= 0xE0) {
        bytes = 3;
        code = lead & 0x0F;
    } else if (lead >= 0xC0) {
        bytes = 2;
        code = lead & 0x1F;
    } else {
        return lead; // ASCII字符
    }
    for(i in 1..bytes) {
        code <<= 6
        code += Int64(str[byteIndex + i]) & 0x3F;
    }
    if(code >= 0x10000) {
        //对于超平面字符，由于Rune()的问题，先不做处理，如果有超平面字符则抛出异常
        var exception = InvalidCharException()
        try {
            throw exception
        } catch(_) {
            exception.printException()
        }

        //     let highSurrogate = ((code - 0x10000) >> 10) + 0xD800
        //     let lowSurrogate = ((code - 0x10000) & 0x3FF) + 0xDC00
        //     ////超平面字符长度为2，分别返回highSurrogate和lowSurrogate
            
        //     if (higherChar) {
        //         higherChar=false
        //         return highSurrogate
        //     }else{
        //         higherChar=true
        //         return lowSurrogate
        //     }
    }
    return code
}

public func unsignedRightShift(value:Int64,shift:Int64):Int64 {

    let tmpshift = shift % 32

    if (tmpshift == 0) {
        return value
    }
    else{
        var shifted:Int64 = value >> tmpshift
        var mask:Int64 = (1<<(32-tmpshift)) - 1
        return shifted & mask
    }
}

public func substr(str:String,length:Int64):String {

    var result:String = '...'
    var start:Int64 = 0
    var strLength:Int64 = 0
    var tmpLength = length
    strLength = str.size

    if (length < 0) {
        tmpLength = strLength + tmpLength
    }
    start = strLength - tmpLength
    for (i in start..strLength) {
        result = result + str.toRuneArray()[i].toString()
    }
    return result
}

public func charCodeAt(str:String,index:Int64):Int64 {
    var result:Int64 = 0
    result = str.get(index).hashCode()
    return result
}

public func throwInvalidUtf8(position:Int64,partial:String) {
    var tmpString = partial

    if(partial.size > 10){
        try {
            tmpString = substr(partial,-10)
        }catch(_){}
    }
    var exception = InvalidUtf8Exception(position,tmpString)
    try {
        throw exception
    } catch(_) {
        exception.printException()
    }
}

public func toUtf8String(bytes:ArrayList<Int64>):String {

    var str:String = ''
    var length = bytes.size
    var i:Int64 = 0
    var followingChars = 0
    var b:Int64
    var c:Int64 = 0 

    while(i < length) {
        b = bytes[i]
        i = i+1
        if(b <= 0x7F) {
            str = str + Rune(b).toString()
            continue
        } else if( b > 0xBF && b <= 0xDF) {
            c = b & 0x1F
            followingChars = 1
        } else if(b <= 0xEF){
            c = b & 0x0F
            followingChars = 2
        } else if( b <= 0xF7){
            c = b & 0x07
            followingChars = 3
        } else {
            throwInvalidUtf8(i,str)
        }
        for( _ in 0..followingChars) {
            b = bytes[i]
            i = i + 1
            if(b < 0x80 || b > 0xBF) {
                throwInvalidUtf8(i,str)
            }
            c <<= 6
            c += b & 0x3F
        }
        if(c >= 0xD800 && c <= 0xDFFF) {
            throwInvalidUtf8(i,str)
        }
        if(c > 0x10FFFF) {
            throwInvalidUtf8(i,str)
        }
        if(c <= 0xFFFF) {
            str = str + Rune(c).toString()
        }else {
            c -= 0x10000
            str += Rune((c >> 10) + 0xD800).toString() //Cangjie cannot create rune with 55361
            str += Rune((c & 0x3FF) + 0xDC00).toString()
        }
    }
    return str
}

public func decodeAsBytes(base32Str:String):ArrayList<Int64> {

    var bytes = ArrayList<Int64>(100)
    var tmpBase32Str = base32Str

    if(tmpBase32Str.isEmpty()) {
        return bytes
    } else if (!testVaildBase32(tmpBase32Str)) {
        throw Exception("Invalid base32 characters")
    }
    tmpBase32Str = tmpBase32Str.replace("=","")

    var v1:Int64
    var v2:Int64
    var v3:Int64
    var v4:Int64
    var v5:Int64
    var v6:Int64
    var v7:Int64
    var v8:Int64
    var length = tmpBase32Str.size
    var count = length >> 3 << 3
    var i = 0

    while (i < count) {
        v1 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v2 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v3 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v4 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v5 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v6 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v7 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v8 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        bytes.append((v1 << 3 | unsignedRightShift(v2,2)) & 255)
        bytes.append((v2 << 6 | v3 << 1 | unsignedRightShift(v4,4)) & 255)
        bytes.append((v4 << 4 | unsignedRightShift(v5,1)) & 255)
        bytes.append((v5 << 7 | v6 << 2 | unsignedRightShift(v7,3)) & 255)
        bytes.append((v7 << 5 | v8) & 255)
}
    var remain = length -count
    if(remain == 2) {
        v1 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v2 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        bytes.append((v1 << 3 | unsignedRightShift(v2,2)) & 255)
    } else if(remain == 4) {
        v1 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v2 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v3 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v4 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        bytes.append((v1 << 3 | unsignedRightShift(v2,2)) & 255)
        bytes.append((v2 <<6 | v3 <<1 | unsignedRightShift(v4,4)) & 255)
    } else if(remain == 5) {
        v1 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v2 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v3 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v4 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v5 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        bytes.append((v1 << 3 | unsignedRightShift(v2,2)) & 255)
        bytes.append((v2 << 6 | v3 << 1 | unsignedRightShift(v4,4)) & 255)
        bytes.append((v4 << 4 | unsignedRightShift(v5,1)) & 255)
    } else if(remain == 7) {
        v1 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v2 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v3 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v4 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v5 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v6 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        v7 = BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i = i + 1
        bytes.append((v1 << 3 | unsignedRightShift(v2,2)) & 255)
        bytes.append((v2 << 6 | v3 << 1 | unsignedRightShift(v4,4)) & 255)
        bytes.append((v4 << 4 | unsignedRightShift(v5,1)) & 255)
        bytes.append((v5 << 7 | v6 << 2 |  unsignedRightShift(v7,3)) & 255)
    }
    return bytes
}

public func encodeAscii(str:String):String {

    var v1:Int64
    var v2:Int64
    var v3:Int64
    var v4:Int64
    var v5:Int64
    var base32Str = ''
    var length = str.size
    var i = 0
    var count = Int64(length / 5) * 5

    while(i < count) {
        v1 = charCodeAt(str,i)
        i = i + 1
        v2 = charCodeAt(str,i)
        i = i + 1
        v3 = charCodeAt(str,i)
        i = i + 1
        v4 = charCodeAt(str,i)
        i = i + 1
        v5 = charCodeAt(str,i)
        i = i + 1
        base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
        BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
        BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
        BASE32_ENCODE_CHAR[(v2 << 4 | unsignedRightShift(v3,4)) & 31] +
        BASE32_ENCODE_CHAR[(v3 << 1 | unsignedRightShift(v4,7)) & 31] +
        BASE32_ENCODE_CHAR[(unsignedRightShift(v4,2)) & 31] +
        BASE32_ENCODE_CHAR[(v4 << 3 | unsignedRightShift(v5,5)) & 31] +
        BASE32_ENCODE_CHAR[v5 & 31]
    }
        var remain = length - count
        if(remain == 1) {
            v1 = charCodeAt(str,i)
            base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
            BASE32_ENCODE_CHAR[(v1 << 2) & 31] +
            '======';
        } else if(remain == 2) {
            v1 = charCodeAt(str,i)
            i = i + 1
            v2 = charCodeAt(str,i)
            base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
            BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
            BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
            BASE32_ENCODE_CHAR[(v2 << 4) & 31] +
            '====';
        } else if(remain == 3) {
            v1 = charCodeAt(str,i)
            i = i + 1
            v2 =charCodeAt(str,i)
            i = i + 1
            v3 = charCodeAt(str,i)
            base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
            BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
            BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
            BASE32_ENCODE_CHAR[(v2 << 4 | unsignedRightShift(v3,4)) & 31] +
            BASE32_ENCODE_CHAR[(v3 << 1) & 31] +
            '===';
        } else if(remain == 4) {
            v1 = charCodeAt(str,i)
            i = i + 1
            v2 = charCodeAt(str,i)
            i = i + 1
            v3 = charCodeAt(str,i)
            i = i + 1
            v4 = charCodeAt(str,i)
            base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
            BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
            BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
            BASE32_ENCODE_CHAR[(v2 << 4 | unsignedRightShift(v3,4)) & 31] +
            BASE32_ENCODE_CHAR[(v3 << 1 | unsignedRightShift(v4,7)) & 31] +
            BASE32_ENCODE_CHAR[(unsignedRightShift(v4,2)) & 31] +
            BASE32_ENCODE_CHAR[(v4 << 3) & 31] +
            '=';
        }
    return base32Str
}

public func encodeBytes(bytes:Array<Int64>):String {

    var v1:Int64
    var v2:Int64
    var v3:Int64
    var v4:Int64
    var v5:Int64
    var base32Str = ''
    var length = bytes.size
    var i = 0
    var count = Int64(length / 5) * 5

    while(i < count) {
        v1 = bytes[i]
        i = i + 1
        v2 = bytes[i]
        i = i + 1
        v3 = bytes[i]
        i = i + 1
        v4 = bytes[i]
        i = i + 1
        v5 = bytes[i]
        i = i + 1
        base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
        BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
        BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
        BASE32_ENCODE_CHAR[(v2 << 4 | unsignedRightShift(v3,4)) & 31] +
        BASE32_ENCODE_CHAR[(v3 << 1 | unsignedRightShift(v4,7)) & 31] +
        BASE32_ENCODE_CHAR[(unsignedRightShift(v4,2)) & 31] +
        BASE32_ENCODE_CHAR[(v4 << 3 | unsignedRightShift(v5,5)) & 31] +
        BASE32_ENCODE_CHAR[v5 & 31]
    }

    var remain = length - count
    if(remain == 1) {
        v1 = bytes[i]
        base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
        BASE32_ENCODE_CHAR[(v1 << 2) & 31] +
        '======';
    } else if(remain == 2) {
        v1 = bytes[i]
        i = i + 1
        v2 = bytes[i]
        base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
        BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
        BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
        BASE32_ENCODE_CHAR[(v2 << 4) & 31] +
        '====';
    } else if(remain == 3) {
        v1 = bytes[i]
        i = i + 1
        v2 = bytes[i]
        i = i + 1
        v3 = bytes[i]
        base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
        BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
        BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
        BASE32_ENCODE_CHAR[(v2 << 4 | unsignedRightShift(v3,4)) & 31] +
        BASE32_ENCODE_CHAR[(v3 << 1) & 31] +
        '===';
    } else if(remain == 4) {
        v1 = bytes[i]
        i = i + 1
        v2 = bytes[i]
        i = i + 1
        v3 = bytes[i]
        i = i + 1
        v4 = bytes[i]
        base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
        BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
        BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
        BASE32_ENCODE_CHAR[(v2 << 4 | unsignedRightShift(v3,4)) & 31] +
        BASE32_ENCODE_CHAR[(v3 << 1 | unsignedRightShift(v4,7)) & 31] +
        BASE32_ENCODE_CHAR[(unsignedRightShift(v4,2)) & 31] +
        BASE32_ENCODE_CHAR[(v4 << 3) & 31] +
        '=';
    }
    return base32Str
}

public func encodeUtf8(str:String):String {

    var v1:Int64
    var v2:Int64
    var v3:Int64
    var v4:Int64
    var v5:Int64
    var code:Int64
    var end=false 
    var base32Str = ''
    var index = 0
    var i:Int64
    var start = 0
    var bytes = 0
    var length = getUtf8StringLength(str)
    
    if(str.isEmpty()){
        return base32Str
    }
    do{
        blocks[0] = blocks[5]
        blocks[1] = blocks[6]
        blocks[2] = blocks[7]
        i = start
        while(index < length && i < 5){
            code = charCodeAtUtf8(str,index)
            if(code < 0x80) {
                blocks[i] = code 
                i = i + 1
            } else if(code < 0x800) {
                blocks[i] = 0xc0 | (code >> 6)
                i = i + 1
                blocks[i] = 0x80 | (code & 0x3f)
                i = i + 1
            } else if (code < 0xd800 || code >= 0xe000) {
                blocks[i] = 0xe0 | (code >> 12)
                i = i + 1
                blocks[i] = 0x80 | ((code >> 6) & 0x3f)
                i = i + 1
                blocks[i] = 0x80 | (code & 0x3f)
                i = i + 1
            }else {
                //对于超平面字符，由于Rune()的问题，先不做处理，如果有超平面字符则抛出异常
                var exception = InvalidCharException()
                try {
                    throw exception
                } catch(_) {
                    exception.printException()
                }
                // index = index + 1
                // if(higherChar) { //对于补充平面字符是否为高位点，若higherChar为false，则仍对对补充平面符获取code，但返回的为低位的 
                //     code = 0x10000 + (((code & 0x3ff) << 10) | (charCodeAtUtf8(str,index)& 0x3ff))
                // } else {
                //     code = 0x10000 + (((code & 0x3ff) << 10) | (charCodeAtUtf8(str,index-1)& 0x3ff))
                // }
                // blocks[i] = 0xf0 | (code >> 18)
                // i = i + 1
                // blocks[i] = 0x80 | ((code >> 12) & 0x3f)
                // i = i + 1
                // blocks[i] = 0x80 | ((code >> 6) & 0x3f)
                // i = i + 1
                // blocks[i] = 0x80 | (code & 0x3f)
                // i = i + 1
            }
             index = index + 1
        }
            bytes = bytes + i - start
            start = i - 5
            if(index == length) {
                index = index + 1
            } 
            if(index > length && i < 6) {
                end = true
            }
            v1 = blocks[0]
            if(i > 4) {
                v2 = blocks[1];
                v3 = blocks[2];
                v4 = blocks[3];
                v5 = blocks[4];
                base32Str =base32Str + BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)]+
                BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
                BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
                BASE32_ENCODE_CHAR[(v2 << 4 | unsignedRightShift(v3,4)) & 31] +
                BASE32_ENCODE_CHAR[(v3 << 1 | unsignedRightShift(v4,7)) & 31] +
                BASE32_ENCODE_CHAR[(unsignedRightShift(v4,2)) & 31] +
                BASE32_ENCODE_CHAR[(v4 << 3 | unsignedRightShift(v5,5)) & 31] +
                BASE32_ENCODE_CHAR[v5 & 31];
            } else if(i == 1) {
                 base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] + BASE32_ENCODE_CHAR[(v1 << 2) & 31] + '======';
            } else if(i == 2) {
                v2 = blocks[1];
                base32Str = base32Str + BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
                BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
                BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
                BASE32_ENCODE_CHAR[(v2 << 4) & 31] +
                '====';
            } else if(i == 3) {
                v2 = blocks[1];
                v3 = blocks[2];
                base32Str = base32Str + BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
                BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
                BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
                BASE32_ENCODE_CHAR[(v2 << 4 | unsignedRightShift(v3,4)) & 31] +
                BASE32_ENCODE_CHAR[(v3 << 1) & 31] +
                '===';
            }else{
                v2 = blocks[1];
                v3 = blocks[2];
                v4 = blocks[3];
                base32Str = base32Str + BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
                BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
                BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
                BASE32_ENCODE_CHAR[(v2 << 4 | unsignedRightShift(v3,4)) & 31] +
                BASE32_ENCODE_CHAR[(v3 << 1 | unsignedRightShift(v4,7)) & 31] +
                BASE32_ENCODE_CHAR[(unsignedRightShift(v4,2)) & 31] +
                BASE32_ENCODE_CHAR[(v4 << 3) & 31] +
                '='; 
            }
    }while(!end)
    return base32Str
}

public func encode(input:Any,asciiOnly:Bool):String {

    var base32Str = ''
    if(input is String) {
        var inputOption = input as String
        var inputStr:String = inputOption.getOrThrow()
        if(asciiOnly) {
            base32Str=encodeAscii(inputStr)
        } else {
            base32Str=encodeUtf8(inputStr)
        } 
    } else if(input is Array<Int64>) {
        var inputOption = input as Array<Int64>
        var inputArrayList:Array<Int64> = inputOption.getOrThrow()
        base32Str = encodeBytes(inputArrayList)
    } else if(input is Array<UInt8>) {
        var inputOption = input as Array<UInt8>
        var inputArrayList:Array<UInt8> = inputOption.getOrThrow()
        var length = inputArrayList.size
        var arry = Array<Int64>(length, repeat: 0)
        for(i in 0..length) {
            arry[Int64(i)] = Int64(inputArrayList[Int64(i)])
        }
        base32Str = encodeBytes(arry)
    }
    return base32Str
}

public func decode(base32Str:String,asciiOnly:Bool):String {
    
    var str = ""
    if(!asciiOnly) {
        str = toUtf8String(decodeAsBytes(base32Str))
        return str
    }

    if(base32Str.isEmpty()) {
        return str
    } else if(!testVaildBase32(base32Str)) {
        throw Exception("Invalid base32 characters")
    }

    var v1:Int64
    var v2:Int64
    var v3:Int64
    var v4:Int64
    var v5:Int64
    var v6:Int64
    var v7:Int64
    var v8:Int64
    var length = base32Str.indexOf("=").hashCode()
    if(length == 0) {
        length = base32Str.size
    }
    
    var count = length >> 3 << 3
    var i = 0
    while(i < count){
        v1 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
        i = i + 1
        v2 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
        i = i + 1
        v3 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
        i = i + 1
        v4 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
        i = i + 1
        v5 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
        i = i + 1
        v6 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
        i = i + 1
        v7 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
        i = i + 1
        v8 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
        i = i + 1
        str += Rune((v1 << 3 | unsignedRightShift(v2,2)) & 255).toString()+
            Rune((v2 << 6 | v3 << 1 | unsignedRightShift(v4,4)) & 255).toString()+
            Rune((v4 << 4 |unsignedRightShift(v5,1)) & 255).toString()+
            Rune((v5 << 7 | v6 << 2 | unsignedRightShift(v7,3)) & 255).toString()+
            Rune((v7 << 5 | v8) & 255).toString()
    }
        var remain = length - count
        if(remain==2) {
            v1 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            v2 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            str += Rune((v1 << 3 | unsignedRightShift(v2,2)) & 255).toString()
        } else if(remain == 4) {
            v1 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            v2 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            v3 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            v4 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            str += Rune((v1 << 3 | unsignedRightShift(v2,2)) & 255).toString()+
            Rune((v2 << 6 | v3 << 1 | unsignedRightShift(v4,4)) & 255).toString()
        } else if( remain == 5) {
            v1 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            v2 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            v3 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            v4 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            v5 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            str += Rune((v1 << 3 | unsignedRightShift(v2,2)) & 255).toString()+
            Rune((v2 << 6 | v3 << 1 | unsignedRightShift(v4,4)) & 255).toString()+
            Rune((v4 << 4 | unsignedRightShift(v5,1)) & 255).toString()
        } else if(remain == 7) {
            v1 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            v2 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            v3 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            v4 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            v5 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            v6 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            v7 = BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i = i + 1
            str += Rune((v1 << 3 | unsignedRightShift(v2,2)) & 255).toString()+
            Rune((v2 << 6 | v3 << 1 | unsignedRightShift(v4,4)) & 255).toString()+
            Rune((v4 << 4 | unsignedRightShift(v5,1)) & 255).toString()+
            Rune((v5 << 7 | v6 << 2 | unsignedRightShift(v7,3)) & 255).toString()
        }
    return str
}
