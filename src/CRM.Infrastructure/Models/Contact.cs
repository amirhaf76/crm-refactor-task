using System.ComponentModel.DataAnnotations;

namespace CRM.Infrastructure.Models
{
    // This entity is for updating the contact's last activity
    public class Contact
    {
        [Key]
        public int Id { get; set; }
        
        public string TenantId { get; set; }
        
        public DateTime LastActivityAt { get; set; }
    }
}
