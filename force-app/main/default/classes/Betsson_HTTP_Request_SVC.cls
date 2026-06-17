/**
About
-----
Description: Service class to handle the HTTP callouts 

Create date: fEB 2023 Jyothirmai M

Details
-------
executeCallout() - method to execute the callout.

Update History
--------------


*/
public with sharing class Betsson_HTTP_Request_SVC {
    public static HttpResponse executeCallout(String endpoint,String method,Map<String,String> headers) {
        return executeCallout( endpoint, method, headers,null);
    }
    public static HttpResponse executeCallout(String endpoint,String method,Map<String,String> headers,String body) {
        // Instantiate a new Http object
        Http h = new Http();

        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod(method);
        req.setTimeout(120000);
        if(body !=null)req.setBody(body);
        
        // Send the request, and return a response
        HttpResponse response = h.send(req);
        return response;
    }
}