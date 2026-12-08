#if canImport(CoreBluetooth)
import XCTest
@testable import CuktechBle

/// 0xFE95 广播解析回归用例；地址使用示例值。
final class MiBeaconAdvertisementTests: XCTestCase {

    /// CUKTECH 10 号 Ultra（productId 0x660E）的示例广播。
    /// 布局：帧控制(2, LE) | productId(2, LE) | 计数(1) | MAC(6, 小端)
    private let bare: [UInt8] = [
        0x10, 0x59,              // 帧控制 0x5910：bit4 置位 = 带 MAC
        0x0E, 0x66,              // productId 0x660E
        0x00,                    // 帧计数
        0xFF, 0xEE, 0xDD, 0xCC, 0xBB, 0xAA,   // 示例 MAC，小端
    ]

    func testParsesBarePayload() {
        let adv = MiBeaconAdvertisement.parse(serviceData: Data(bare))
        XCTAssertNotNil(adv, "裸 payload 必须能解析（这就是当初挂掉的那条路径）")
        XCTAssertEqual(adv?.macString, "AA:BB:CC:DD:EE:FF")
        XCTAssertEqual(adv?.productId, 0x660E)
    }

    func testParsesPayloadWithServiceUUIDPrefix() {
        // 有的环境会把 2 字节 UUID 头一起给过来，这种也得认
        let adv = MiBeaconAdvertisement.parse(serviceData: Data([0x95, 0xFE] + bare))
        XCTAssertEqual(adv?.macString, "AA:BB:CC:DD:EE:FF")
        XCTAssertEqual(adv?.productId, 0x660E)
    }

    func testRejectsWhenMacBitIsClear() {
        var noMac = bare
        noMac[0] = 0x00    // 帧控制 0x5900：bit4 = 0，后面不带 MAC
        XCTAssertNil(MiBeaconAdvertisement.parse(serviceData: Data(noMac)))
    }

    func testRejectsTruncatedPayload() {
        XCTAssertNil(MiBeaconAdvertisement.parse(serviceData: Data(bare.prefix(8))))
        XCTAssertNil(MiBeaconAdvertisement.parse(serviceData: Data()))
    }
}
#endif
