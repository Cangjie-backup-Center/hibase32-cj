package hiBase32cj
import std.collection.*
import std.unicode.*

var BASE32_ENCODE_CHAR='ABCDEFGHIJKLMNOPQRSTUVWXYZ234567'.split('')
var BASE32_DECODE_CHAR = HashMap<String,Int64>(
    [ ("A", 0), ("B", 1), ("C", 2), ("D", 3), ("E", 4), 
    ("F", 5), ("G", 6), ("H", 7), ("I", 8), ("J", 9), 
    ("K", 10), ("L", 11), ("M", 12), ("N", 13), ("O", 14), 
    ("P", 15), ("Q", 16), ("R", 17), ("S", 18), ("T", 19), 
    ("U", 20), ("V", 21), ("W", 22), ("X", 23), ("Y", 24), 
    ("Z", 25), ("2", 26), ("3", 27), ("4", 28), ("5", 29), 
    ("6", 30), ("7", 31)]
    )
// BASE32_ENCODE_CHAR 是用于编码的字符表，每个字符代表一个 5 位的二进制数。
// BASE32_DECODE_CHAR 是解码表，用于将字符映射回对应的二进制值。
var blocks=[0,0,0,0,0,0,0,0]

open class InvalidUtf8Exception<:Exception{
    var position:Int64=0
    var str=""

    public init(position:Int64,str:String){
        this.position=position
        this.str=str
    }

    public open func printException(){
        println('Decoded data is not valid UTF-8. Maybe try base32.decode.asBytes()? Partial data after reading ${position} bytes:${str} <-')
    }
}

//无符号右移操作符成功实现
func unsignedRightShift(value:Int64,shift:Int64):Int64{
 
    let tmpshift = shift % 32
    if (tmpshift == 0) {
        return value
    }
    else{
        var shifted:Int64=value>>tmpshift
        var mask:Int64=(1<<(32-tmpshift))-1
        return shifted &mask
    }
   
}
//子串成功实现
func substr(str:String,length:Int64):String{
    var result:String='...'
    var start:Int64=0
    var strLength:Int64=0
    var tmpLength=length

    strLength=str.size

    if(length<0){
        tmpLength=strLength+tmpLength
    }

    start=strLength-tmpLength

    for(i in start..strLength){
        result=result+str.toRuneArray()[i].toString()
    }

    return result
}
//获取字符串中某个字符的Unicode
func charCodeAt(str:String,index:Int64):Int64{
    var result:Int64=0
    result=str.tryGet(index).hashCode()
    return result
}


func throwInvalidUtf8(position:Int64,partial:String){
    var tmpString=partial
    if(partial.size>10){
        tmpString=substr(partial,-10)
    }
    var exception =InvalidUtf8Exception(position,tmpString)
    try{
        throw exception
    }catch(_){
        exception.printException()
    }
}

