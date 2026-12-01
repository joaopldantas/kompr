import AVFoundation
import Foundation
import Testing
@testable import KomprCore

@Suite("Classificação de erros")
struct KomprErrorTests {
    @Test("disco cheio em qualquer domínio", arguments: [
        NSError(domain: NSPOSIXErrorDomain, code: Int(ENOSPC)),
        NSError(domain: NSCocoaErrorDomain, code: NSFileWriteOutOfSpaceError),
        NSError(domain: AVFoundationErrorDomain, code: AVError.Code.diskFull.rawValue)
    ])
    func diskFull(error: NSError) {
        #expect(KomprError.classify(error) == .diskFull)
    }

    @Test("encontra a causa real em erros aninhados")
    func underlyingError() {
        let posix = NSError(domain: NSPOSIXErrorDomain, code: Int(ENOSPC))
        let wrapped = NSError(
            domain: AVFoundationErrorDomain,
            code: AVError.Code.unknown.rawValue,
            userInfo: [NSUnderlyingErrorKey: posix]
        )
        #expect(KomprError.classify(wrapped) == .diskFull)
    }

    @Test("cancelamento")
    func cancellation() {
        #expect(KomprError.classify(CancellationError()) == .cancelled)
        let avCancel = NSError(domain: AVFoundationErrorDomain, code: AVError.Code.operationCancelled.rawValue)
        #expect(KomprError.classify(avCancel) == .cancelled)
    }

    @Test("DRM")
    func drm() {
        let error = NSError(domain: AVFoundationErrorDomain, code: AVError.Code.contentIsProtected.rawValue)
        #expect(KomprError.classify(error) == .drmProtected)
    }

    @Test("arquivo corrompido ou truncado", arguments: [
        AVError.Code.fileFormatNotRecognized, .decodeFailed, .fileFailedToParse, .invalidSampleCursor
    ])
    func corrupted(code: AVError.Code) {
        let error = NSError(domain: AVFoundationErrorDomain, code: code.rawValue)
        guard case .unreadableFile = KomprError.classify(error) else {
            Issue.record("esperava unreadableFile")
            return
        }
    }

    @Test("KomprError passa direto; desconhecido vira falha de codificação")
    func passthroughAndFallback() {
        #expect(KomprError.classify(KomprError.noVideoTrack) == .noVideoTrack)
        let unknown = NSError(domain: "Other", code: 1, userInfo: [NSLocalizedDescriptionKey: "boom"])
        #expect(KomprError.classify(unknown) == .encodingFailed(reason: "boom"))
    }

    @Test("checagem de espaço em disco com margem de 20%")
    func diskSpaceCheck() {
        #expect(throws: Never.self) {
            try KomprError.checkDiskSpace(estimatedBytes: 100, availableBytes: 120)
        }
        #expect(throws: KomprError.insufficientDiskSpace(requiredBytes: 120, availableBytes: 119)) {
            try KomprError.checkDiskSpace(estimatedBytes: 100, availableBytes: 119)
        }
    }

    @Test("toda mensagem de erro é legível em português")
    func descriptions() {
        let errors: [KomprError] = [
            .unreadableFile(reason: "x"), .noVideoTrack, .drmProtected, .passthroughUnsupported(codec: "apcn"),
            .targetSizeTooSmall(minimumBytes: 1_000_000), .invalidDuration,
            .insufficientDiskSpace(requiredBytes: 2, availableBytes: 1), .diskFull,
            .outputNotWritable(reason: "x"), .cancelled, .encodingFailed(reason: "x")
        ]
        for error in errors {
            #expect(error.errorDescription?.isEmpty == false)
        }
    }
}
