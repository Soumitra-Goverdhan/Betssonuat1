public with sharing class FileUploader {
	private ApexPages.StandardController standardController; 
	
	public FileUploader(ApexPages.StandardController standardController){
		this.standardController = standardController;
	}
	
	String[] filelines = new String[]{};
    List<CampaignMember> campaignmemberstoupload;
    
    public string nameFile{get;set;}
    public Blob contentFile{get;set;}
    
    // read the file and create a campaign member record for each
    public Pagereference ReadFile(){
    	try{
    		Id campaignId = standardController.getId();
    		
    		List<Campaign> camp = [SELECT Restrict_to_Accept_Personal_Contact__c FROM Campaign WHERE Id = :campaignId];
    		string SOQL_Restrict ='';
    		
	    	if (camp.size() != 0){
	    		boolean restrictAccept = camp[0].Restrict_to_Accept_Personal_Contact__c; 
	    		
	    		if (restrictAccept){
	    			SOQL_Restrict = 'AND Accept_Personal_Contact__c != \'No\'';
	    		}
    		}
    		   		    		
			nameFile = blobToString(contentFile, 'ISO-8859-1');
    		filelines = nameFile.split('\n');
    		
    		campaignmemberstoupload = new List<CampaignMember>();
    		String SOQL_CustomerGuids = '';
    		
    		if (filelines.size() > 0){

	    		for(Integer i=1; i<filelines.size(); i++){
					// set up the GUID list for contact query 
	    			String guids = '\'' + filelines[i].remove('\r')+ '\'';	    			
	    			if (SOQL_CustomerGuids != ''){ SOQL_CustomerGuids +=',';}
	    			SOQL_CustomerGuids += guids;
	    		}			
	    		
	    		if (SOQL_CustomerGuids != null && SOQL_CustomerGuids != ''){			
						
					List<Contact> con = database.query('SELECT Id FROM Contact WHERE customerGuid__c in ('+SOQL_CustomerGuids+') AND User_Account_Status__c = \'Active\''+ SOQL_Restrict);
		    		System.debug(con.size());
		    		
		    		if (con.size() >0){
		    			for(Contact c : con){
			    			CampaignMember cm = new CampaignMember();
			    			cm.ContactId = c.Id;
			    			cm.CampaignId = campaignId;
			    			
			    			campaignmemberstoupload.add(cm);
		    			}	
		    		}		
				}
    			
    		}
    	}    		    		
    	catch(Exception ex){
    		ApexPages.Message error = new ApexPages.Message(ApexPages.severity.ERROR, 'An error occured when reading the CSV file '+ ex.getMessage());
    		ApexPages.addMessage(error);
    	}
    	
    	try{
    		insert campaignmemberstoupload;
    	}
    	catch(Exception ex){
    		ApexPages.Message error = new ApexPages.Message(ApexPages.severity.ERROR, 'An error occured when creating the Campaign Members '+ ex.getMessage());
    		ApexPages.addMessage(error);
    	}
    	
    	return null;
    }
    
    // pass campaign members upload list to visual force page
    public List<CampaignMember> getuploadedCMs(){
    	if(campaignmemberstoupload !=NULL){
    		if(campaignmemberstoupload.size() >0)
    			return campaignmemberstoupload;
    		else 
    			return null;
    	}else{
    		return null;
    	}
    }
    
    // convert file to String
    public static String blobToString(Blob input, String inCharset){
        String hex = EncodingUtil.convertToHex(input);
        System.assertEquals(0, hex.length() & 1);
        
        final Integer bytesCount = hex.length() >> 1;
        String[] bytes = new String[bytesCount];
        
        for(Integer i = 0; i < bytesCount; ++i)
            bytes[i] =  hex.mid(i << 1, 2);
            
        return EncodingUtil.urlDecode('%' + String.join(bytes, '%'), inCharset);
    }   
}