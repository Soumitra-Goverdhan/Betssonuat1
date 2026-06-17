public class TransactionalInputAssignment {
    
    @InvocableMethod
    public static void TransactionalInputAssignment(List<ID> transactionalinputid ){
        try{
            Transactional_Input__c trin = new Transactional_Input__c();
            List<KAM_Profile__c> kamprofile;
            List<KAM_Profile_Profile_Exclusion_Rules__c> pex;
            List<KAM_Profile_Brand__c> kpblist;
            List<KAM_Profile_Country__c> kpclist;
            List<Contact> con;

            //SOQL 1
            List<Transactional_Input__c> transactionalinput = [SELECT Id, Type__c, Brand__c, Brand_Id__c, CountryCode__c, Country__c, OwnerId, Contact__c, Customer_GUID__c,Value_Segment__c FROM Transactional_Input__c WHERE Id = :transactionalinputid];
            trin = transactionalinput.size() != 0 ? transactionalinput[0] : null;
            
            if (trin.Customer_GUID__c != null || trin.Customer_GUID__c != ''){
                //SOQL 2
	            con = [SELECT Id, OwnerId, Name, AccountId, Brand_Name__c, Owner.Receive_Big_Winners_Notification__c 
	            		FROM Contact 
	            		WHERE customerGuid__c = :trin.Customer_GUID__c AND RecordType.Name='Users Accounts'];
            }   
            
            //SOQL3
            Brand__c b = [SELECT Id FROM Brand__c WHERE Brand_ID_Platform__c = :trin.Brand_Id__c];
            //SOQL4
            Country__c country = [SELECT Id FROM Country__c WHERE Country_Code__c = :trin.CountryCode__c];
            
            trin.Contact__c = (con.size() > 0)? con[0].Id : null;
            trin.Brand__c = b.Id != null? b.Id : null;
            trin.Country__c = country.Id != null? country.Id : null;

            // contact found  + owner = CCRM or contact not found 
            if (con.size() == 0 || con[0].Id == null || con[0].OwnerId == '00524000007TcfYAAS' ){
                String owner = FindOwner(trin, b.Id, country.Id);   
                trin.OwnerId = owner;
                update trin;
                
                String custName = con.size()==0? 'Non-VIP Customer (' + trin.Customer_GUID__c +')': con[0].Name; 
                String subjectSearch = 'Big Winner: '+custName+ ' has just had a big win!';
                List<Task> tasks = [SELECT Id FROM Task WHERE Category__c= 'Big Winner' AND CreatedDate=TODAY AND Subject = :subjectSearch];
                List<User> u =[SELECT Receive_Big_Winners_Notification__c FROM User WHERE id = :owner];
                User users = u[0];
                
                if (tasks.size() == 0 && users.Receive_Big_Winners_Notification__c){
                    Task t = new Task();
                    t.Category__c='Big Winner';
                    t.RecordTypeId = [SELECT Id FROM RecordType WHERE Name='VIP Standard Tasks' LIMIT 1].Id;
                    t.Subject = 'Big Winner: '+ custName + ' has just had a big win!';
                    t.Description = 'This is an automated task.';
                    t.WhoId = con.size()==0? null : con[0].Id; 
                    t.Priority = 'High';
                    t.Status='Open';
                    t.OwnerId = owner;
                    t.Brand__c = b.Id != null? b.Id : null;
                    t.WhatId = trin.Id;
                    t.ActivityDate = Date.today().addDays(1);
                    insert t;
                                    
                    //Chatter Post
                    ConnectApi.FeedItemInput feedItemInput = new ConnectApi.FeedItemInput();
                    ConnectApi.MentionSegmentInput mention = new ConnectApi.MentionSegmentInput();
                    ConnectApi.MessageBodyInput messagebody = new ConnectApi.MessageBodyInput();
                    ConnectApi.TextSegmentInput textseg = new ConnectApi.TextSegmentInput();
                    
                    messagebody.messageSegments = new List<ConnectApi.MessageSegmentInput>();
                   
                    mention.Id= owner;
                    messagebody.messageSegments.add(mention);
                    
                    textseg.text = '\n' + subjectSearch;
                    messagebody.messageSegments.add(textseg);
                    
					feedItemInput.body = messagebody;
                    feedItemInput.feedElementType = ConnectApi.FeedElementType.FeedItem;
                    feedItemInput.subjectId = con.size()==0? owner : con[0].Id; 
                    
					ConnectApi.FeedElement feedElement = ConnectApi.ChatterFeeds.postFeedElement(Network.getNetworkId(), feedItemInput);                                      
                }           
            }
            else{
                //contact found - assign Big Winner record to the owner
                trin.OwnerId = con[0].OwnerId;
                update trin;
                
                List<Task> tasks = [SELECT Id FROM Task WHERE Category__c= 'Big Winner' AND CreatedDate=TODAY];
                String subjectSearch = 'Big Winner: '+con[0].Name+ ' has just had a big win!';
                
                if (tasks.size() == 0 && con[0].Owner.Receive_Big_Winners_Notification__c){
                    Task t = new Task();
                    t.Category__c='Big Winner';
                    t.RecordTypeId = [SELECT Id FROM RecordType WHERE Name='VIP Standard Tasks' LIMIT 1].Id;
                    t.Subject = subjectSearch;
                    t.Description = 'This is an automated task.';
                    t.WhoId = con[0].Id; 
                    t.Priority = 'High';    
                    t.Status='Open';
                    t.OwnerId = con[0].OwnerId;
                    t.Brand__c = con[0].Brand_Name__c;
                    t.WhatId = trin.Id;
                    t.ActivityDate = Date.today().addDays(1);
                    insert t;
                    
                    //Chatter Post
                    ConnectApi.FeedItemInput feedItemInput = new ConnectApi.FeedItemInput();
                    ConnectApi.MentionSegmentInput mention = new ConnectApi.MentionSegmentInput();
                    ConnectApi.MessageBodyInput messagebody = new ConnectApi.MessageBodyInput();
                    ConnectApi.TextSegmentInput textseg = new ConnectApi.TextSegmentInput();
                    
                    messagebody.messageSegments = new List<ConnectApi.MessageSegmentInput>();
                    
                    mention.Id= con[0].OwnerId;
                    messagebody.messageSegments.add(mention);
                    
                    textseg.text =  '\n #BigWinner ' + subjectSearch;
                    messagebody.messageSegments.add(textseg);
                    
                    feedItemInput.body = messagebody;
                    feedItemInput.feedElementType = ConnectApi.FeedElementType.FeedItem;
                    feedItemInput.subjectId = con[0].Id; 
					
					ConnectApi.FeedElement feedElement = ConnectApi.ChatterFeeds.postFeedElement(Network.getNetworkId(), feedItemInput);                                      

               
                 }
            }
            
        }
        catch(Exception ex){}
    }

    // Find the Owner if no Contact exists
    public static String FindOwner(Transactional_Input__c trin, String BrandId , String CountryId){
        List<String> kpId = new List<String>();
        List<KAM_Profile_Brand__c> kpblist;
        List<KAM_Profile_Country__c> kpclist;       
        List<KAM_Profile__c> kpfoundlist = new List<KAM_Profile__c>();
        List<KAM_Profile__c> kplist;
        List<KAM_Profile_Profile_Exclusion_Rules__c> perlist;
        boolean exclusionfound = false;
        
        //find possible KAM Profile IDs by matching KPBrand with KPCountry
        //SOQL5
        kpblist = [SELECT Id, KAM_Profile__c FROM KAM_Profile_Brand__c WHERE Brand__c = :BrandId];
        //SOQL6
        kpclist = [SELECT Id, KAM_Profile__c FROM KAM_Profile_Country__c WHERE Country__c = :CountryId];
        
        for(KAM_Profile_Brand__c kpb : kpblist){
            for (KAM_Profile_Country__c kpc : kpclist){
                if (kpb.KAM_Profile__c == kpc.KAM_Profile__c){
                    kpId.add(kpb.KAM_Profile__c);
                }   
            }
        }

        //Get KAM Profile records for related IDs
        //SOQL7
        kplist = [SELECT Id, Manage_VIP_Customers__c, Manage_VIP_Diamonds_Customers__c, Manage_VIP_Key_Account_Customers__c, KAM__c, Active__c FROM KAM_Profile__c WHERE Id in :kpId AND RecordType.Name='KAM Profile'];
        //SOQL8
        perlist = [SELECT Id, KAM_Profile__c, Exclude_VIP__c, Exclude_VIP_DM__c, Exclude_VIP_KA__c FROM KAM_Profile_Profile_Exclusion_Rules__c WHERE Active__c = true AND Brand_Name__c = :BrandId AND Country_Name__c = :CountryId AND KAM_Profile__c in :kpId];
            
        //for each KAM Profile - check value segment
        for(KAM_Profile__c kp : kplist){
            exclusionfound = false;
            //if value segment matches
            if ((kp.Manage_VIP_Customers__c && trin.Value_Segment__c == 'VIP')
                  || (kp.Manage_VIP_Key_Account_Customers__c && trin.Value_Segment__c == 'VIP_KeyAccount')
                  || (kp.Manage_VIP_Diamonds_Customers__c && trin.Value_Segment__c == 'VIP_Diamond')){
                                            
                if(perlist.size() >0){                                              
                    //check if profile exclusion rule exists for segment/profile
                    for(KAM_Profile_Profile_Exclusion_Rules__c kppexr : perlist){
                        if (kppexr.KAM_Profile__c == kp.Id && ((kppexr.Exclude_VIP__c && trin.Value_Segment__c == 'VIP') || (kppexr.Exclude_VIP_KA__c && trin.Value_Segment__c == 'VIP_KeyAccount')|| (kppexr.Exclude_VIP_DM__c && trin.Value_Segment__c == 'VIP_Diamond'))){
                                exclusionfound=true;
                                break;
                        }                           
                    }
                }
                
                if (!exclusionfound){ kpfoundlist.add(kp);}
             }
             else{kpfoundlist.add(kp);}
        }
        
        //If no KAM Profiles found with value segment match
        if (kpfoundlist.size() == 0){
            for(KAM_Profile__c kpkp : kplist){
                kpfoundlist.add(kpkp);
            }
        }
        
        // No KAM profile found - return CCRM Id
        if(kpfoundlist.size() == 0){return '00524000007TcfYAAS';}
        else if (kpfoundlist.size() == 1){return kpfoundlist[0].KAM__c;}
        else if (kpfoundlist.size() >1){
            //Trigger Round Robin Assignment
            Integer contactcount = 10000;
            String kapId = '';
            
            //Count Contact records for each KAM Profile in RR list
            //SOQL9
            AggregateResult[] kpcount = [SELECT Count(Id)amt, KAM_Profile__c FROM Contact WHERE KAM_Profile__c in :kpfoundlist GROUP BY KAM_Profile__c];
            
            for(AggregateResult ar : kpcount){
                if (Integer.valueOf(ar.get('amt')) < contactcount){
                    contactcount = Integer.valueOf(ar.get('amt'));
                    kapId = String.valueOf(ar.get('KAM_Profile__c'));
                }
            }
            
            //For KAM Profile with smallest Contact count 
            for (KAM_Profile__c kamprof : kpfoundlist){
                if (kamprof.Id == kapId){return kamprof.KAM__c;      }
            }
        }
        
        return '00524000007TcfYAAS';

    }

}