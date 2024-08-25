package hibase32cj.test
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*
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