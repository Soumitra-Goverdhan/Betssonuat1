public class UndoKAMReplacementAssignments {
    
    @InvocableMethod
    public static void ReplaceKAM(List<ID> kamprofIds){
        List<Contact> updateContacts = new List<Contact>();
        List<Task> updateTasks = new List<Task>();
    
        try{
            List<KAM_Profile__c> kplist = [SELECT Id, KAM__c, Parent_KAM_Profile__c, Manage_VIP_Customers__c,Manage_VIP_Key_Account_Customers__c,Manage_VIP_Diamonds_Customers__c FROM KAM_Profile__c WHERE Id in :kamprofIds];
            KAM_Profile__c kp = kplist[0];

            List<Contact> contacts = [SELECT Id, Owner_Unvailable__c, Brand_Name__c, KAM_Profile__c, OwnerId, Value_Segment__c, Country__c FROM Contact WHERE KAM_Profile__c = :kp.Parent_KAM_Profile__c AND Is_Managed__c = true AND OwnerId = :kp.KAM__c];
            
            if (contacts.size() <= 0){
                return;
            }
            
            List<KAM_Profile__c> parentKP = [SELECT Id, KAM__c FROM KAM_Profile__c WHERE Id = :kp.Parent_KAM_Profile__c];
            
            if (parentKP.size() !=1){
                return;
            }
            
                    
            List<Task> tasks = [SELECT Id, WhoId, OwnerId FROM Task WHERE OwnerId = :kp.KAM__c AND Status = 'Open' AND RecordType.Name= 'VIP Standard Tasks'];
            
            List<KAM_Profile_Brand__c> kpb = [SELECT Brand__c FROM KAM_Profile_Brand__c WHERE KAM_Profile__c = :kp.Id];
            List<KAM_Profile_Country__c> kpc = [SELECT Country__c FROM KAM_Profile_Country__c WHERE KAM_Profile__c = :kp.Id];
            
            if (kpb.size() <= 0 || kpc.size() <= 0){
                return;
            } 

            for (Contact currentcontact : contacts){
                boolean perex = false;
                //brand?
                 for(KAM_Profile_Brand__c brandkp : kpb){
                        if (brandkp.Brand__c == currentcontact.Brand_Name__c){
                            //country?
                            for(KAM_Profile_Country__c countrykp : kpc){
                                if (countrykp.Country__c == currentcontact.Country__c){
                                     // Segment?
                                    if((kp.Manage_VIP_Customers__c && currentcontact.Value_Segment__c == 'VIP')
                                        || (kp.Manage_VIP_Key_Account_Customers__c && currentcontact.Value_Segment__c == 'VIP_KeyAccount')
                                        || (kp.Manage_VIP_Diamonds_Customers__c && currentcontact.Value_Segment__c == 'VIP_Diamond')){    
    
                                        
                                            if (tasks.size() > 0){
                                                for(Task t : tasks){
                                                    if (t.WhoId == currentcontact.Id){
                                                        t.OwnerId = parentKP[0].KAM__c;
                                                        updateTasks.add(t);
                                                    }
                                                }
                                            }
                                            
                                            currentcontact.Owner_Unvailable__c = false;
                                            currentcontact.OwnerId = parentKP[0].KAM__c;
                                            updateContacts.add(currentcontact);
                                       
                                    }
                                    break;
                                }
                                    
                            }                       
                            break;
                        }
                 }
            }
            
            
            if (updateTasks !=null)
                update updateTasks;
            if (updateContacts !=null)
                update updateContacts;
            
        }catch(Exception e){
            
        }
        
    }   
}