Uri sellerMapUri(String location) =>
    Uri.https('www.google.com', '/maps', {'q': location, 'output': 'embed'});