func toUtf8String(bytes:ArrayList<Int64>):String{
    var str:String=''
    var length =bytes.size
    var i:Int64=0
    var followingChars=0
    var b:Int64
    var c:Int64=0

    while(i<length){
        b=bytes[i]
        i=i+1
        if(b<=0x7F){
            str=str+Rune(b).toString()
            continue
        }else if(b>0xBF&&b<=0xDF){
            c=b&0x1F
            followingChars=1
        }else if(b<=0xEF){
            c=b&0x0F
            followingChars=2
        }else if(b<=0xF7){
            c=b&0x07
            followingChars=3
        }else{
            throwInvalidUtf8(i,str)
        }
        for( _ in 0..followingChars){
            b=bytes[i]
            i=i+1
            if(b<0x80||b>0xBF){
                throwInvalidUtf8(i,str)
            }
            c<<=6
            c+=b&0x3F
        }
        if(c>=0xD800&&c<=0xDFFF){
            throwInvalidUtf8(i,str)
        }
        if(c>0x10FFFF){
            throwInvalidUtf8(i,str)
        }
        if(c<=0xFFFF){
            str=str+Rune(c).toString()
        }else{
            c-=0x10000
            str+=Rune((c >> 10) + 0xD800).toString()
            str+=Rune((c & 0x3FF) + 0xDC00).toString()
        }
    }
    return str
}
//testover
func decodeAsBytes(base32Str:String):ArrayList<Int64>{
    var bytes=ArrayList<Int64>(100)
    
    var tmpBase32Str=base32Str
    if(tmpBase32Str.isEmpty()){
        return bytes
    }else if(tmpBase32Str.contains("^[A-Z2-7=]+$")){
        throw Exception("Invalid base32 characters")
    }
    tmpBase32Str=tmpBase32Str.replace("=","")
    var v1:Int64
    var v2:Int64
    var v3:Int64
    var v4:Int64
    var v5:Int64
    var v6:Int64
    var v7:Int64
    var v8:Int64
    var length=tmpBase32Str.size
    
    var count=length>>3<<3
    var i=0
    while (i < count) {
    v1 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
    i=i+1
    v2 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
    i=i+1
    v3 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
    i=i+1
    v4 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
    i=i+1
    v5 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
    i=i+1
    v6 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
    i=i+1
    v7 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
    i=i+1
    v8 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
    i=i+1
    bytes.append((v1 << 3 | unsignedRightShift(v2,2)) & 255)
    bytes.append((v2<<6|v3<<1|unsignedRightShift(v4,4))&255)
    bytes.append((v4<<4|unsignedRightShift(v5,1))&255)
    bytes.append((v5<<7|v6<<2|unsignedRightShift(v7,3))&255)
    bytes.append((v7<<5|v8)&255)
}
    var remain=length -count
    if(remain ==2){
        v1=BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        v2=BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        bytes.append((v1 << 3 | unsignedRightShift(v2,2)) & 255)
    }else if(remain==4){
        v1=BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        v2=BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        v3=BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        v4=BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        bytes.append((v1 << 3 | unsignedRightShift(v2,2)) & 255)
        bytes.append((v2<<6|v3<<1|unsignedRightShift(v4,4))&255)
    }else if(remain==5){
        v1 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        v2 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        v3 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        v4 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        v5 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        bytes.append((v1 << 3 | unsignedRightShift(v2,2)) & 255)
        bytes.append((v2<<6|v3<<1|unsignedRightShift(v4,4))&255)
        bytes.append((v4<<4|unsignedRightShift(v5,1))&255)
    }else if(remain==7){
        v1 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        v2 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        v3 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        v4 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        v5 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        v6 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        v7 =BASE32_DECODE_CHAR[tmpBase32Str.toRuneArray()[i].toString()]
        i=i+1
        bytes.append((v1 << 3 | unsignedRightShift(v2,2)) & 255)
        bytes.append((v2<<6|v3<<1|unsignedRightShift(v4,4))&255)
        bytes.append((v4<<4|unsignedRightShift(v5,1))&255)
        bytes.append((v5<<7|v6<<2|unsignedRightShift(v7,3))&255)
    }
    return bytes
}

