trigger KAMProfileBrandUpdates on KAM_Profile_Brand__c (before delete, before insert){
    
    if (Trigger.isDelete){
        for (KAM_Profile_Brand__c kpbrand : Trigger.old){
            try{
                                                                 
                Brand__c brand = [SELECT Name FROM Brand__c WHERE Id = :kpbrand.Brand__c LIMIT 1];
                
                KAM_Profile__c kp = [SELECT Brand__c FROM KAM_Profile__c WHERE Id = :kpbrand.KAM_Profile__c];   
                                
                if (kp.Brand__c != null && kp.Brand__c != ''){
                    if (kp.Brand__c.contains(', ' + brand.Name)){
                        kp.Brand__c = kp.Brand__c.replace((', '+brand.Name), '');
                        
                    }   
                    else if (kp.Brand__c.contains(brand.Name + ', ')){
                        kp.Brand__c = kp.Brand__c.replace((brand.Name + ', '), '');
                        
                    }               
                    else if (kp.Brand__c.contains(brand.Name)){
                        kp.Brand__c = kp.Brand__c.remove(brand.Name);
        
                    }
                    update kp;    
                }      
            }catch(Exception e){
            }
            
            try{
                List<Brand_Market_Assignment__c> BMADelete = [SELECT ID FROM Brand_Market_Assignment__c WHERE Brand__c =: kpbrand.Brand__c AND KAM_Profile__c =: kpbrand.KAM_Profile__c];            
                delete BMADelete;
            }catch(Exception e){
                System.debug(e.getMessage());
            }
        
        }
    }
    else if (Trigger.isInsert) {
        for (KAM_Profile_Brand__c kpbrand : Trigger.new){
            if (Trigger.isBefore){
                try{    
                    //Duplication Rule
                    String kpb = [SELECT Name FROM KAM_Profile_Brand__c WHERE KAM_Profile__c = :kpbrand.KAM_Profile__c AND Brand__c = :kpbrand.Brand__c].Name;
                    
                    if (kpb !=null){
                        kpbrand.addError('This Brand has already been assigned to this KAM Profile. Record: '+ kpb);
                        return;
                    }   
                }catch(Exception e){  
                    
                }
            }
        }
    }     
}