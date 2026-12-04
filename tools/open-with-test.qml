// Opens a document in LibreOffice the way File Manager's "Open with another app" does
// (its FileOpener.qml: a ContentPeerPicker with ContentHandler.Destination and the type from
// the file's extension, through File Manager's own contenttyperesolver.js, copied next to this file).
// The file name comes from the DOCNAME placeholder that open-with-test.sh fills in. Run under File Manager's profile and app id (tools/open-with-test.sh),
// with the document in its cache folder.
import QtQuick 2.7
import Lomiri.Content 1.3
import "contenttyperesolver.js" as Resolver

Item {
    property var transfer: null
    ContentPeerModel {
        id: peers
        property string docName: 'DOCNAME'
        contentType: Resolver.resolveContentType('file:///x/' + docName)
        Component.onCompleted: console.log('contentType for ' + docName + ': ' + contentType)
        handler: ContentHandler.HANDLER
        onFindPeersCompleted: {
            var names = []
            for (var i = 0; i < peers.peers.length; ++i)
                names.push(peers.peers[i].appId)
            console.log('offered: ' + names.join(', '))
            for (i = 0; i < peers.peers.length; ++i) {
                var peer = peers.peers[i]
                if (peer.appId.indexOf('libreoffice.juujbyg_a-libreoffice') === 0) {
                    transfer = peer.request()
                    transfer.stateChanged.connect(function() {
                        console.log('transfer state ' + transfer.state)
                        if (transfer.state === ContentTransfer.InProgress) {
                            transfer.items = [item.createObject(null, { url: Qt.resolvedUrl(peers.docName) })]
                            transfer.state = ContentTransfer.Charged
                        }
                    })
                    console.log('requested ' + peer.appId)
                    return
                }
            }
            console.log('LibreOffice not offered for Open with')
        }
    }
    Component { id: item; ContentItem {} }
    Timer { interval: 20000; running: true; onTriggered: Qt.quit() }
}