func encodeAscii(str:String):String{
    var v1:Int64
    var v2:Int64
    var v3:Int64
    var v4:Int64
    var v5:Int64
    var base32Str=''
    var length=str.size
    var i=0
    var count=Int64(length/5)*5
    while(i<count){
        v1 = charCodeAt(str,i)
        i=i+1
        v2 = charCodeAt(str,i)
        i=i+1
        v3 = charCodeAt(str,i)
        i=i+1
        v4 = charCodeAt(str,i)
        i=i+1
        v5 = charCodeAt(str,i)
        i=i+1
        base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
        BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
        BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
        BASE32_ENCODE_CHAR[(v2 << 4 | unsignedRightShift(v3,4)) & 31] +
        BASE32_ENCODE_CHAR[(v3 << 1 | unsignedRightShift(v4,7)) & 31] +
        BASE32_ENCODE_CHAR[(unsignedRightShift(v4,2)) & 31] +
        BASE32_ENCODE_CHAR[(v4 << 3 | unsignedRightShift(v5,5)) & 31] +
        BASE32_ENCODE_CHAR[v5 & 31]
    }
        var remain =length-count
        if(remain==1){
            v1=charCodeAt(str,i)
            base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
            BASE32_ENCODE_CHAR[(v1 << 2) & 31] +
            '======';
        }else if(remain==2){
            v1=charCodeAt(str,i)
            i=i+1
            v2=charCodeAt(str,i)
            base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
            BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
            BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
            BASE32_ENCODE_CHAR[(v2 << 4) & 31] +
            '====';
        }else if(remain==3){
            v1=charCodeAt(str,i)
            i=i+1
            v2=charCodeAt(str,i)
            i=i+1
            v3=charCodeAt(str,i)
            base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
            BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
            BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
            BASE32_ENCODE_CHAR[(v2 << 4 | unsignedRightShift(v3,4)) & 31] +
            BASE32_ENCODE_CHAR[(v3 << 1) & 31] +
            '===';
        }else if(remain==4){
            v1 = charCodeAt(str,i)
            i=i+1
            v2 = charCodeAt(str,i)
            i=i+1
            v3 = charCodeAt(str,i)
            i=i+1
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

func encodeBytes(bytes:Array<Int64>):String{
    var v1:Int64
    var v2:Int64
    var v3:Int64
    var v4:Int64
    var v5:Int64
    var base32Str=''
    var length=bytes.size
    var i=0
    var count=Int64(length/5)*5
    while(i<count){
        v1 = bytes[i]
        i=i+1
        v2 = bytes[i]
        i=i+1
        v3 = bytes[i]
        i=i+1
        v4 = bytes[i]
        i=i+1
        v5 = bytes[i]
        i=i+1
        base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
        BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
        BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
        BASE32_ENCODE_CHAR[(v2 << 4 | unsignedRightShift(v3,4)) & 31] +
        BASE32_ENCODE_CHAR[(v3 << 1 | unsignedRightShift(v4,7)) & 31] +
        BASE32_ENCODE_CHAR[(unsignedRightShift(v4,2)) & 31] +
        BASE32_ENCODE_CHAR[(v4 << 3 | unsignedRightShift(v5,5)) & 31] +
        BASE32_ENCODE_CHAR[v5 & 31]
    }

    var remain=length -count
    if(remain==1){
        v1 = bytes[i]
        base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
        BASE32_ENCODE_CHAR[(v1 << 2) & 31] +
        '======';
    }else if(remain==2){
        v1 = bytes[i]
        i=i+1
        v2 = bytes[i]
        base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
            BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
            BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
            BASE32_ENCODE_CHAR[(v2 << 4) & 31] +
            '====';
    }else if(remain==3){
        v1 = bytes[i]
        i=i+1
        v2 = bytes[i]
        i=i+1
        v3 = bytes[i]
        base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
        BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
        BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
        BASE32_ENCODE_CHAR[(v2 << 4 | unsignedRightShift(v3,4)) & 31] +
        BASE32_ENCODE_CHAR[(v3 << 1) & 31] +
        '===';
    }else if(remain==4){
        v1 = bytes[i]
        i=i+1
        v2 = bytes[i]
        i=i+1
        v3 = bytes[i]
        i=i+1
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

func encodeUtf8(str:String):String{
    var v1:Int64
    var v2:Int64
    var v3:Int64
    var v4:Int64
    var v5:Int64
    var code:Int64
    var end=false 
    var base32Str=''
    var index=0
    var i:Int64
    var start=0
    var bytes=0
    var length=str.size
    if(str.isEmpty()){
        return base32Str
    }
    do{
        blocks[0]=blocks[5]
        blocks[1]=blocks[6]
        blocks[2]=blocks[7]
        i=start
        while(index<length&&i<5){
           
            code=charCodeAt(str,index)
            if(code<0x80){
                blocks[i]=code 
                i=i+1
            }else if(code<0x800){
                blocks[i]=0xc0 | (code >> 6)
                i=i+1
                blocks[i]=0x80 | (code & 0x3f)
                i=i+1
            }else if (code < 0xd800 || code >= 0xe000) {
                blocks[i] = 0xe0 | (code >> 12)
                i=i+1
                blocks[i] = 0x80 | ((code >> 6) & 0x3f)
                i=i+1
                blocks[i] = 0x80 | (code & 0x3f)
                i=i+1
            }else {
                index=index+1
                code = 0x10000 + (((code & 0x3ff) << 10) | (charCodeAt(str,index)& 0x3ff))
                blocks[i] = 0xf0 | (code >> 18)
                i=i+1
                blocks[i] = 0x80 | ((code >> 12) & 0x3f)
                i=i+1
                blocks[i] = 0x80 | ((code >> 6) & 0x3f)
                i=i+1
                blocks[i] = 0x80 | (code & 0x3f)
                i=i+1
            }
             index=index+1
        }
            bytes=bytes+i-start
            start = i - 5
            if(index == length){
                index=index+1
            } 
            if(index>length&&i<6){
                end=true
            }
            v1=blocks[0]
            if(i>4){
                v2 = blocks[1];
                v3 = blocks[2];
                v4 = blocks[3];
                v5 = blocks[4];
                base32Str =base32Str+ BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)]+
                    BASE32_ENCODE_CHAR[(v1 << 2 |unsignedRightShift(v2,6)) & 31] +
                    BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
                    BASE32_ENCODE_CHAR[(v2 << 4 | unsignedRightShift(v3,4)) & 31] +
                    BASE32_ENCODE_CHAR[(v3 << 1 | unsignedRightShift(v4,7)) & 31] +
                    BASE32_ENCODE_CHAR[(unsignedRightShift(v4,2)) & 31] +
                    BASE32_ENCODE_CHAR[(v4 << 3 | unsignedRightShift(v5,5)) & 31] +
                    BASE32_ENCODE_CHAR[v5 & 31];
            }else if(i==1){
                 base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +BASE32_ENCODE_CHAR[(v1 << 2) & 31] +'======';
            }else if(i==2){
                 v2 = blocks[1];
                base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
                BASE32_ENCODE_CHAR[(v1 << 2 |unsignedRightShift(v2,6)) & 31] +
                BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
                BASE32_ENCODE_CHAR[(v2 << 4) & 31] +
                '====';
            }else if(i==3){
                v2 = blocks[1];
                v3 = blocks[2];
                base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
                BASE32_ENCODE_CHAR[(v1 << 2 | unsignedRightShift(v2,6)) & 31] +
                BASE32_ENCODE_CHAR[(unsignedRightShift(v2,1)) & 31] +
                BASE32_ENCODE_CHAR[(v2 << 4 | unsignedRightShift(v3,4)) & 31] +
                BASE32_ENCODE_CHAR[(v3 << 1) & 31] +
                '===';
            }else{
                v2 = blocks[1];
                v3 = blocks[2];
                v4 = blocks[3];
                base32Str += BASE32_ENCODE_CHAR[unsignedRightShift(v1,3)] +
                BASE32_ENCODE_CHAR[(v1 << 2 |unsignedRightShift(v2,6)) & 31] +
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

func encode(input:Any,asciiOnly:Bool):String{
    var base32Str=''
    if(input is String){
        var inputOption=input as String
        var inputStr:String=inputOption.getOrThrow()
        if(asciiOnly){
            base32Str=encodeAscii(inputStr)
            
        }else{
            base32Str=encodeUtf8(inputStr)
        } 
    }else if(input is Array<Int64>){
        var inputOption=input as Array<Int64>
        var inputArrayList:Array<Int64>=inputOption.getOrThrow()
        base32Str=encodeBytes(inputArrayList)
    }
    return base32Str
}

func decode(base32Str:String,asciiOnly:Bool):String{
    var str=""
    if(!asciiOnly){
        str =toUtf8String(decodeAsBytes(base32Str))
        return str
    }
    if(base32Str.isEmpty()){
        return ''
    }else if(base32Str.contains("^[A-Z2-7=]+$")){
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
    var length=base32Str.indexOf("=").hashCode()
    if(length==-1){
        length =base32Str.size
    }
    var count=length>>3<<3
    var i=0
    while(i<count){
        v1 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
        i=i+1
        v2 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
        i=i+1
        v3 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
        i=i+1
        v4 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
        i=i+1
        v5 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
        i=i+1
        v6 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
        i=i+1
        v7 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
        i=i+1
        v8 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
        i=i+1
        str += Rune((v1 << 3 | unsignedRightShift(v2,2)) & 255).toString()+
            Rune((v2 << 6 | v3 << 1 |unsignedRightShift(v4,4)) & 255).toString()+
            Rune((v4 << 4 |unsignedRightShift(v5,1)) & 255).toString()+
            Rune((v5 << 7 | v6 << 2 | unsignedRightShift(v7,3)) & 255).toString()+
            Rune((v7 << 5 | v8) & 255).toString()
    }
        var remain = length-count
        if(remain==2){
            v1 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            v2 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            str += Rune((v1 << 3 | unsignedRightShift(v2,2)) & 255).toString()
        }else if(remain==4){
            v1 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            v2 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            v3 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            v4 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            str += Rune((v1 << 3 | unsignedRightShift(v2,2)) & 255).toString()+
            Rune((v2 << 6 | v3 << 1 |unsignedRightShift(v4,4)) & 255).toString()
        }else if(remain==5){
            v1 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            v2 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            v3 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            v4 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            v5 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            str += Rune((v1 << 3 | unsignedRightShift(v2,2)) & 255).toString()+
            Rune((v2 << 6 | v3 << 1 |unsignedRightShift(v4,4)) & 255).toString()+
            Rune((v4 << 4 |unsignedRightShift(v5,1)) & 255).toString()
        }else if(remain==7){
            v1 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            v2 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            v3 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            v4 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            v5 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            v6 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            v7 =BASE32_DECODE_CHAR[base32Str.toRuneArray()[i].toString()]
            i=i+1
            str += Rune((v1 << 3 | unsignedRightShift(v2,2)) & 255).toString()+
            Rune((v2 << 6 | v3 << 1 |unsignedRightShift(v4,4)) & 255).toString()+
            Rune((v4 << 4 |unsignedRightShift(v5,1)) & 255).toString()+
            Rune((v5 << 7 | v6 << 2 | unsignedRightShift(v7,3)) & 255).toString()
        }
    return str
}
// 输入参数：
// base32Str: 要解码的 Base32 字符串。
// asciiOnly: 一个布尔值，用于指定解码后的输出是 UTF-8 字符串还是 ASCII 字符串。
// 功能：
// 如果 asciiOnly 为 false，则将 Base32 字符串解码为字节数组，并转换为 UTF-8 字符串。
// 如果 Base32 字符串为空，则直接返回空字符串。
// 如果 Base32 字符串中包含无效字符（非 A-Z、2-7 或 =），则抛出错误

// main():Unit{
//     // var a:String=''
//     // var b:Int64=125
//     // a=a+String.fromUtf8(UInt8(b))
//     // println(Rune(226))
    
//     // throwInvalidUtf8(10,"abcd5151999565115161516")
//     // var bytes:Array<Int64>=([72,101,108,108,111])
//     // var result=toUtf8String(bytes)
//     // println(result)

//     // var value=987654321
//     // var shift=55
//     // var result=unsignedRightShift(value,shift)
//     // println(result)
//     // var str='Abc'
//     // println(charCodeAt(str,0))

//     // println(encodeUtf8("zhenghaian"))
//     // println(Int64(5/2))
//     // var input:Any
//     // var input="10,52,30"
//     // println(input is String)
//     // println(encodeUtf8("lianma1"))
//     // println(encodeAscii("lianma1"))
//     // println(encodeBytes([65,20]))
//     println(encode("NEUSOWFWARE",true))
//     println(encode("NEUSOWFWARE",false))
//     println(encode([65],false))
//     var str='1=a'
//     println(str.indexOf('a').hashCode())
//     println(decode("JZCVKU2PK5DFOQKSIU======",false))
//     println(encode("NEUSOWFWARE",true))
//     // println(encodeUtf8("hello"))
//     println(decode(encode("SPRINGFRAMEWORK", true), true))
// }