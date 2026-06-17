trigger OnCreateTransactionalInputRecords on Transactional_Input__c (before insert, after insert) {
        for (Transactional_Input__c trin : Trigger.new){
        
            // if trin is Big Winner
            if(trin.Type__c =='Big Winners'){
                string subjectid, subjectSearch, ownerId, brandid = '';
                boolean notify = false; 
                
                if (Trigger.isBefore){
                    if (trin.Customer_GUID__c == null || trin.Customer_GUID__c == ''
                        || trin.Brand_Id__c == null || trin.Brand_Id__c == ''
                        || trin.CountryCode__c ==null || trin.CountryCode__c == ''){
                            trin.OwnerId = '00524000007TcfYAAS';
                            return;
                    }
                
                    List<Contact> con = [SELECT Id, OwnerId, Name, AccountId, Brand_Name__c 
                                         FROM Contact 
                                         WHERE customerGuid__c = :trin.Customer_GUID__c AND RecordType.Name='Users Accounts'];
             
                    Brand__c b = [SELECT Id 
                                  FROM Brand__c 
                                  WHERE Brand_ID_Platform__c = :trin.Brand_Id__c];
                
                    Country__c country = [SELECT Id 
                                          FROM Country__c 
                                          WHERE Country_Code__c = :trin.CountryCode__c];
               
                    // update Contact/Brand/Country lookups
                    trin.Contact__c = (con.size() > 0)? con[0].Id : null;
                    trin.Brand__c = b.Id != null? b.Id : null;
                    trin.Country__c = country.Id != null? country.Id : null;
                     
                    // contact found  + owner = CCRM or contact not found 
                    if (con.size() == 0 || con[0].Id == null || con[0].OwnerId == '00524000007TcfYAAS' ){
                        trin.OwnerId = FindKAMOwner.FindOwner(trin, b.Id, country.Id);
                    }
                    else{
                        //contact found - assign Big Winner record to the owner
                        trin.OwnerId = con[0].OwnerId;
                    }
                }
        
                if (Trigger.isAfter){
                    brandid = trin.Brand__c;
                    ownerId = trin.OwnerId;  
 
 
                    String custName = trin.Contact__c == null ? 
                                        'Non-VIP Customer (' + trin.Customer_GUID__c +')': 
                                        [SELECT Name 
                                         FROM Contact 
                                         WHERE Id = :trin.Contact__c].Name;
                                         
                    subjectSearch = 'Big Winner: '+custName+ ' has just had a big win of Euro' + trin.Euro_Win_Amount__c +'!';
                        
                    // Check if similar task has been created already
                    List<Task> tasks = [SELECT Id 
                                        FROM Task 
                                        WHERE Category__c= 'Big Winner' AND CreatedDate=TODAY AND Subject = :subjectSearch];
                    
                    if (tasks.size() == 0){ 
                        //Task
                        Task t = new Task();
                        t.Category__c='Big Winner';
                        t.RecordTypeId = [SELECT Id 
                                          FROM RecordType 
                                          WHERE Name='VIP Standard Tasks' LIMIT 1].Id;
                        t.Subject = subjectSearch;
                        t.Description = 'This is an automated task.';
                        t.WhoId = trin.Contact__c == null ? null : trin.Contact__c; 
                        t.Priority = 'High';    
                        t.Status='Open';
                        t.OwnerId = ownerId;
                        t.Brand__c = brandid;
                        t.WhatId = trin.Id;
                        t.ActivityDate = Date.today().addDays(1);
                        insert t;
                           
                        //Chatter
                        if (!Test.isRunningTest()){
                            ConnectApi.FeedItemInput feedItemInput = new ConnectApi.FeedItemInput();
                            ConnectApi.MentionSegmentInput mention = new ConnectApi.MentionSegmentInput();
                            ConnectApi.MessageBodyInput messagebody = new ConnectApi.MessageBodyInput();
                            ConnectApi.TextSegmentInput textseg = new ConnectApi.TextSegmentInput();
                            messagebody.messageSegments = new List<ConnectApi.MessageSegmentInput>();
                            mention.Id= ownerId;
                            messagebody.messageSegments.add(mention);
                            
                            textseg.text = '\n' + subjectSearch;
                            messagebody.messageSegments.add(textseg);
                            
                            feedItemInput.body = messagebody;
                            feedItemInput.feedElementType = ConnectApi.FeedElementType.FeedItem;
                            feedItemInput.subjectId = trin.Contact__c == null ? trin.OwnerId : trin.Contact__c; 
                            
                            ConnectApi.FeedElement feedElement = ConnectApi.ChatterFeeds.postFeedElement(Network.getNetworkId(), feedItemInput); 
                        }
                }
            }
        }
    }
}