/**
About
-----
Description: Service class Techsson batch classes and the techsson lwc component.

Create date: fEB 2023 Jyothirmai M

Details
-------


Update History
--------------


*/
public  with sharing class Techsson_UserAccount_SVC {
    Private Static String TECHSSON_ENDPOINT='callout:Techsson/customer360/data/_search';
    Static String userAccount_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
    Static Map<String, TechssonRequestAttribute__mdt> techssonAttributes =Techsson_Settings_SVC.getTechssonAttributes();
    Static Map<String, String> countryIdCountryCode=Techsson_Settings_SVC.getCountryIdCountryCode();
    Static Map<String, String> brandIdByPlatformId=Techsson_Settings_SVC.getBrandIdByPlatformId();
    @AuraEnabled(cacheable=true)
    public static string fetchUserAccount(String customerId) {  
    	UserAccount_Wrapper userAccount=getUserAccount(customerId.toLowerCase());
        if(userAccount != null){
            userAccount.isInSync=isContactInSync(customerId,userAccount.con);
        }
        
        return userAccount != null ? JSON.serialize(userAccount) : null;
    }
    @AuraEnabled
    public static void updateUserAccount(String JSON_Contact) {   
        Map<String, Object> contactMap = (Map<String, Object>) JSON.deserializeUntyped(JSON_Contact);
        String contactString = JSON.serialize(contactMap);
        try{
            sObject record = (sObject)JSON.deserialize(contactString, Sobject.class);
            System.debug('********record: '+record);
            Betsson_DML_SVC.updateRecord(record);
        }catch(Exception ex){
            System.debug(' Error while updating contact:::: '+ex.getMessage());
        }        
    }
    public static Boolean isContactInSync(String customerId,Contact externalContact) {  
        boolean inSync=true;
        Set<String> conFieldsToValidate=Techsson_Settings_SVC.getContactFieldsToValidate();
        if(!conFieldsToValidate.isEmpty()){
             String soqlQuery='Select '+String.join(conFieldsToValidate, ',')+' From Contact WHERE customerGuid__c = :customerId';
             List<Contact> conRecords = Database.query(soqlQuery);
             if((conRecords != null) && (!conRecords.isEmpty())){
                for(String field:conFieldsToValidate){
                   if(conRecords[0].get(field) != externalContact.get(field)){
                     inSync=false;
                     break;
                   } 
                }
             }
        }
        return inSync;
    }
    public static UserAccount_Wrapper getUserAccount(String customerId) {                 
        String requestBody=getRequestPayload(customerId);
        System.debug(':::::requestBody::::::::::::::'+requestBody);
        HttpResponse response= Betsson_HTTP_Request_SVC.executeCallout(TECHSSON_ENDPOINT,'POST',null,requestBody);
        Map<String,UserAccount_Wrapper> userAccountByGUID=new Map<String,UserAccount_Wrapper>();
        if (response.getStatusCode() >= 200 && response.getStatusCode() <= 204) {
            System.debug(':::::response::::::::::::::'+response.getBody());
            userAccountByGUID = getUserAccountWrapper(response.getBody());
        }else{
            UserAccount_Wrapper uaw=new UserAccount_Wrapper();
            userAccountByGUID.put(customerId.toUpperCase(),uaw);
        }
        userAccountByGUID.get(customerId.toUpperCase()).statusCode=response.getStatusCode();
         
        return userAccountByGUID.get(customerId.toUpperCase());       
    }
    public static Map<String,UserAccount_Wrapper> getUserAccountWrapper(String responseBody) {  
        List<Map<String, Object>> responseSourceObjects=getResponseSourceObjects(responseBody);
        Map<String,UserAccount_Wrapper> userAccountByGUID=new Map<String,UserAccount_Wrapper>();
        Set<String> techssonKeys=Techsson_Settings_SVC.getTechssonAttributeskeys();
        //Blob encryption_key = Blob.valueOf('F32E25B63F47CD27460AD634D99D70DB');
        //Blob exampleIv = Blob.valueOf('Example of IV123');
        if(responseSourceObjects != null && (!responseSourceObjects.isEmpty())){
            for(Map<String, Object> source:responseSourceObjects){  
                UserAccount_Wrapper uaw=new UserAccount_Wrapper();
                uaw.source=source;          
                contact con=getContactRecord(source);              
                uaw.con=con;
                List<Object> sourceObject=new List<Object>(); 
                Map<String,List<Object>> attributesByCategory=new Map<String,List<Object>>();
                for(String key:techssonKeys){
                    System.debug('***key***'+key);
                    System.debug('***techssonAttributes.get(key).Display_Name__c***'+techssonAttributes.get(key).Display_Name__c);
                
                    /*
                    if(techssonAttributes.get(key).DeveloperName=='encryptedlastname'){
                        //Blob encrypted = Crypto.encryptWithManagedIV('AES256', encryption_key, Blob.valueOf(source.get(key)));
                        //Blob data = EncodingUtil.base64Decode ('U1RzAmZMd2gscgSFxOanlA==');                      
                        try{ 
                            blob decoded=Blob.valueOf(String.valueOf(source.get(key)));
                            Blob dataToDecrypt = Crypto.decrypt('AES256', encryption_key,exampleIv, decoded); 
                    
                            decryptedData = dataToDecrypt.toString(); 
                            System.debug('########decryptedData########'+decryptedData);
                        } 
                
                        catch(Exception e){ 
                            System.debug('########Error While Decrypting########'+e.getMessage());
                        } 
                    }*/ 
                    if(techssonAttributes.get(key).Display_Name__c !=null){
                        Object attributeValue=source.get(key);
                        if(techssonAttributes.get(key).RelatedCurrencyAttribute__c != null){
                            string currencyAttribute=techssonAttributes.get(key).RelatedCurrencyAttribute__c;
                            if(source.containsKey(currencyAttribute)) attributeValue=attributeValue+' '+source.get(currencyAttribute);
                        }
                        Map<String,Object> soAttributes=new Map<String,Object>{'displayName'=>techssonAttributes.get(key).Display_Name__c,'value'=>attributeValue};
                        String category=techssonAttributes.get(key).Category__c;
                        if(category != null){
                            if(!attributesByCategory.containsKey(category)){
                                attributesByCategory.put(category,new List<Object>{soAttributes});
                            }else{
                                attributesByCategory.get(category).add(soAttributes);
                            }
                        }
                        sourceObject.add(soAttributes);
                    }
                }
                List<UserAccount_CategoryAttributes> categoryAttributes=new List<UserAccount_CategoryAttributes>();
                Boolean isLeft=false;
                for(String category:attributesByCategory.keySet()){
                    isLeft=(!isLeft);
                    UserAccount_CategoryAttributes uaca=new UserAccount_CategoryAttributes();
                    uaca.isLeft=isLeft;
                    uaca.category=category;
                    uaca.attributes=attributesByCategory.get(category);
                    uaca.iconName=Techsson_Settings_SVC.iconByCategory.containsKey(category)?Techsson_Settings_SVC.iconByCategory.get(category):'custom:custom101';
                    categoryAttributes.add(uaca);                  
                }
                uaw.categoryAttributes=categoryAttributes;
                uaw.sourceObject=sourceObject;
                userAccountByGUID.put(con.customerGuid__c,uaw);
            }         
        } 
        return userAccountByGUID;      
    }
    public static List<Map<String, Object>> getResponseSourceObjects(String responseBody) {  
        
        Map<String, Object> rawResponse = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        Map<String, Object> rawResponse_hits = (Map<String, Object>) rawResponse.get('hits');
        List<Object> rawResponse_hits_hits_Objects = (List<Object>) rawResponse_hits.get('hits');
        List<Map<String, Object>> responseSourceObjects = new List<Map<String, Object>>();
        if(rawResponse_hits_hits_Objects != null && (!rawResponse_hits_hits_Objects.isEmpty())){
            for(Object hits_hits_Object:rawResponse_hits_hits_Objects){
                Map<String, Object> rawResponse_hits_hits = (Map<String, Object>) hits_hits_Object;
                Map<String, Object> rawResponse_hits_hits_source = (Map<String, Object>) rawResponse_hits_hits.get('_source');
                responseSourceObjects.add(rawResponse_hits_hits_source);
            }         
        } 
        return responseSourceObjects;      
    }
    Public static Map<String,Contact> getUserAccountByCustomerId(String responseBody) { 
        Map<String,Contact> contactByGUID=new Map<String,Contact>(); 
        List<Map<String, Object>> responseSourceObjects=Techsson_UserAccount_SVC.getResponseSourceObjects(responseBody);
        if(responseSourceObjects != null && (!responseSourceObjects.isEmpty())){
            Map<String,String> brandNameByCustomerId=new Map<String,String>(); 
            Map<String,String> countryCodeByCustomerId=new Map<String,String>(); 
            for(Map<String, Object> source:responseSourceObjects){
                String customerId=String.valueOf(source.get('customerid')).toUpperCase();
                String brandName=String.valueOf(source.get('brandname')).toUpperCase();
                String countryCode=String.valueOf(source.get('country')).toUpperCase();
                brandNameByCustomerId.put(customerId,brandName);
                countryCodeByCustomerId.put(customerId,countryCode);
            } 
            Map<String,String> brandIdByName=new Map<String,String>(); 
            for(Brand__c b:[Select Id,Name,CompoundKey__c from Brand__c where CompoundKey__c IN:brandNameByCustomerId.values()]){
                brandIdByName.put(b.CompoundKey__c.toUpperCase(),b.Id);
            }
            Map<String,Country__c> countryByCode=new Map<String,Country__c>(); 
            Map<String,Country__c> rowCountryByName= new Map<String,Country__c>();
            for(Country__c c:[Select Id,Name,ROW__c,Country_Code__c from Country__c where Country_Code__c IN:countryCodeByCustomerId.values()]){
                countryByCode.put(c.Country_Code__c.toUpperCase(),c);
            }
            for(Map<String, Object> source:responseSourceObjects){
                contact con=Techsson_UserAccount_SVC.getContactRecord(source);            
                if(brandNameByCustomerId.containsKey(con.customerGuid__c)){
                    String brandName=brandNameByCustomerId.get(con.customerGuid__c);
                    if(brandIdByName.containsKey(brandName))con.Brand_Name__c=brandIdByName.get(brandName);
                }
                if(countryCodeByCustomerId.containsKey(con.customerGuid__c)){
                    String countryCode=countryCodeByCustomerId.get(con.customerGuid__c);
                    
                    if(countryByCode.containsKey(countryCode)){
                        Country__c c=countryByCode.get(countryCode);
                        con.Country__c=c.Id;
                    }
                }
                contactByGUID.put(con.customerGuid__c,con);
            }         
        } 
        return contactByGUID;      
    }
    Public static contact getContactRecord(Map<String, Object> response_hits_hits_source){
        contact c=new contact();
        c.RecordTypeId=userAccount_RecordTypeId;
        for(String key:response_hits_hits_source.keySet()){
            if(techssonAttributes.containsKey(key)&& techssonAttributes.get(key).ContactObjectMappingField__c != null){
                System.debug('***techssonAttributes.get(key).ContactObjectMappingField__c***'+techssonAttributes.get(key).ContactObjectMappingField__c);
                System.debug('***String.valueOf(response_hits_hits_source.get(key))***'+String.valueOf(response_hits_hits_source.get(key)));
                if(techssonAttributes.get(key).ContactObjectMappingFieldType__c != null && response_hits_hits_source.get(key) != null){
                    if(techssonAttributes.get(key).ContactObjectMappingFieldType__c.equalsIgnoreCase('Decimal')){
                        c.put(techssonAttributes.get(key).ContactObjectMappingField__c,Decimal.valueOf(String.valueOf(response_hits_hits_source.get(key))));
                    }else if(techssonAttributes.get(key).ContactObjectMappingFieldType__c.equalsIgnoreCase('Boolean')){
                        c.put(techssonAttributes.get(key).ContactObjectMappingField__c,Boolean.valueOf(String.valueOf(response_hits_hits_source.get(key))));
                    }else if(techssonAttributes.get(key).ContactObjectMappingFieldType__c.equalsIgnoreCase('String')){
                        c.put(techssonAttributes.get(key).ContactObjectMappingField__c,String.valueOf(response_hits_hits_source.get(key)));
                    }else if(techssonAttributes.get(key).ContactObjectMappingFieldType__c.equalsIgnoreCase('DateTime')){
                        //c.put(techssonAttributes.get(key).ContactObjectMappingField__c,String.valueOf(response_hits_hits_source.get(key)));
                    }                 
                }else{
                    c.put(techssonAttributes.get(key).ContactObjectMappingField__c,response_hits_hits_source.get(key)); 
                }
                
            }
            
        }
        //c.Country__c=countryIdCountryCode.get(String.valueOf(response_hits_hits_source.get('country')));
        //c.Brand_Name__c=brandIdByPlatformId.get(String.valueOf(response_hits_hits_source.get('brandId')));
        c.customerGuid__c=c.customerGuid__c.toUpperCase();
        return c;
    }
    Public static String getRequestPayload(String customerId){
        return getRequestPayload(new List<String>{customerId});
    }
    Public static String getRequestPayload(List<String> customerIds){
        Map<String,Object> requestParameters=new Map<String,Object>();
        requestParameters.put('size',customerIds.size());
        //requestParameters.put('query',new map<string,Object>{'match'=> new map<String,String>{'customerid'=>customerId}}); 
        requestParameters.put('query',new map<string,Object>{'terms'=> new map<String,List<String>>{'_id'=> customerIds}});       
        requestParameters.put('_source',techssonAttributes.keySet());
        return JSON.serialize(requestParameters);
    }
    
    class UserAccount_Wrapper {
        contact con;
        List<Object> sourceObject;
        List<UserAccount_CategoryAttributes> categoryAttributes;
        Map<String, Object> source;
        Boolean isInSync=true;
        Integer statusCode=null;
    }
    class UserAccount_CategoryAttributes {
        String category,iconName;
        List<Object> attributes;
        Boolean isLeft=false;
    }
}