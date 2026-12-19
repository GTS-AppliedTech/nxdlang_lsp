'use strict';

const {
  AutoLanguageClient
} = require('@savetheclocktower/atom-languageclient');

class NXDLanguageClient extends AutoLanguageClient {
  getGrammarScopes() {
    return ['source.nxd'];
  }

  getLanguageName() {
    return 'NXD';
  }

  getServerName() {
    return 'NXD Language Server';
  }

  getPackageName() {
    return 'pulsar-ide-nxd';
  }

  getConnectionType() {
    return 'stdio';
  }

  startServerProcess(projectPath) {
    return super.spawn(
      'nxdlang_lsp',
      [],
      { cwd: projectPath }
    );
  }
}

module.exports = new NXDLanguageClient();