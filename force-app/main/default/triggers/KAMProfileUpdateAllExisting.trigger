trigger KAMProfileUpdateAllExisting on KAM_Profile__c (before update) {
    
    for (KAM_Profile__c kp : Trigger.new){  
            
            if (kp.Update_All_Existing_Records__c == true){

                try{
                    boolean addfound = false;
                    boolean removecontact = true;
                    List<Contact> contactBrandMatch = new List<Contact>();
                    
                    // Bulk Update Records
                    List<Contact> updateContacts = new List<Contact>();
                    List<Task> createIntroTask = new List<Task>();
                    
                    // if no segments found - end
                    if (kp.Manage_VIP_Customers__c == false && kp.Manage_VIP_Key_Account_Customers__c == false && kp.Manage_VIP_Diamonds_Customers__c == false){
                        kp.Update_All_Existing_Records__c =false;   
                        return;                     
                    }
                    
                    // if no brands found - end                    
                    List<KAM_Profile_Brand__c> kpb  = [SELECT Brand__c FROM KAM_Profile_Brand__c WHERE KAM_Profile__c = : kp.Id];
                    if (kpb.size() == 0){
                        kp.Update_All_Existing_Records__c =false;   
                        return;                     
                    }
                    
                    List<KAM_Profile_Country__c> kpc = [SELECT Country__c FROM KAM_Profile_Country__c WHERE KAM_Profile__c = :kp.Id];
                    // if no countries found - end
                    if (kpc.size() == 0){
                        kp.Update_All_Existing_Records__c =false;   
                        return;
                    }
                    
                    // get KAM Profile PER for current KP ID
                    List<KAM_Profile_Profile_Exclusion_Rules__c> kpper = [SELECT Brand_Name__c, Country_Name__c, Exclude_VIP__c, Exclude_VIP_DM__c, Exclude_VIP_KA__c FROM KAM_Profile_Profile_Exclusion_Rules__c WHERE Active__c = true AND KAM_Profile__c = :kp.Id];
                    
                    // get ID of CRM KAM Profile
                    String CRMID = [SELECT Id FROM KAM_Profile__c WHERE KAM__r.Name = 'Central CRM API' LIMIT 1].Id;
                    System.debug(CRMID);
                    
                    //get contacts whose KAM Profile ID == Current KAM Profile ID        (removed- Is_Managed__c = true AND from condition)           
                    List<Contact> contactKPID = [SELECT OwnerId, KAM_Profile__c, Brand_Name__c, Value_Segment__c, customerGuid__c, Country__c, Owner_Assignment_Date__c, Id FROM Contact WHERE (KAM_Profile__c = :kp.Id OR OwnerId = :kp.KAM__c)];
                    System.debug(contactKPID.size());
                    
                    //get contacts whose Brand == Brand part of Current KAM Profile AND KAM Profile ID != KAM Profile ID (removed isManaged= true from condition)
                    for(KAM_Profile_Brand__c brandkp : kpb){
                        List<Contact> c = [SELECT OwnerId, Brand_Name__c, KAM_Profile__c, Value_Segment__c, customerGuid__c, Country__c, Owner_Assignment_Date__c, FirstName, LastName, AccountId, Id FROM Contact WHERE Brand_Name__c = :brandkp.Brand__c AND KAM_Profile__c != :kp.Id AND Is_VIP__c = true];                
                        for (Contact con : c){
                            contactBrandMatch.add(con);
                            
                        }   
                    }
                    System.debug(contactBrandMatch.size());
                    
                    // if no contacts found - end
                    if (contactBrandMatch == null && contactKPID == null){
                        kp.Update_All_Existing_Records__c =false;   
                        return;
                    }
                    List<Excluded_Contacts__c> excludedContacts = [SELECT Name FROM Excluded_Contacts__c WHERE Active__c = true AND Excluded_From__c = :kp.Id];
                    List<Excluded_Contacts__c> additionalContacts = [SELECT Name FROM Excluded_Contacts__c WHERE Active__c = true AND Included_to__c = :kp.Id];                   
                    // Contacts where KPID = KPID
                    if (contactKPID != null){ 
                        for(Contact con : contactKPID){
                            addfound = false;
                            removecontact = false;
                           
                                                        
                            if (additionalContacts.size() > 0){
                                Integer index = -1;
                                Integer counter =0;
                                for (Excluded_Contacts__c add : additionalContacts){
                                    if (add.Name == con.customerGuid__c){
                                        index = counter;
                                        addfound = true;
                                        counter ++;

                                    }                               
                                }
                                
                                if (index != -1)
                                  additionalContacts.remove(index); // remove from future loop
                                 System.debug(additionalContacts.size());
                            }
                            
                                                        
                            if (!addfound){     
                                // Brand?
                                for(KAM_Profile_Brand__c brandkp : kpb){
                                    if (brandkp.Brand__c == con.Brand_Name__c){
                                        // Country?
                                        for (KAM_Profile_Country__c countrykp : kpc){
                                            System.debug(countrykp);
                                            if(countrykp.Country__c == con.Country__c){
                                                
                                                // Segment?
                                                if((kp.Manage_VIP_Customers__c && con.Value_Segment__c == 'VIP')
                                                    || (kp.Manage_VIP_Key_Account_Customers__c && con.Value_Segment__c == 'VIP_Diamond')
                                                    || (kp.Manage_VIP_Diamonds_Customers__c && con.Value_Segment__c == 'VIP_KeyAccount')){
                                                        
                                                        // exclusion rule applies?
                                                      if (excludedContacts.size() > 0){
                                                        Integer index = -1;
                                                        Integer counter =0;
                                                        
                                                        // Excluded Contact?
                                                        for(Excluded_Contacts__c ex :excludedContacts ){
                                                           
                                                            if (ex.Name == con.customerGuid__c){
                                                                index = counter;
                                                                removecontact = true;
                                                                                                                              
                                                                counter ++;
                                                                break;
                                                            }
                                                            else{
                                                                removecontact = false;
                                                            }
                                                        }
                                                        if (index != -1)
                                                            excludedContacts.remove(index);

                                                     }
                                                     
                                                     //PER?
                                                     if(kpper.size() >0){
                                                        for(KAM_Profile_Profile_Exclusion_Rules__c per : kpper){
                                                            System.debug(per.Brand_Name__c);
                                                            if (per.Brand_Name__c == con.Brand_Name__c){
                                                                if (per.Country_Name__c == con.Country__c){
                                                                    if((per.Exclude_VIP__c && con.Value_Segment__c == 'VIP')
                                                                        ||(per.Exclude_VIP_KA__c && con.Value_Segment__c =='VIP_KeyAccount')
                                                                        || (per.Exclude_VIP_DM__c && con.Value_Segment__c == 'VIP_Diamond')){
                                                                            removecontact = true;
                                                                            
                                                                            break;
                                                                        }
                                                                        else{
                                                                            removecontact = false;
                                                                        }                                                                        
                                                                }
                                                                else{
                                                                    removecontact = false;
                                                                }
                                                            }
                                                            else{
                                                                removecontact = false;
                                                            }
                                                        }                                                           
                                                     } 
                                                }
                                                else{
                                                    removecontact = true;
                                                    
                                                }
                                            break;
                                            }
                                            
                                        }
                                        break;
                                    }
                                }
                                
                                // update contact + add to collection
                                if (removecontact){
                                    System.debug('contact removed;' + con.customerGuid__c);
                                    con.OwnerId = '00524000007TcfYAAS'; //Central CRM Id
                                    con.KAM_Profile__c = CRMID;
                                    con.Owner_Assignment_Date__c = Date.today();
                                    con.Is_Managed__c = false;
                                    
                                    updateContacts.add(con);
                                }
                                else if(!removecontact && (con.OwnerId != kp.KAM__c || con.KAM_Profile__c != kp.Id )){
                            		con.OwnerId = kp.KAM__c;
                                    con.KAM_Profile__c = kp.Id;	
                                }         
                            }
                        }
                    }
                    
                    if(contactBrandMatch != null){
                        for (Contact con : contactBrandMatch){   
                            System.debug(con.Brand_Name__c);
                            System.debug(con.Country__c);
                            System.debug(con.Value_Segment__c);
                            boolean excluded = false;  
                            boolean perex = false;                      
                             // Country?
                            for (KAM_Profile_Country__c countrykp : kpc){
                                System.debug(countrykp);
                                System.debug(con.Country__c);
                                if(countrykp.Country__c == con.Country__c){
                                    
                                    // Segment?
                                    if((kp.Manage_VIP_Customers__c && con.Value_Segment__c == 'VIP')
                                        || (kp.Manage_VIP_Key_Account_Customers__c && con.Value_Segment__c == 'VIP_Diamond')
                                        || (kp.Manage_VIP_Diamonds_Customers__c && con.Value_Segment__c == 'VIP_KeyAccount')){
                                            
                                        if (excludedContacts.size() > 0){
                                            Integer counter =0;
                                            Integer index = -1;
                                            
                                            // Excluded Contact?
                                            for(Excluded_Contacts__c ex :excludedContacts ){
                                                if (ex.Name == con.customerGuid__c){
                                                    index = counter;
                                                    excluded = true;
                                                    counter ++;
                                                    
                                                    break;
                                                }                                                 
                                            }
                                            
                                            if (index != -1)
                                                excludedContacts.remove(index);
                                            
                                         }
                                         
                                         //PER?
                                         if(kpper.size() >0){
                                            for(KAM_Profile_Profile_Exclusion_Rules__c per : kpper){
                                                if (per.Brand_Name__c == con.Brand_Name__c){
                                                    if (per.Country_Name__c == con.Country__c){
                                                        if((per.Exclude_VIP__c && con.Value_Segment__c == 'VIP')
                                                            ||(per.Exclude_VIP_KA__c && con.Value_Segment__c =='VIP_KeyAccount')
                                                            || (per.Exclude_VIP_DM__c && con.Value_Segment__c == 'VIP_Diamond')){
                                                                perex = true;
                                                                break;
                                                            }
                                                    }
                                                }
                                            }                                                           
                                         } 
                                         
                                         
                                         if (!excluded && !perex){
                                            
                                            if (con.OwnerId != kp.KAM__c){
                                                Task t = new Task();
                                                t.ActivityDate = Date.today().addDays(3);
                                                t.Brand__c = con.Brand_Name__c;
                                                t.Category__c = 'Introduction';
                                                t.Description = 'A new account has been assigned to your portfolio.';
                                                t.OwnerId = kp.KAM__c;
                                                t.RecordTypeId = '01224000000gSMiAAM' ;
                                                t.Status = 'Open';
                                                t.Subject = con.FirstName + ' ' + con.LastName + ' has been assigned to you.';
                                                t.WhatId = con.AccountId;
                                                t.WhoId =  con.Id;
                                               
                                                createIntroTask.add(t);
                                            }
                                            
                                            con.OwnerId = kp.KAM__c;
                                            con.KAM_Profile__c = kp.Id;
                                            con.Owner_Assignment_Date__c = Date.today();
                                            con.Is_Managed__c = true;
                                            System.debug(updateContacts.size());
                                            updateContacts.add(con);
                                         } 
                                         else{
                                            if (con.OwnerId == '00524000007TcfYAAS' && (con.KAM_Profile__c == null)){
                                                con.KAM_Profile__c = CRMID;
                                                con.Is_Managed__c = false;
                                                con.Owner_Assignment_Date__c = Date.today();
                                                System.debug(updateContacts.size());
                                                
                                                updateContacts.add(con);
                                            }
                                         }
                                    }
                                break;
                                }
                            }
                        }
                    }
                    
                    //check if any additional contacts remain, if yes, find contact and update     
                    if (additionalContacts != null){
                        for (Excluded_Contacts__c add : additionalContacts){
                            Contact additionalContact = [SELECT OwnerId, Brand_Name__c, KAM_Profile__c, Value_Segment__c, customerGuid__c, Country__c, Owner_Assignment_Date__c, FirstName, LastName, AccountId, Id FROM Contact WHERE customerGuid__c = :add.Name LIMIT 1];
                            
                            if (additionalContact.OwnerId != kp.KAM__c){
                                Task t = new Task();
                                t.ActivityDate = Date.today().addDays(3);
                                t.Brand__c = additionalContact.Brand_Name__c;
                                t.Category__c = 'Introduction';
                                t.Description = 'A new account has been assigned to your portfolio.';
                                t.OwnerId = kp.KAM__c;
                                t.RecordTypeId = '01224000000gSMiAAM' ;
                                t.Status = 'Open';
                                t.Subject = additionalContact.FirstName + ' ' + additionalContact.LastName + ' has been assigned to you.';
                                t.WhatId = additionalContact.AccountId;
                                t.WhoId =  additionalContact.Id;
                               
                                createIntroTask.add(t);
                            }
                                    
                            additionalContact.OwnerId = kp.KAM__c;
                            additionalContact.KAM_Profile__c = kp.Id;
                            additionalContact.Owner_Assignment_Date__c = Date.today();
                            additionalContact.Is_Managed__c = true;
                            updateContacts.add(additionalContact);
                        }
                    }

                
                    // update contacts
                    if (updateContacts != null){
                        System.debug(updateContacts.size());
                        update updateContacts;
                    }
                    
                    // create Intro Tasks
                    if (createIntroTask != null){
                        insert createIntroTask;
                    }
                    
                    //update KAM Profile
                    kp.Update_All_Existing_Records__c = false;
                }
                catch(Exception ex){
                
                    kp.Update_All_Existing_Records__c =false;   
                }
            }
    
        
    } 
}