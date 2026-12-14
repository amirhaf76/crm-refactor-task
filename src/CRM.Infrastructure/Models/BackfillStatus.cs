using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace CRM.Infrastructure.Models
{
    public class BackfillStatus
    {
        [Key]
        public int Id { get; set; }
        
        public string ProcessName { get; set; }
        
        public int LastProcessedId { get; set; }
        
        public DateTime LastUpdated { get; set; }
    }
}