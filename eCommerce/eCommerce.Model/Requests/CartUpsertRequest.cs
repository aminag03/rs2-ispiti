using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Model.Requests
{
    public class CartUpsertRequest
    {
        [Required]
        public int UserId { get; set; }

        [MaxLength(100)]
        public string? SessionId { get; set; }
    }
}
