trigger KAMProfileCountryUpdates on KAM_Profile_Country__c (before delete, before insert) {
    
    if (Trigger.isDelete){
    	for (KAM_Profile_Country__c kpcountry : Trigger.old){	
    		if (kpcountry.ROW_Country__c == false){
            	try{                                
	                Country__c country = [SELECT Name FROM Country__c WHERE Id = :kpcountry.Country__c LIMIT 1];
	                
	                KAM_Profile__c kp = [SELECT Country__c FROM KAM_Profile__c WHERE Id = :kpcountry.KAM_Profile__c];  	
	                
	                System.debug(kp.Country__c);
	                
	    			if (kp.Country__c != null && kp.Country__c != ''){
		    			if (kp.Country__c.contains(', ' + country.Name)){
		    				kp.Country__c = kp.Country__c.replace((', '+country.Name), '');
		    				
		    			}   
		    			else if (kp.Country__c.contains(country.Name + ', ')){
		    				kp.Country__c = kp.Country__c.replace((country.Name + ', '), '');
		    				
		    			}   			
		    			else if (kp.Country__c.contains(country.Name)){
		    				kp.Country__c = kp.Country__c.remove(country.Name);
		    			}
		    			update kp;    
		    		}        
	            }catch(Exception e){
	            }
	            
	            
	            try{
	            	String KAMId = [SELECT KAM__c FROM KAM_Profile__c WHERE Id = :kpcountry.KAM_Profile__c LIMIT 1].KAM__c;
	            	
	            	if (KAMId != ''){
		            	String ChatterGroupName = [SELECT Chatter_Group__c FROM Country__c WHERE Id = :kpcountry.Country__c LIMIT 1].Chatter_Group__c ;
		            		            	
		            	if (ChatterGroupName != ''){
		            		String ChatterId = [SELECT Id FROM CollaborationGroup WHERE Name = :ChatterGroupName].Id;
		            		
		            		if (ChatterId != ''){
		            			CollaborationGroupMember chatterMember = [SELECT Id FROM CollaborationGroupMember WHERE CollaborationGroupId = :ChatterId AND MemberId = :KAMId];
		            			
		            			if (chatterMember != null){
		            				delete chatterMember;
		            			}
		            			
		            		}
		            	}
	            	}
	            }catch(Exception ex){
	            	
	            }
	            
	        }
            
            try{
                List<Brand_Market_Assignment__c> BMADelete = [SELECT ID FROM Brand_Market_Assignment__c WHERE Country__c =: kpcountry.Country__c AND KAM_Profile__c =: kpcountry.KAM_Profile__c];            
                delete BMADelete;
            }catch(Exception e){
                System.debug(e.getMessage());
            }
            
    	}
    }
     else if (Trigger.isInsert) {
        for (KAM_Profile_Country__c kpcountry : Trigger.new){
        	if (kpcountry.ROW_Country__c == false){
                try{    
                    //Duplication Rule
                    String kpc = [SELECT Name FROM KAM_Profile_Country__c WHERE KAM_Profile__c = :kpcountry.KAM_Profile__c AND Country__c = :kpcountry.Country__c].Name;
                    
                    if (kpc !=null){
                        kpcountry.addError('This Country has already been assigned to this KAM Profile. Record: '+ kpc);
                        return;
                    }   
                }catch(Exception e){        
                }
        	}
        }
    }        
}