using eCommerce.Model.Requests;
using FluentValidation;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services.Validators
{
    public class PaymentCardUpsertValidator : AbstractValidator<PaymentCardUpsertRequest>
    {
        public PaymentCardUpsertValidator()
        {
            RuleFor(x => x.CardNumber)
                .NotEmpty().WithMessage("CardNumber is required.")
                .MaximumLength(12).WithMessage("CardNumber cannot exceed 50 characters.")
                .MinimumLength(12).WithMessage("CardNumber must have at least 4 characters")
                .Matches("^[0-9]+$").WithMessage("Only digits");

            RuleFor(x => x.CVC)
            .NotEmpty().WithMessage("CVC is required.")
            .GreaterThan(99).WithMessage("Must be three digits")
            .LessThan(1000).WithMessage("Must be three digits");

            RuleFor(x => x.ValidUntil)
                .GreaterThan(DateTime.Today).WithMessage("Date must be in the future");

            RuleFor(x => x.StartAmount)
               .GreaterThanOrEqualTo(0).WithMessage("StartAmount must be 0 or more");
        }
    }
}
