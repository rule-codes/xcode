#if Release
    public import Release_App
    public import Xcode_Archive

    extension Release.App.Archive {
        public static func xcode(_ archive: Xcode.Archive) -> Self {
            Self(
                build: { input throws(Release.App.Failure) in
                    let request = input.request
                    do throws(Xcode.Archive.Failure) {
                        try archive.build(
                            .init(
                                workspace: request.workspace,
                                scheme: request.scheme,
                                destination: request.platform?.destination,
                                team: request.team,
                                archive: request.archive,
                                derived: request.derived
                            )
                        )
                    } catch {
                        throw .init(error.description)
                    }
                },
                export: { input throws(Release.App.Failure) in
                    let options: Xcode.Archive.Options =
                        switch input.method {
                        case .developerID: .init(method: .developerID)
                        case .appStore(let team): .init(method: .appStoreConnect, team: team)
                        }
                    do throws(Xcode.Archive.Failure) {
                        try archive.export(input.archive, to: input.folder, as: options)
                    } catch {
                        throw .init(error.description)
                    }
                }
            )
        }
    }
#endif
